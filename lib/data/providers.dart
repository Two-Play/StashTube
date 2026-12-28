import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/pagination/paged_notifier.dart';

// List widgets read paged lists through `current` (drops a previous
// server's items while reloading).
export '../core/pagination/paged_notifier.dart' show PagedState, PagedValue;
import 'models/gallery.dart';
import 'models/group.dart';
import 'models/image_details.dart';
import 'models/image_item.dart';
import 'models/list_queries.dart';
import 'models/marker.dart';
import 'models/page_result.dart';
import 'models/performer.dart';
import 'models/performer_profile.dart';
import 'models/saved_filter.dart';
import 'models/scene.dart';
import 'models/scene_details.dart';
import 'models/scrub_thumbnails.dart';
import 'models/stats.dart';
import 'models/studio.dart';
import 'models/tag.dart';
import 'models/watch_history.dart';
import '../core/config/server_config.dart';
import 'repositories/stash_repository.dart';

/// Ids deleted in this session ([DeletedItems.scenes], [DeletedItems.images]):
/// the loaded lists drop them at once instead of reloading.
class DeletedItems {
  const DeletedItems({this.scenes = const {}, this.images = const {}});

  final Set<String> scenes;
  final Set<String> images;
}

class DeletedItemsNotifier extends Notifier<DeletedItems> {
  @override
  DeletedItems build() {
    ref.watch(activeServerIdProvider); // ids are per server
    return const DeletedItems();
  }

  void scenes(Iterable<String> ids) =>
      state = DeletedItems(scenes: {...state.scenes, ...ids}, images: state.images);

  void images(Iterable<String> ids) =>
      state = DeletedItems(scenes: state.scenes, images: {...state.images, ...ids});
}

final deletedItemsProvider = NotifierProvider<DeletedItemsNotifier, DeletedItems>(DeletedItemsNotifier.new);

class SceneListNotifier extends PagedNotifier<Scene, SceneQuery> {
  SceneListNotifier(super.arg);

  @override
  String idOf(Scene item) => item.id;

  @override
  Future<PagedState<Scene>> build() {
    ref.listen(deletedItemsProvider.select((d) => d.scenes), (_, ids) => removeWhere((s) => ids.contains(s.id)));
    return super.build();
  }

  @override
  Future<PageResult<Scene>> fetchPage(SceneQuery arg, int page, int perPage) =>
      ref.read(stashRepositoryProvider).findScenes(arg, page: page, perPage: perPage);
}

final sceneListProvider =
    AsyncNotifierProvider.autoDispose.family<SceneListNotifier, PagedState<Scene>, SceneQuery>(
  SceneListNotifier.new,
);

class PerformerListNotifier extends PagedNotifier<Performer, PerformerQuery> {
  PerformerListNotifier(super.arg);

  @override
  String idOf(Performer item) => item.id;

  @override
  Future<PageResult<Performer>> fetchPage(PerformerQuery arg, int page, int perPage) =>
      ref.read(stashRepositoryProvider).findPerformers(arg, page: page, perPage: perPage);
}

final performerListProvider = AsyncNotifierProvider.autoDispose
    .family<PerformerListNotifier, PagedState<Performer>, PerformerQuery>(
  PerformerListNotifier.new,
);

class StudioListNotifier extends PagedNotifier<Studio, StudioQuery> {
  StudioListNotifier(super.arg);

  @override
  String idOf(Studio item) => item.id;

  @override
  Future<PageResult<Studio>> fetchPage(StudioQuery arg, int page, int perPage) =>
      ref.read(stashRepositoryProvider).findStudios(arg, page: page, perPage: perPage);
}

final studioListProvider =
    AsyncNotifierProvider.autoDispose.family<StudioListNotifier, PagedState<Studio>, StudioQuery>(
  StudioListNotifier.new,
);

final performerProvider = FutureProvider.autoDispose.family<Performer, String>(
  (ref, id) => ref.watch(stashRepositoryProvider).findPerformer(id),
);

final studioProvider = FutureProvider.autoDispose.family<Studio, String>(
  (ref, id) => ref.watch(stashRepositoryProvider).findStudio(id),
);

