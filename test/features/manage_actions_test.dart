import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/models/gallery.dart';
import 'package:stash_app_mobile/data/models/group.dart';
import 'package:stash_app_mobile/data/models/image_item.dart';
import 'package:stash_app_mobile/data/models/list_queries.dart';
import 'package:stash_app_mobile/data/models/page_result.dart';
import 'package:stash_app_mobile/data/models/performer.dart';
import 'package:stash_app_mobile/data/models/saved_filter.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/studio.dart';
import 'package:stash_app_mobile/data/models/tag.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/edit/edit_common.dart';
import 'package:stash_app_mobile/features/edit/edit_pages.dart';
import 'package:stash_app_mobile/features/library/gallery_page.dart';
import 'package:stash_app_mobile/features/library/groups.dart';
import 'package:stash_app_mobile/features/player/player_providers.dart';
import 'package:stash_app_mobile/widgets/scene_feed.dart';

import '../helpers.dart';

/// A small library; records every change the forms and menus send.
class _Repository implements StashRepository {
  final calls = <String>[];
  final bulk = <Map<String, dynamic>>[];
  final merged = <(List<String>, String)>[];
  final bases = <(String?, bool)>[];
  final savedFilters = <SavedFilter>[
    const SavedFilter(id: 'f1', name: 'Favorites', sceneFilter: {}, objectFilter: {'organized': {'value': 'true'}}),
  ];
  var chapters = [const GalleryChapter(id: 'c1', title: 'Start', imageIndex: 1)];

  final queries = <SceneQuery>[];

  @override
  Future<PageResult<Scene>> findScenes(SceneQuery query, {int page = 1, int perPage = 24}) async {
    queries.add(query);
    return _scenes;
  }

  static final _scenes = PageResult(
    items: [for (var i = 0; i < 3; i++) Scene(id: '$i', title: 'Scene $i', tags: const [Tag(id: 't1', name: 'Red'), Tag(id: 't3', name: 'Green')])],
    totalCount: 3,
  );

  @override
  Future<PageResult<Performer>> findPerformers(PerformerQuery query, {int page = 1, int perPage = 24}) async =>
      const PageResult(
        items: [Performer(id: 'p1', name: 'Anna'), Performer(id: 'p2', name: 'Bea')],
        totalCount: 2,
      );

  @override
  Future<PageResult<Tag>> findTags(TagQuery query, {int page = 1, int perPage = 24}) async => const PageResult(
    items: [Tag(id: 't1', name: 'Red'), Tag(id: 't2', name: 'Blue')],
    totalCount: 2,
  );

  @override
  Future<PageResult<Studio>> findStudios(StudioQuery query, {int page = 1, int perPage = 24}) async =>
      const PageResult(items: [Studio(id: 's1', name: 'North')], totalCount: 1);

  @override
  Future<List<String>?> performerUrls(String id) async => null;

  @override
  Future<List<String>?> galleryUrls(String id) async => null;

  @override
  Future<void> deletePerformer(String id) async => calls.add('deletePerformer $id');

  @override
  Future<void> deleteGroup(String id) async => calls.add('deleteGroup $id');

  @override
  Future<void> deleteGallery(String id, {required bool deleteFiles}) async => calls.add('deleteGallery $id $deleteFiles');

  @override
  Future<void> mergePerformers(List<String> sources, String destination) async => merged.add((sources, destination));

  @override
  Future<void> mergeTags(List<String> sources, String destination) async => merged.add((sources, destination));

  @override
  Future<void> mergeScenes(List<String> sources, String destination) async => merged.add((sources, destination));

  @override
  Future<void> bulkUpdateScenes(List<String> ids, Map<String, dynamic> changes) async => bulk.add({'ids': ids, ...changes});

  /// As after a change on the server.
  @override
  Future<List<Scene>> findScenesByIds(List<String> ids) async => [
    for (final id in ids)
      Scene(id: id, title: 'Scene $id', streamUrl: 'http://s/$id', tags: const [Tag(id: 'new', name: 'New')]),
  ];

  @override
  Future<Group> findGroup(String id) async => Group(id: id, name: 'Trip');

