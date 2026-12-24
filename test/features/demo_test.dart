import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/models/list_queries.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/scene_filter.dart';
import 'package:stash_app_mobile/data/models/server_info.dart';
import 'package:stash_app_mobile/data/models/server_task.dart';
import 'package:stash_app_mobile/data/models/tag.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/demo/demo_library.dart';
import 'package:stash_app_mobile/features/demo/demo_server.dart';

/// The repository against the demo server's handler (no sockets), with the
/// bundled media from `assets/demo/`.
void main() {
  final media = DemoMedia.fromJson(
    jsonDecode(File('assets/demo/manifest.json').readAsStringSync()) as Map<String, dynamic>,
  );
  late DemoHandler handler;
  late StashRepository repo;

  setUp(() {
    final library = DemoLibrary(media)..baseUrl = ServerConfig.demoUrl;
    handler = DemoHandler(library, (path) async {
      final file = File('assets/demo/$path');
      return file.existsSync() ? file.readAsBytesSync() : null;
    });
    final client = MockClient((request) async {
      final response = await handler.handle(
        request.method,
        request.url,
        body: request.body,
        range: request.headers['range'],
      );
      return http.Response.bytes(
        response.body ?? const [],
        response.status,
        headers: {...response.headers, 'content-type': ?response.contentType},
      );
    });
    const config = ServerConfig(baseUrl: ServerConfig.demoUrl);
    repo = StashRepository(createGraphQLClient(config, httpClient: client), httpClient: client);
  });

  test('every clip, still and portrait the library names is bundled', () {
    for (final name in media.clips.keys) {
      for (final path in ['scenes/$name.mp4', 'covers/$name.jpg', 'previews/$name.webp', 'sprites/$name.jpg']) {
        expect(File('assets/demo/$path').existsSync(), isTrue, reason: path);
      }
    }
    for (final name in media.images) {
      expect(File('assets/demo/images/$name.jpg').existsSync(), isTrue, reason: name);
    }
    for (final name in ['big-buck-bunny', 'purple-bird', 'butterfly']) {
      expect(File('assets/demo/portraits/$name.jpg').existsSync(), isTrue, reason: name);
    }
  });

  test('duration sorting orders the whole list before paging', () async {
    final all = await repo.findScenes(SceneQuery());
    final durations = all.items.map((s) => s.duration).toList()..sort();
    for (final sort in [SceneSort.shortest, SceneSort.longest]) {
      final query = SceneQuery(sort: sort);
      final first = await repo.findScenes(query, perPage: 5);
      final second = await repo.findScenes(query, perPage: 5, page: 2);
      final expected = sort == SceneSort.shortest ? durations : durations.reversed;
      expect([...first.items, ...second.items].map((s) => s.duration), expected.take(10), reason: '$sort');
    }
  });

  test('lists, sorts and pages load', () async {
    expect(await repo.serverVersion(), 'demo');

    final all = await repo.findScenes(SceneQuery());
    expect(all.totalCount, 12);
    // Recently added: the shorts were added last.
    expect(all.items.first.title, 'Butterfly Hat');
    for (final sort in SceneSort.values) {
      expect((await repo.findScenes(SceneQuery(sort: sort))).items, hasLength(12), reason: '$sort');
    }
    final page2 = await repo.findScenes(SceneQuery(sort: SceneSort.title), page: 2, perPage: 5);
    expect(page2.items.map((s) => s.title), [
      'Opening Titles',
      'Rise and Shine',
      'Riverside',
      'Sunny Side Up',
      'The Burrow',
    ]);
    final shuffled = SceneQuery(sort: SceneSort.random, seed: 7);
    expect(
      (await repo.findScenes(shuffled)).items.map((s) => s.id),
      (await repo.findScenes(shuffled)).items.map((s) => s.id),
    );
    expect((await repo.findScenes(SceneQuery(search: 'bird'))).items.map((s) => s.title), [
      'Good Morning, Bird',
      'The Early Bird',
    ]);

    final scene = all.items.first;
    expect(scene.streamUrl, '${ServerConfig.demoUrl}/demo/scenes/short-butterfly.mp4');
    expect(scene.studio?.name, 'Peach Shorts');
    expect(scene.performers.map((p) => p.name), ['Big Buck Bunny', 'Butterfly']);
    expect(scene.height, greaterThan(scene.width!));
  });

  test('server tasks and the preview check', () async {
    expect(await repo.jobQueue(), isEmpty);
    expect(await repo.scanLibrary(ScanOption.standard), isNotEmpty);
    expect(await repo.generate(GenerateOption.standard), isNotEmpty);
    expect(await repo.autoTag(), isNotEmpty);
    expect(await repo.clean(), isNotEmpty);
    // The demo bundles every preview.
    final check = await repo.checkPreviews();
    expect(check.scenes, 8);
    expect(check.animated, 8);
    expect(check.videos, 8);
    expect(check.markers, 4);
    expect(check.markerAnimated, 4);
  });

  test('scene filters', () async {
    Future<List<String>> titles(SceneQuery query) async => [
      for (final s in (await repo.findScenes(query)).items) s.title,
    ];
    final shorts = SceneFilter(portraitOnly: true, maxSeconds: 60);
    expect(await titles(SceneQuery(filter: shorts)), hasLength(4));
    expect(await titles(SceneQuery(inProgressOnly: true, sort: SceneSort.lastPlayed)), [
      'Rise and Shine',
      'A Butterfly Appears',
    ]);
    expect(await titles(SceneQuery(playedOnly: true)), hasLength(3));
    expect(await titles(SceneQuery(favoritePerformersOnly: true)), hasLength(7));
    expect(await titles(SceneQuery(performerId: '2')), hasLength(3));
    expect(await titles(SceneQuery(studioId: '1')), isEmpty);
    expect(await titles(SceneQuery(studioId: '1', includeSubStudios: true)), hasLength(12));
    expect(await titles(SceneQuery(groupId: '1', sort: SceneSort.groupOrder)), hasLength(8));
    expect((await titles(SceneQuery(groupId: '1', sort: SceneSort.groupOrder))).first, 'Morning Sky');
    expect(await titles(SceneQuery(filter: const SceneFilter(minStars: 5))), hasLength(4));
    expect(await titles(SceneQuery(filter: const SceneFilter(resolution: ResolutionFilter.hd))), isEmpty);
    // "New since your last visit": scenes are added 12 hours apart.
    final now = DateTime.now();
    expect(await titles(SceneQuery(createdAfter: now.add(const Duration(minutes: 1)))), isEmpty);
    expect(await titles(SceneQuery(createdAfter: now.subtract(const Duration(hours: 25)))), hasLength(2));
    final tags = (await repo.findTags(const TagQuery())).items;
    final wildlife = tags.firstWhere((t) => t.name == 'Wildlife');
    final comedy = tags.firstWhere((t) => t.name == 'Comedy');
    expect(await titles(SceneQuery(filter: SceneFilter(tags: [wildlife, comedy]))), ['The Early Bird']);
    expect(await titles(SceneQuery(filter: SceneFilter(tags: [wildlife, comedy], anyTag: true))), hasLength(7));

    final saved = await repo.savedSceneFilters();
    expect(saved.map((f) => f.name), ['Shorts', 'Five stars']);
    expect(saved.expand((f) => f.unsupportedCriteria), isEmpty);
    final savedShorts = SceneFilter(savedFilter: saved.first.sceneFilter);
    expect(await titles(SceneQuery(filter: savedShorts)), hasLength(4));
  });

  test('details, markers, people, studios, tags, groups, galleries, images and stats', () async {
    final details = await repo.findSceneDetails('8');
    expect(details.streams.single.isDirect, isTrue);
    expect(details.markers.single.title, 'A visitor');
    expect(details.markers.single.screenshotUrl, isNotNull, reason: 'chapter thumbnails');
    // A ranged marker (newer Stash's end times).
    expect(details.markerRanges, isTrue);
    expect([details.markers.single.seconds, details.markers.single.endSeconds], [9, 15]);
    expect(details.files.single.duration, greaterThan(10));
    final thumbs = await repo.scrubThumbnails(details);
    expect(thumbs!.cues, hasLength(details.files.single.duration!.ceil()));
    expect(thumbs.cues[6].x, 160);
    expect(thumbs.cues[6].y, 90);

    expect((await repo.findMarkers(MarkerQuery())).totalCount, 6);
    expect((await repo.findMarkers(MarkerQuery(search: 'butterfly'))).items.single.title, 'A visitor');
    expect((await repo.findMarkers(MarkerQuery(search: 'butterfly'))).items.single.endSeconds, 15);
    expect(
      [for (final m in (await repo.findMarkers(MarkerQuery(sort: MarkerSort.title))).items) m.endSeconds],
      [15, null, null, 4, null, 7],
      reason: 'A visitor, Chirp, Flowers, Reaching up, Something stirs, The big stretch',
    );
    // A channel's markers: those in the performer's or studio's scenes.
    Future<Set<String>> sceneIds(SceneQuery query) async =>
        {for (final s in (await repo.findScenes(query, perPage: 100)).items) s.id};
    Future<void> sameScenes(MarkerQuery markers, SceneQuery scenes) async {
      final ids = await sceneIds(scenes);
      final all = (await repo.findMarkers(MarkerQuery())).items;
      final expected = {for (final m in all) if (ids.contains(m.scene.id)) m.id};
      expect({for (final m in (await repo.findMarkers(markers)).items) m.id}, expected);
      expect(await repo.countMarkers(markers), expected.length);
    }

    await sameScenes(MarkerQuery(performerId: '2'), SceneQuery(performerId: '2'));
    expect(await repo.countMarkers(MarkerQuery(performerId: '2')), isPositive);
    expect(await repo.countMarkers(MarkerQuery(performerId: 'none')), 0);
    await sameScenes(MarkerQuery(studioId: '1'), SceneQuery(studioId: '1'));
    expect(await repo.countMarkers(MarkerQuery(studioId: '1')), 0);
    await sameScenes(
      MarkerQuery(studioId: '1', includeSubStudios: true),
      SceneQuery(studioId: '1', includeSubStudios: true),
    );
    expect(await repo.countMarkers(MarkerQuery(studioId: '1', includeSubStudios: true)), 6);

    // The shorts' "portrait videos only" applies to markers through their scene.
    final portrait = (await repo.findMarkers(MarkerQuery(portraitOnly: true))).items;
    expect(portrait.map((m) => m.title), ['Reaching up']);
    expect(
      (await repo.findMarkers(MarkerQuery(portraitOnly: true, studioId: '2', includeSubStudios: true))).items,
      isEmpty,
      reason: 'merged with the studio in one scene filter',
    );
    expect(
      (await repo.findMarkers(MarkerQuery(portraitOnly: true, studioId: '1', includeSubStudios: true))).items.single.title,
      'Reaching up',
    );

    // The shorts' markers: those with one of the preferred tags.
    final markers = (await repo.findMarkers(MarkerQuery())).items;
    final tagId = markers.first.tag.id;
    expect((await repo.findMarkers(MarkerQuery(tagIds: [tagId]))).items.map((m) => m.id), [
      for (final m in markers)
        if (m.tag.id == tagId) m.id,
    ]);

    final performers = await repo.findPerformers(PerformerQuery(sort: PerformerSort.mostScenes));
    expect(performers.items.first.name, 'Big Buck Bunny');
    expect((await repo.findPerformers(PerformerQuery(sort: PerformerSort.favorites))).items, hasLength(1));
    expect((await repo.findPerformer('1')).favorite, isTrue);
    expect(await repo.performerUrls('1'), isNotEmpty);

    expect((await repo.findStudios(const StudioQuery())).totalCount, 3);
    final blender = await repo.findStudio('1');
    expect(blender.children.map((s) => s.name), ['Peach Open Movie', 'Peach Shorts']);

    expect((await repo.findTags(const TagQuery())).items.first.name, 'Animation');
    expect((await repo.findTag('6')).name, 'Short');

    final group = await repo.findGroup('1');
    expect(group.sceneCount, 8);
    expect((await repo.findGroups(const GroupQuery())).items.single.name, group.name);

    final galleries = (await repo.findGalleries(GalleryQuery())).items;
    expect(galleries.map((g) => g.title), containsAll(['Stills', 'Clips']));
    final gallery = galleries.firstWhere((g) => g.title == 'Stills');
    expect(gallery.imageCount, media.images.length);
    expect((await repo.findGallery(gallery.id)).title, 'Stills');
    final images = await repo.findImages(ImageQuery(galleryId: gallery.id, sort: ImageSort.path));
    expect(images.totalCount, media.images.length);
    expect(images.items.first.imageUrl, '${ServerConfig.demoUrl}/demo/images/${media.images.first}.jpg');
    // The viewer's info sheet.
    final image = await repo.findImageDetails(images.items.first.id);
    expect(image.title, images.items.first.title);
    expect(image.file!.name, '${media.images.first}.jpg');
    expect((image.file!.width, image.file!.height), (640, 360));
    expect(image.file!.size, isPositive);
    expect(image.photographer, isNotNull);
    expect(image.created, isNotNull);
    expect(image.studio!.id, '2');
    expect(image.performers.single.id, '1');
    expect(image.tags.single.name, 'Animation');
    expect(image.galleries.single.title, 'Stills');
    expect(images.items.any((i) => i.isVideo), isFalse);

    // Video files in a gallery (#64): the image URL serves the video.
    final clips = await repo.findImages(ImageQuery(galleryId: galleries.firstWhere((g) => g.title == 'Clips').id));
    expect(clips.items, isNotEmpty);
    final clip = clips.items.first;
    expect(clip.isVideo, isTrue);
    expect(clip.videoDuration, isPositive);
    expect(clip.imageUrl, endsWith('.mp4'));
    expect(clip.thumbnailUrl, endsWith('.jpg'));
    final clipDetails = await repo.findImageDetails(clip.id);
    expect(clipDetails.file!.name, endsWith('.mp4'));

    final stats = await repo.libraryStats();
    expect(stats.sceneCount, 12);
    final activity = await repo.activityStats();
    expect(activity!.scenesPlayed, 3);

    // The watch chart's play history (16.3): every seeded play, newest within days.
    final now = DateTime.now();
    final history = await repo.playHistory(since: now.subtract(const Duration(days: 90)));
    expect(history!.plays, hasLength(19));
    expect(history.truncated, isFalse);
    expect(history.plays.any((p) => now.difference(p).inHours < 24), isTrue);
  });

  test('channel tabs: profile, counts and media by performer or studio (CH-2)', () async {
    // The stills and the clips gallery (#64) are Big Buck Bunny's, of studio 2.
    const clips = 3;
    final profile = await repo.performerProfile('1');
    expect(profile.aliases, ['Bunny']);
    expect(profile.heightCm, 180);
    expect(profile.career, isNotNull);
    expect(profile.counts.images, media.images.length + clips);
    expect(profile.counts.galleries, 2);
    expect((await repo.performerProfile('2')).counts.galleries, 0);

    expect((await repo.findImages(ImageQuery(performerId: '1'))).totalCount, media.images.length + clips);
    expect((await repo.findImages(ImageQuery(performerId: '2'))).totalCount, 0);
    expect((await repo.findGalleries(GalleryQuery(performerId: '1'))).items.map((g) => g.title), containsAll(['Stills', 'Clips']));
    expect((await repo.findGalleries(GalleryQuery(performerId: '3'))).items, isEmpty);

    // The stills belong to the sub-studio "Peach Open Movie" of Blender Studio.
    final network = await repo.studioMediaCounts('1');
    expect(network.images, media.images.length + clips);
    expect(network.galleries, 2);
    expect((await repo.studioMediaCounts('3')).images, 0);
    expect((await repo.findGalleries(GalleryQuery(studioId: '1'))).items, isEmpty);
    expect((await repo.findGalleries(GalleryQuery(studioId: '1', includeSubStudios: true))).items, hasLength(2));
    expect((await repo.findImages(ImageQuery(studioId: '2'))).totalCount, media.images.length + clips);
    expect((await repo.findImages(ImageQuery(studioId: '1', includeSubStudios: true))).totalCount, media.images.length + clips);
  });

  test('edits last while the app runs', () async {
    await repo.setSceneRating('1', 20);
    final edited = await repo.updateScene('1', {
      'title': 'Pink Clouds',
      'performer_ids': ['1'],
    });
    expect(edited.title, 'Pink Clouds');
    expect(edited.rating100, 20);
    expect(edited.performers.single.name, 'Big Buck Bunny');

    final tag = await repo.createTag('Clouds');
    expect((await repo.setSceneTags('1', [tag.id])).single.name, 'Clouds');
    expect((await repo.findTag(tag.id)).sceneCount, 1);

    expect(await repo.addSceneO('1'), 1);
    expect(await repo.removeSceneO('1'), 0);

    final marker = await repo.createMarker(sceneId: '1', seconds: 4, primaryTagId: tag.id, title: 'Clouds');
    expect((await repo.findSceneDetails('1')).markers.single.id, marker.id);
    final ranged = await repo.createMarker(sceneId: '2', seconds: 2, endSeconds: 6, primaryTagId: tag.id);
    expect(ranged.endSeconds, 6);
    expect((await repo.findSceneDetails('2')).markers.single.endSeconds, 6);

    // Edited: a new title, no end any more; then deleted.
    final editedMarker = await repo.updateMarker(ranged.id, {'title': 'Rain', 'end_seconds': null});
    expect([editedMarker.title, editedMarker.ownTitle, editedMarker.tag?.id], ['Rain', 'Rain', tag.id]);
    final reloaded = (await repo.findSceneDetails('2')).markers.single;
    expect([reloaded.title, reloaded.endSeconds], ['Rain', null]);
    await repo.deleteMarker(ranged.id);
    expect((await repo.findSceneDetails('2')).markers, isEmpty);

    await repo.setPerformerFavorite('2', true);
    expect((await repo.findPerformers(PerformerQuery(sort: PerformerSort.favorites))).items, hasLength(2));
    expect((await repo.updatePerformer('3', {'details': 'Pink'})).details, 'Pink');
    expect((await repo.updateStudio('3', {'name': 'Shorts'})).name, 'Shorts');
    expect(await repo.studioFavorite('3'), isFalse);
    await repo.setStudioFavorite('3', true);
    expect(await repo.studioFavorite('3'), isTrue);
    expect(await repo.studioRating('3'), (rating100: null));
    await repo.setStudioRating('3', 80);
    expect(await repo.studioRating('3'), (rating100: 80));
    await repo.setPerformerRating('3', 60);
    expect((await repo.findPerformer('3')).rating100, 60);
    final newPerformer = await repo.createPerformer('Proog');
    expect((await repo.findPerformer(newPerformer.id)).name, 'Proog');
    final newStudio = await repo.createStudio('Orange');
    expect((await repo.findStudio(newStudio.id)).name, 'Orange');
    expect((await repo.updateTag(tag.id, {'description': 'Sky'})).description, 'Sky');
    expect((await repo.updateGallery('1', {'title': 'Frames'})).title, 'Frames');

    await repo.addPlay('2');
    await repo.saveActivity('2', resumeTime: 3, playDuration: 3);
    final played = await repo.findScenesByIds(['2']);
    expect(played.single.playCount, 1);
    expect(played.single.resumeTime, 3);
  });

  test('unwatched, performer and studio filters, and the unorganized scenes (19.1, 19.2)', () async {
    Future<int> count(SceneQuery query) async => (await repo.findScenes(query)).totalCount;
    final all = (await repo.findScenes(SceneQuery(), perPage: 100)).items;

    final unwatched = SceneQuery(filter: SceneFilter(unwatched: true));
    expect(await count(unwatched), all.where((s) => s.playCount == 0).length);
    expect(await count(SceneQuery(playedOnly: true, filter: unwatched.filter)), 0);

    final performers = (await repo.findPerformers(PerformerQuery())).items;
    final ada = performers.firstWhere((p) => p.id == '1');
    final other = performers.firstWhere((p) => p.id == '3');
    bool has(Scene s, String id) => s.performers.any((p) => p.id == id);
    expect(
      await count(SceneQuery(filter: SceneFilter(performers: [ada, other]))),
      all.where((s) => has(s, '1') && has(s, '3')).length,
    );
    // On a channel both apply.
    expect(
      await count(SceneQuery(performerId: '3', filter: SceneFilter(performers: [ada]))),
      all.where((s) => has(s, '1') && has(s, '3')).length,
    );

    // A parent studio includes its sub-studios.
    final parent = await repo.findStudio('1');
    expect(await count(SceneQuery(filter: SceneFilter(studios: [parent]))), all.length);

    expect(await count(SceneQuery(unorganizedOnly: true)), all.where((s) => !s.organized).length);
    expect(all.where((s) => !s.organized), isNotEmpty);

    // Saved and read back, the filter finds the same scenes.
    final query = SceneQuery(filter: SceneFilter(unwatched: true, performers: [ada], studios: [parent]));
    final id = await repo.saveSceneFilter(name: 'New of one', query: query);
    final saved = (await repo.savedSceneFilters()).firstWhere((f) => f.id == id);
    expect(saved.unsupportedCriteria, isEmpty);
    expect(await count(SceneQuery(filter: SceneFilter(savedFilter: saved.sceneFilter))), await count(query));
  });

  test('managing the library: delete, bulk edit, merge, saved filters', () async {
    // Several scenes at once: tags added and removed, a rating, a studio.
    await repo.bulkUpdateScenes(['1', '2'], {
      'tag_ids': {'ids': ['6'], 'mode': 'ADD'},
      'rating100': 40,
      'studio_id': '1',
    });
    var scenes = await repo.findScenesByIds(['1', '2']);
    expect(scenes.map((s) => s.tags.any((t) => t.id == '6')), [true, true]);
    expect(scenes.map((s) => s.rating100), [40, 40]);
    expect(scenes.map((s) => s.studio?.id), ['1', '1']);
    await repo.bulkUpdateScenes(['1'], {
      'tag_ids': {'ids': ['6'], 'mode': 'REMOVE'},
    });
    expect((await repo.findScenesByIds(['1'])).single.tags.any((t) => t.id == '6'), isFalse);

    // Merging: the plays add up, the source is gone.
    await repo.addPlay('2');
    await repo.mergeScenes(['2'], '1');
    scenes = await repo.findScenesByIds(['1', '2']);
    expect(scenes.map((s) => s.id), ['1']);
    expect(scenes.single.playCount, 1);

    await repo.deleteScenes(['3'], deleteFiles: false);
    expect(await repo.findScenesByIds(['3']), isEmpty);
    expect((await repo.findScenes(SceneQuery())).totalCount, 10);

    final tag = await repo.createTag('Sky');
    await repo.setSceneTags('4', [tag.id]);
    await repo.mergeTags([tag.id], '1');
    expect((await repo.findScenesByIds(['4'])).single.tags.map((t) => t.id), contains('1'));
    final performer = await repo.createPerformer('Proog');
    await repo.mergePerformers([performer.id], '1');
    await repo.deletePerformer('3');
    await repo.deleteStudio('3');
    await repo.deleteTag('5');
    expect((await repo.findTags(const TagQuery(search: 'Wildlife'))).items, isEmpty);
    final group = await repo.createGroup('Later');
    await repo.deleteGroup(group.id);

    // A filter saved here comes back as a chip, converted like the web UI's.
    final query = SceneQuery(
      sort: SceneSort.title,
      filter: const SceneFilter(tags: [Tag(id: '1', name: 'Animation')], minStars: 3),
    );
    final id = await repo.saveSceneFilter(name: 'Animated', query: query);
    final saved = (await repo.savedSceneFilters()).firstWhere((f) => f.id == id);
    expect(saved.name, 'Animated');
    expect(saved.sort, 'title');
    expect(saved.unsupportedCriteria, isEmpty);
    expect(saved.sceneFilter, query.filter.toCriteria());
    await repo.renameSavedFilter(saved, 'Cartoons');
    expect((await repo.savedSceneFilters()).firstWhere((f) => f.id == id).name, 'Cartoons');
    await repo.deleteSavedFilter(id);
    expect((await repo.savedSceneFilters()).map((f) => f.id), isNot(contains(id)));

    expect(await repo.findDuplicateScenes(distance: 0), isEmpty);
    expect(await repo.generateSceneCover('1', 4), isNotEmpty);
  });

  test('images and galleries: rate, O-counter, edit, chapters, cover, delete', () async {
    final gallery = (await repo.findGalleries(GalleryQuery())).items.firstWhere((g) => g.title == 'Stills');
    final images = (await repo.findImages(ImageQuery(galleryId: gallery.id, sort: ImageSort.path))).items;
    final image = images.first;

    await repo.updateImage(image.id, {'rating100': 60, 'title': 'Sunrise', 'tag_ids': ['1']});
    var details = await repo.findImageDetails(image.id);
    expect([details.rating100, details.title], [60, 'Sunrise']);
    expect(details.tags.single.id, '1');
    expect(await repo.addImageO(image.id), 1);
    expect(await repo.removeImageO(image.id), 0);

    expect(await repo.galleryChapters(gallery.id), isEmpty);
    await repo.createGalleryChapter(galleryId: gallery.id, title: 'Morning', imageIndex: 2);
    var chapters = await repo.galleryChapters(gallery.id);
    expect([chapters.single.title, chapters.single.imageIndex], ['Morning', 2]);
    await repo.updateGalleryChapter(chapters.single.id, title: 'Dawn');
    chapters = await repo.galleryChapters(gallery.id);
    expect(chapters.single.title, 'Dawn');
    await repo.deleteGalleryChapter(chapters.single.id);
    expect(await repo.galleryChapters(gallery.id), isEmpty);

    final before = (await repo.findGallery(gallery.id)).coverUrl;
    await repo.setGalleryCover(gallery.id, images.last.id);
    expect((await repo.findGallery(gallery.id)).coverUrl, isNot(before));
    await repo.resetGalleryCover(gallery.id);
    expect((await repo.findGallery(gallery.id)).coverUrl, before);

    await repo.deleteImages([image.id], deleteFiles: false);
    expect((await repo.findGallery(gallery.id)).imageCount, images.length - 1);
    await repo.deleteGallery(gallery.id, deleteFiles: false);
    expect((await repo.findGalleries(GalleryQuery())).items.map((g) => g.id), isNot(contains(gallery.id)));
  });

  test('the server: status, release, log and maintenance', () async {
    final status = await repo.systemStatus();
    expect(status.state, ServerState.ok);
    expect(await repo.systemStatusQuietly(), isNotNull);
    expect((await repo.latestRelease())?.version, 'demo');
    expect((await repo.serverLogs()).single.level, LogLevel.info);
    await repo.backupDatabase();
    expect(await repo.optimiseDatabase(), isNotEmpty);
    expect(await repo.migrateDatabase(), isNotEmpty);
    await repo.stopAllJobs();
  });

  test('add to group and new groups (PL-1)', () async {
    // Scene 1 is the film's first scene, in group 1.
    final before = await repo.sceneGroups('1');
    expect(before.map((g) => g.groupId), ['1']);
    final filmCount = (await repo.findGroup('1')).sceneCount;

    final group = await repo.createGroup('Favorites');
    expect(group.name, 'Favorites');
    expect((await repo.findGroups(const GroupQuery(search: 'fav'))).items.single.id, group.id);
    expect(await repo.nextGroupIndex(group.id), 1);

    await repo.addSceneToGroup('1', group.id);
    await repo.addSceneToGroup('2', group.id);
    expect(await repo.nextGroupIndex(group.id), 3);
    expect((await repo.sceneGroups('1')).map((g) => g.groupId), ['1', group.id]);
    expect((await repo.findGroup(group.id)).sceneCount, 2);
    final inOrder = await repo.findScenes(SceneQuery(groupId: group.id, sort: SceneSort.groupOrder));
    expect(inOrder.items.map((s) => s.id), ['1', '2']);

    await repo.removeSceneFromGroup('1', '1');
    expect((await repo.sceneGroups('1')).map((g) => g.groupId), [group.id]);
    expect((await repo.findGroup('1')).sceneCount, filmCount - 1);
  });

  test('scenes have subtitles in two languages that the server serves', () async {
    final details = await repo.findSceneDetails('1');
    expect(details.captions.map((c) => c.languageCode), ['en', 'de']);
    final response = await handler.handle('GET', Uri.parse(details.captions.last.url));
    expect(response.status, HttpStatus.ok);
    final text = utf8.decode(response.body!);
    expect(text, startsWith('WEBVTT'));
    expect(text, contains('Untertitel 1'));
    expect((await handler.handle('GET', Uri.parse('${ServerConfig.demoUrl}/demo/caption/none?lang=en'))).status, 404);
  });

  test('media with byte ranges, for the player', () async {
    final uri = Uri.parse('${ServerConfig.demoUrl}/demo/scenes/riverside.mp4');
    final whole = await handler.handle('GET', uri);
    expect(whole.status, HttpStatus.ok);
    expect(whole.contentType, 'video/mp4');
    final size = whole.body!.length;

    final part = await handler.handle('GET', uri, range: 'bytes=100-199');
    expect(part.status, HttpStatus.partialContent);
    expect(part.body, whole.body!.sublist(100, 200));
    expect(part.headers['Content-Range'], 'bytes 100-199/$size');

    final tail = await handler.handle('GET', uri, range: 'bytes=-10');
    expect(tail.body, whole.body!.sublist(size - 10));
    expect((await handler.handle('GET', uri, range: 'bytes=$size-')).status, HttpStatus.requestedRangeNotSatisfiable);

    expect((await handler.handle('GET', Uri.parse('${ServerConfig.demoUrl}/demo/scenes/none.mp4'))).status, 404);
    expect((await handler.handle('GET', Uri.parse('${ServerConfig.demoUrl}/demo/../pubspec.yaml'))).status, 404);
  });
}