/// A performer's details for their channel's about tab, with the counts
/// that decide whether it shows the images and galleries tabs.
final performerProfileProvider = FutureProvider.autoDispose.family<PerformerProfile, String>(
  (ref, id) => ref.watch(stashRepositoryProvider).performerProfile(id),
);

/// A performer's links; null when the server has no URL lists.
final performerUrlsProvider = FutureProvider.autoDispose.family<List<String>?, String>(
  (ref, id) => ref.watch(stashRepositoryProvider).performerUrls(id),
);

/// Whether a studio channel shows the images and galleries tabs.
final studioMediaCountsProvider = FutureProvider.autoDispose.family<ChannelMediaCounts, String>(
  (ref, id) => ref.watch(stashRepositoryProvider).studioMediaCounts(id),
);

final serverVersionProvider = FutureProvider.autoDispose<String?>(
  (ref) => ref.watch(stashRepositoryProvider).serverVersion(),
);

/// Keeps an auto-dispose provider's value for [duration] after its last
/// listener is gone, e.g. while the player is collapsed and expanded again.
extension CacheFor on Ref {
  void cacheFor(Duration duration) {
    final link = keepAlive();
    Timer? timer;
    onCancel(() => timer = Timer(duration, link.close));
    onResume(() => timer?.cancel());
    onDispose(() => timer?.cancel());
  }
}

/// How long per-scene player data stays cached without listeners.
const _sceneCacheDuration = Duration(minutes: 5);

/// Streams, markers, files and sprite paths of a scene; loaded when the
/// scene is played.
final sceneDetailsProvider = FutureProvider.autoDispose.family<SceneDetails, String>((ref, id) {
  ref.cacheFor(_sceneCacheDuration);
  return ref.watch(stashRepositoryProvider).findSceneDetails(id);
});

class ImageListNotifier extends PagedNotifier<ImageItem, ImageQuery> {
  ImageListNotifier(super.arg);

  @override
  String idOf(ImageItem item) => item.id;

  @override
  Future<PagedState<ImageItem>> build() {
    ref.listen(deletedItemsProvider.select((d) => d.images), (_, ids) => removeWhere((i) => ids.contains(i.id)));
    return super.build();
  }

  @override
  Future<PageResult<ImageItem>> fetchPage(ImageQuery arg, int page, int perPage) =>
      ref.read(stashRepositoryProvider).findImages(arg, page: page, perPage: perPage);
}

final imageListProvider =
    AsyncNotifierProvider.autoDispose.family<ImageListNotifier, PagedState<ImageItem>, ImageQuery>(
  ImageListNotifier.new,
);

/// An image's details for the viewer's info sheet, loaded when it opens and
/// kept briefly, so swiping back and forth doesn't refetch.
final imageDetailsProvider = FutureProvider.autoDispose.family<ImageDetails, String>((ref, id) {
  ref.cacheFor(const Duration(minutes: 2));
  return ref.watch(stashRepositoryProvider).findImageDetails(id);
});

final libraryStatsProvider = FutureProvider.autoDispose<LibraryStats>(
  (ref) => ref.watch(stashRepositoryProvider).libraryStats(),
);

final activityStatsProvider = FutureProvider.autoDispose<ActivityStats?>(
  (ref) => ref.watch(stashRepositoryProvider).activityStats(),
);

/// Plays of the last [PlayHistory.windowDays] days for the stats' watch
/// chart; null on servers without play history, which hide the chart.
final playHistoryProvider = FutureProvider.autoDispose<PlayHistory?>((ref) {
  final now = DateTime.now();
  return ref
      .watch(stashRepositoryProvider)
      .playHistory(since: DateTime(now.year, now.month, now.day - PlayHistory.windowDays));
});

/// Seek preview thumbnails of a scene, or null when there are none. Only
/// read once the user is about to seek (`PreviewSeekBar`), as the WebVTT
/// can be large for long scenes.
final scrubThumbnailsProvider = FutureProvider.autoDispose.family<ScrubThumbnails?, String>((ref, id) async {
  ref.cacheFor(_sceneCacheDuration);
  final details = await ref.watch(sceneDetailsProvider(id).future);
  return ref.watch(stashRepositoryProvider).scrubThumbnails(details);
});