  @override
  Future<Gallery> findGallery(String id) async => Gallery(id: id, title: 'Holiday', imageCount: 2);

  @override
  Future<List<GalleryChapter>> galleryChapters(String galleryId) async => chapters;

  @override
  Future<void> updateGalleryChapter(String id, {String? title, int? imageIndex}) async {
    calls.add('renameChapter $id $title');
    chapters = [GalleryChapter(id: id, title: title!, imageIndex: 1)];
  }

  @override
  Future<void> deleteGalleryChapter(String id) async {
    calls.add('deleteChapter $id');
    chapters = [];
  }

  @override
  Future<void> resetGalleryCover(String galleryId) async => calls.add('resetCover $galleryId');

  @override
  Future<PageResult<ImageItem>> findImages(ImageQuery query, {int page = 1, int perPage = 24}) async =>
      const PageResult(items: [ImageItem(id: 'i1', title: 'One')], totalCount: 1);

  @override
  Future<List<SavedFilter>> savedSceneFilters() async => savedFilters;

  @override
  Future<String> saveSceneFilter({
    String? id,
    required String name,
    required SceneQuery query,
    SavedFilter? base,
    bool keepSort = false,
  }) async {
    bases.add((base?.id, keepSort));
    calls.add('saveFilter ${id ?? 'new'} $name');
    savedFilters.add(
      SavedFilter(
        id: 'f2',
        name: name,
        sceneFilter: const {'rating100': {'value': 79, 'modifier': 'GREATER_THAN'}},
      ),
    );
    return 'f2';
  }

  @override
  Future<void> renameSavedFilter(SavedFilter filter, String name) async => calls.add('renameFilter ${filter.id} $name');

