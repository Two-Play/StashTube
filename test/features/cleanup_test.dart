import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/models/list_queries.dart';
import 'package:stash_app_mobile/data/models/page_result.dart';
import 'package:stash_app_mobile/data/models/performer.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/studio.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/cleanup/cleanup_page.dart';
import 'package:stash_app_mobile/features/cleanup/cleanup_providers.dart';

import '../helpers.dart';

/// A library of [count] scenes, none organized, paged like Stash.
class _Repository implements StashRepository {
  _Repository(int count) {
    for (var i = 1; i <= count; i++) {
      library['$i'] = Scene(id: '$i', title: 'Scene $i', duration: 60);
    }
  }

  final library = <String, Scene>{};
  final updates = <(String, Map<String, dynamic>)>[];
  final deletions = <(List<String>, bool)>[];
  bool failUpdates = false;

  List<Scene> get unorganized => [for (final s in library.values) if (!s.organized) s];

  @override
  Future<PageResult<Scene>> findScenes(SceneQuery query, {int page = 1, int perPage = 24}) async {
    expect(query.unorganizedOnly, isTrue);
    final all = unorganized;
    return PageResult(items: all.skip((page - 1) * perPage).take(perPage).toList(), totalCount: all.length);
  }

  @override
  Future<List<Scene>> findScenesByIds(List<String> ids) async => [for (final id in ids) ?library[id]];

  @override
  Future<Scene> updateScene(String id, Map<String, dynamic> changes) async {
    if (failUpdates) throw const StashApiException('nope');
    updates.add((id, changes));
    final old = library[id]!;
    return library[id] = Scene(
      id: id,
      title: old.title,
      duration: old.duration,
      organized: changes['organized'] as bool? ?? old.organized,
      studio: changes.containsKey('studio_id')
          ? (changes['studio_id'] == null ? null : const Studio(id: '1', name: 'Blender'))
          : old.studio,
      performers: changes['performer_ids'] == null ? old.performers : const [Performer(id: '1', name: 'Ada')],
    );
  }

  @override
  Future<void> deleteScenes(List<String> ids, {required bool deleteFiles}) async {
    deletions.add((ids, deleteFiles));
    ids.forEach(library.remove);
  }

  @override
  Future<PageResult<Studio>> findStudios(StudioQuery query, {int page = 1, int perPage = 24}) async =>
      const PageResult(items: [Studio(id: '1', name: 'Blender')], totalCount: 1);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repository repo;
  late ProviderContainer container;

  Future<ProviderContainer> makeContainer() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        stashRepositoryProvider.overrideWithValue(repo),
        sharedPreferencesProvider.overrideWithValue(prefs),
        ...testServer,
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> pump(WidgetTester tester, {int count = 3}) async {
    repo = _Repository(count);
    container = await makeContainer();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: CleanupPage()),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('a swipe skips; nothing is saved or deleted', (tester) async {
    await pump(tester);
    expect(find.text('Scene 1'), findsOneWidget);
    expect(find.textContaining('1 of 3'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Scene 2'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Scene 3'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('That was the whole stack'), findsOneWidget);
    expect(repo.updates, isEmpty);
    expect(repo.deletions, isEmpty);
  });

  testWidgets('organizing saves and moves on; a failed save stays', (tester) async {
    await pump(tester);
    repo.failUpdates = true;
    await tester.tap(find.text('Organized'));
    await tester.pumpAndSettle();
    expect(find.text('Scene 1'), findsOneWidget);
    expect(find.textContaining('nope'), findsOneWidget);

    repo.failUpdates = false;
    await tester.tap(find.text('Organized'));
    await tester.pumpAndSettle();
    expect(repo.updates.single.$1, '1');
    expect(repo.updates.single.$2, {'organized': true});
    expect(find.text('Scene 2'), findsOneWidget);
  });

  testWidgets('studio is picked with the usual picker and can be cleared', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Blender'));
    await tester.pumpAndSettle();
    expect(repo.updates.single.$2, {'studio_id': '1'});
    expect(find.text('Blender'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    expect(repo.updates.last.$2, {'studio_id': null});
  });

  testWidgets('marked scenes are deleted only after the list is confirmed, files kept', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(repo.deletions, isEmpty, reason: 'only marked');
    expect(find.text('Scene 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Review 2 marked scenes'));
    await tester.pumpAndSettle();
    expect(find.text('Scene 1'), findsOneWidget);
    expect(find.text('Scene 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Keep').last);
    await tester.pumpAndSettle();
    expect(find.text('Scene 2'), findsNothing);

    // Cancelling keeps the mark.
    await tester.tap(find.text('Delete scene'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repo.deletions, isEmpty);
    expect(container.read(cleanupMarksProvider), hasLength(1));

    await tester.tap(find.text('Delete scene'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(repo.deletions.single.$1, ['1']);
    expect(repo.deletions.single.$2, isFalse, reason: 'file deletion is off by default');
    expect(container.read(cleanupMarksProvider), isEmpty);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Scene 3'), findsOneWidget, reason: 'still on the same card');
  });

  testWidgets('an organized scene loses its deletion mark', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Marked for deletion'), findsOneWidget);
    await tester.tap(find.text('Organized'));
    await tester.pumpAndSettle();
    expect(container.read(cleanupMarksProvider), isEmpty);
  });

  test('every scene comes up once, also while organizing shrinks the server list', () async {
    repo = _Repository(60);
    final c = await makeContainer();
    final sub = c.listen(cleanupStackProvider, (_, _) {});
    addTearDown(sub.close);
    final stack = c.read(cleanupStackProvider.notifier);
    await pumpEventQueue();

    var handled = 0;
    while (true) {
      final scenes = c.read(cleanupStackProvider).scenes;
      for (var i = handled; i < scenes.length; i++) {
        // Two of three get organized, the rest skipped.
        if (i % 3 != 0) {
          stack.replace(await repo.updateScene(scenes[i].id, {'organized': true}));
        }
      }
      handled = scenes.length;
      if (c.read(cleanupStackProvider).atEnd) break;
      await stack.loadMore();
    }
    final ids = [for (final s in c.read(cleanupStackProvider).scenes) s.id];
    expect(ids, [for (var i = 1; i <= 60; i++) '$i']);
    expect(c.read(cleanupStackProvider).total, 60);
  });

  test('switching the server forgets the marks', () async {
    repo = _Repository(1);
    SharedPreferences.setMockInitialValues({});
    final server = NotifierProvider<_ServerId, String>(_ServerId.new);
    final c = ProviderContainer(overrides: [
      activeServerIdProvider.overrideWith((ref) => ref.watch(server)),
    ]);
    addTearDown(c.dispose);
    final sub = c.listen(cleanupMarksProvider, (_, _) {});
    addTearDown(sub.close);
    c.read(cleanupMarksProvider.notifier).mark(repo.library['1']!);
    expect(c.read(cleanupMarksProvider), hasLength(1));
    c.read(server.notifier).set('other');
    expect(c.read(cleanupMarksProvider), isEmpty);
  });
}

class _ServerId extends Notifier<String> {
  @override
  String build() => 'first';

  void set(String id) => state = id;
}