class GalleryListNotifier extends PagedNotifier<Gallery, GalleryQuery> {
  GalleryListNotifier(super.arg);

  @override
  String idOf(Gallery item) => item.id;

  @override
  Future<PageResult<Gallery>> fetchPage(GalleryQuery arg, int page, int perPage) =>
      ref.read(stashRepositoryProvider).findGalleries(arg, page: page, perPage: perPage);
}

final galleryListProvider =
    AsyncNotifierProvider.autoDispose.family<GalleryListNotifier, PagedState<Gallery>, GalleryQuery>(
  GalleryListNotifier.new,
);

final galleryProvider = FutureProvider.autoDispose.family<Gallery, String>(
  (ref, id) => ref.watch(stashRepositoryProvider).findGallery(id),
);

/// A gallery's chapters, by position.
final galleryChaptersProvider = FutureProvider.autoDispose.family<List<GalleryChapter>, String>(
  (ref, id) => ref.watch(stashRepositoryProvider).galleryChapters(id),
);

class TagListNotifier extends PagedNotifier<Tag, TagQuery> {
  TagListNotifier(super.arg);

  @override
  String idOf(Tag item) => item.id;

  @override
  Future<PageResult<Tag>> fetchPage(TagQuery arg, int page, int perPage) =>
      ref.read(stashRepositoryProvider).findTags(arg, page: page, perPage: perPage);
}

final tagListProvider =
    AsyncNotifierProvider.autoDispose.family<TagListNotifier, PagedState<Tag>, TagQuery>(TagListNotifier.new);

final tagProvider = FutureProvider.autoDispose.family<Tag, String>(
  (ref, id) => ref.watch(stashRepositoryProvider).findTag(id),
);

final savedSceneFiltersProvider = FutureProvider.autoDispose<List<SavedFilter>>(
  (ref) => ref.watch(stashRepositoryProvider).savedSceneFilters(),
);

class MarkerListNotifier extends PagedNotifier<Marker, MarkerQuery> {
  MarkerListNotifier(super.arg);

  @override
  String idOf(Marker item) => item.id;

  /// A deleted scene's markers go with it.
  @override
  Future<PagedState<Marker>> build() {
    ref.listen(
      deletedItemsProvider.select((d) => d.scenes),
      (_, ids) => removeWhere((m) => ids.contains(m.scene.id)),
    );
    return super.build();
  }

  @override
  Future<PageResult<Marker>> fetchPage(MarkerQuery arg, int page, int perPage) =>
      ref.read(stashRepositoryProvider).findMarkers(arg, page: page, perPage: perPage);
}

final markerListProvider =
    AsyncNotifierProvider.autoDispose.family<MarkerListNotifier, PagedState<Marker>, MarkerQuery>(
  MarkerListNotifier.new,
);

/// How many markers a channel has (whether its markers tab shows).
final markerCountProvider = FutureProvider.autoDispose.family<int, MarkerQuery>(
  (ref, query) => ref.watch(stashRepositoryProvider).countMarkers(query),
);

class GroupListNotifier extends PagedNotifier<Group, GroupQuery> {
  GroupListNotifier(super.arg);

  @override
  String idOf(Group item) => item.id;

  @override
  Future<PageResult<Group>> fetchPage(GroupQuery arg, int page, int perPage) =>
      ref.read(stashRepositoryProvider).findGroups(arg, page: page, perPage: perPage);
}

final groupListProvider =
    AsyncNotifierProvider.autoDispose.family<GroupListNotifier, PagedState<Group>, GroupQuery>(GroupListNotifier.new);

final groupProvider = FutureProvider.autoDispose.family<Group, String>(
  (ref, id) => ref.watch(stashRepositoryProvider).findGroup(id),
);

/// The ids of the groups a scene is in ("Add to group", PL-1).
final sceneGroupIdsProvider = FutureProvider.autoDispose.family<Set<String>, String>(
  (ref, sceneId) async => {for (final g in await ref.watch(stashRepositoryProvider).sceneGroups(sceneId)) g.groupId},
);