  @override
  Future<void> deleteSavedFilter(String id) async => calls.add('deleteFilter $id');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repository repo;
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester, Widget home) async {
    repo = _Repository();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        stashRepositoryProvider.overrideWithValue(repo),
        sharedPreferencesProvider.overrideWithValue(prefs),
        ...testServer,
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: MaterialApp(home: home)));
    await _settle(tester);
  }

  /// A page that opens [form] as an editor; it closes when the form deleted.
  Widget pageWith(Widget form) => Scaffold(
    body: Builder(
      builder: (context) => Center(
        child: TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('channel')),
                body: Consumer(
                  builder: (context, ref, _) => TextButton(
                    onPressed: () => closeIfDeleted(context, openEditor(context, ref, form)),
                    child: const Text('edit'),
                  ),
                ),
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );

  Future<void> tapVisible(WidgetTester tester, Finder finder, {Finder? list}) async {
    final scrollable = list == null
        ? find.byType(Scrollable).last
        : find.descendant(of: list, matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(finder, 200, scrollable: scrollable);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('edit forms', () {
    testWidgets('deleting a performer closes the form and the page', (tester) async {
      await pump(tester, pageWith(const PerformerEditPage(performer: Performer(id: 'p1', name: 'Anna'))));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('edit'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Delete performer'), list: find.byType(ListView).last);
      expect(find.text('Delete performer?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(repo.calls, ['deletePerformer p1']);
      expect(find.text('channel'), findsNothing, reason: 'the page of the deleted performer closed');
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('merges other performers into this one', (tester) async {
      await pump(tester, pageWith(const PerformerEditPage(performer: Performer(id: 'p1', name: 'Anna'))));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('edit'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Merge other performers into this one'), list: find.byType(ListView).last);
      // The performer itself isn't offered.
      expect(find.widgetWithText(CheckboxListTile, 'Anna'), findsNothing);
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Bea'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Bea will be merged into Anna'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Merge'));
      await tester.pumpAndSettle();
      expect(repo.merged.single.$1, ['p2']);
      expect(repo.merged.single.$2, 'p1');
    });

    testWidgets('merges other tags into this one', (tester) async {
      await pump(tester, pageWith(const TagEditPage(tag: Tag(id: 't1', name: 'Red'))));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('edit'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Merge other tags into this one'), list: find.byType(ListView).last);
      await tester.tap(find.widgetWithText(CheckboxListTile, '#Blue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Merge'));
      await tester.pumpAndSettle();
      expect(repo.merged.single.$1, ['t2']);
      expect(repo.merged.single.$2, 't1');
    });
  });

  testWidgets('a group is deleted from its menu', (tester) async {
    await pump(tester, const GroupPage(groupId: 'g1'));
    await tester.tap(find.byType(PopupMenuButton<void>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete group'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await _settle(tester);
    expect(repo.calls, ['deleteGroup g1']);
  });

  testWidgets('a gallery shows its chapters, renames and deletes them, resets the cover', (tester) async {
    await pump(tester, const GalleryPage(galleryId: 'g1'));
    expect(find.text('Chapters'), findsOneWidget);
    expect(find.text('Start \u00B7 1'), findsOneWidget);

    await tester.longPress(find.text('Start \u00B7 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename chapter'));
    await tester.pumpAndSettle();
    await tester.enterText(_dialogField, 'Beach');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await _settle(tester);
    expect(repo.calls.last, 'renameChapter c1 Beach');
    expect(find.text('Beach \u00B7 1'), findsOneWidget);

    await tester.longPress(find.text('Beach \u00B7 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete chapter'));
    await _settle(tester);
    expect(repo.calls.last, 'deleteChapter c1');
    expect(find.text('Chapters'), findsNothing);

    await tester.tap(find.byType(PopupMenuButton<void>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset cover'));
    await _settle(tester);
    expect(repo.calls.last, 'resetCover g1');

    await tester.tap(find.byType(PopupMenuButton<void>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete gallery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Also delete the zip, or the folder\'s images, from disk'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await _settle(tester);
    expect(repo.calls.last, 'deleteGallery g1 true');
  });

  group('scene list', () {
    Widget feed() => Scaffold(
      body: SceneFeedView(
        initialQuery: SceneQuery(),
        sorts: const [],
        filterable: true,
        showSavedFilters: true,
        layout: SceneFeedLayout.list,
      ),
    );

    Future<void> select(WidgetTester tester, List<String> titles) async {
      // The last change's snack bar would cover the selection bar.
      tester.state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger)).clearSnackBars();
      await tester.pumpAndSettle();
      await tester.longPress(find.text(titles.first));
      await _settle(tester);
      for (final t in titles.skip(1)) {
        await tester.tap(find.text(t));
        await _settle(tester);
      }
    }

    Future<void> action(WidgetTester tester, String label) async {
      await tester.tap(find.byTooltip('More actions'));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text(label));
    }

    testWidgets('adds tags to the selected scenes', (tester) async {
      await pump(tester, feed());
      await select(tester, ['Scene 0', 'Scene 1']);
      await tester.tap(find.byTooltip('Add tags'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CheckboxListTile, '#Blue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await _settle(tester);
      expect(repo.bulk.single, {
        'ids': ['0', '1'],
        'tag_ids': {'ids': ['t2'], 'mode': 'ADD'},
      });
      expect(find.text('2 scenes changed'), findsOneWidget);
    });

    testWidgets('removes only the tags picked from those the selection has', (tester) async {
      await pump(tester, feed());
      await select(tester, ['Scene 0', 'Scene 2']);
      await action(tester, 'Remove tags');
      // Only their tags are offered, and none is picked yet.
      final tiles = tester.widgetList<CheckboxListTile>(find.byType(CheckboxListTile));
      expect(tiles.map((t) => ((t.title! as Text).data, t.value)), [('#Green', false), ('#Red', false)]);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Remove')).onPressed, isNull);

      await tester.tap(find.text('#Red'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove 1'));
      await _settle(tester);
      expect(repo.bulk.single['tag_ids'], {'ids': ['t1'], 'mode': 'REMOVE'});
    });

    testWidgets('says when there are no performers to remove', (tester) async {
      await pump(tester, feed());
      await select(tester, ['Scene 0']);
      await action(tester, 'Remove performers');
      expect(find.text('The selected scenes have none.'), findsOneWidget);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Remove')).onPressed, isNull);
    });

    testWidgets("the player's scenes show what a bulk edit changed", (tester) async {
      await pump(tester, feed());
      Scene old(String id) => Scene(id: id, title: 'Scene $id', streamUrl: 'http://s/$id');
      container.read(nowPlayingProvider.notifier).state = old('0');
      container.read(playQueueProvider.notifier).set(PlayQueue(title: 'q', scenes: [old('0'), old('1')]));
      container.read(playerHistoryProvider.notifier).push((scene: old('2'), at: 7));

      await select(tester, ['Scene 0', 'Scene 1', 'Scene 2']);
      await action(tester, 'Mark as organized');
      await _settle(tester);
      expect(container.read(nowPlayingProvider)!.tags.map((t) => t.id), contains('new'));
      final queue = container.read(playQueueProvider)!;
      expect(queue.scenes.map((s) => s.tags.length), [1, 1]);
      final left = container.read(playerHistoryProvider).back.single;
      expect((left.scene.tags.single.id, left.at), ('new', 7));
    });

    testWidgets('adds performers, sets the studio and rates', (tester) async {
      await pump(tester, feed());
      await select(tester, ['Scene 0']);
      await action(tester, 'Add performers');
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Anna'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await _settle(tester);
      expect(repo.bulk.last['performer_ids'], {'ids': ['p1'], 'mode': 'ADD'});

      await select(tester, ['Scene 1']);
      await action(tester, 'Set studio');
      await tester.tap(find.text('North'));
      await _settle(tester);
      expect(repo.bulk.last['studio_id'], 's1');

      await select(tester, ['Scene 2']);
      await action(tester, 'Rate');
      await tester.tap(find.byTooltip('Rate 3 stars'));
      await _settle(tester);
      expect(repo.bulk.last['rating100'], 60);

      await select(tester, ['Scene 2']);
      await action(tester, 'Mark as not organized');
      expect(repo.bulk.last['organized'], false);
    });

    testWidgets('merges the selected scenes into the one to keep', (tester) async {
      await pump(tester, feed());
      await select(tester, ['Scene 0', 'Scene 2']);
      await action(tester, 'Merge into one scene');
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Scene 2')));
      await _settle(tester);
      expect(repo.merged.single.$1, ['0']);
      expect(repo.merged.single.$2, '2');
    });

    testWidgets('saves the filter, renames and deletes a saved one', (tester) async {
      await pump(tester, feed());
      expect(find.byTooltip('Save filter'), findsNothing, reason: 'nothing to save yet');
      await tester.tap(find.text('Favorites'));
      await _settle(tester);
      await tester.tap(find.byTooltip('Save filter'));
      await tester.pumpAndSettle();
      // With a saved filter on: replace it, or save a new one.
      expect(find.text('Replace "Favorites"'), findsOneWidget);
      await tester.enterText(_dialogField, 'Best');
      await tester.tap(find.widgetWithText(FilledButton, 'Save as new'));
      await _settle(tester);
      expect(repo.calls.last, 'saveFilter new Best');
      expect(repo.bases.last, ('f1', true), reason: 'it builds on the saved filter that is on');
      expect(find.text('Filter "Best" saved'), findsOneWidget);
      // The list now shows the saved filter alone, nothing unsaved on top.
      final selected = tester.widgetList<FilterChip>(find.byType(FilterChip)).where((c) => c.selected);
      expect(selected.map((c) => (c.label as Text).data), ['Best']);
      expect(repo.queries.last.filter.savedFilter, {'rating100': {'value': 79, 'modifier': 'GREATER_THAN'}});
      expect(repo.queries.last.filter.activeCount, 0);

      await tester.longPress(find.text('Favorites'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rename filter'));
      await tester.pumpAndSettle();
      await tester.enterText(_dialogField, 'Faves');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await _settle(tester);
      expect(repo.calls.last, 'renameFilter f1 Faves');

      await tester.longPress(find.text('Favorites'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete filter'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await _settle(tester);
      expect(repo.calls.last, 'deleteFilter f1');
    });
  });
}

final _dialogField = find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField));

/// A few frames: loading placeholders never settle, so no pumpAndSettle.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
