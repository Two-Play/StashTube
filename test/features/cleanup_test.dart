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
import 'package:stash_app_mobile/features/cleanup/cleanup_preview.dart';
import 'package:stash_app_mobile/features/cleanup/cleanup_providers.dart';
import 'package:stash_app_mobile/features/player/player_providers.dart';
import 'package:stash_app_mobile/features/player/preview_seek_bar.dart';
import 'package:stash_app_mobile/widgets/animated_previews.dart';

import '../helpers.dart';
import 'fake_player.dart';

/// A library of [count] scenes, none organized, paged like Stash.
class _Repository implements StashRepository {
  _Repository(int count, {this.streams = false}) {
    for (var i = 1; i <= count; i++) {
      library['$i'] = Scene(id: '$i', title: 'Scene $i', duration: 60, streamUrl: _url('$i'));
    }
  }

  /// Whether the scenes can be played.
  final bool streams;
  String? _url(String id) => streams ? 'http://stash.test/scene/$id/stream' : null;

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
      streamUrl: old.streamUrl,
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

class _Engine implements PreviewEngine {
  @override
  final FakePlayer player = FakePlayer(duration: const Duration(seconds: 60));

  @override
  Widget view(BoxFit fit) => const SizedBox.expand();

  @override
  Future<void> get firstFrame => Future.value();
}

void main() {
  late _Repository repo;
  late ProviderContainer container;
  final engines = <_Engine>[];

  Future<ProviderContainer> makeContainer() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        stashRepositoryProvider.overrideWithValue(repo),
        sharedPreferencesProvider.overrideWithValue(prefs),
        previewEngineProvider.overrideWithValue(() {
          final engine = _Engine();
          engines.add(engine);
          return engine;
        }),
        ...testServer,
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> pump(WidgetTester tester, {int count = 3, bool streams = false}) async {
    engines.clear();
    repo = _Repository(count, streams: streams);
    container = await makeContainer();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: CleanupPage()),
    ));
    await tester.pumpAndSettle();
  }

  /// Lets the card's player open.
  Future<void> open(WidgetTester tester) async {
    await tester.pump(CleanupPreview.openDelay);
    await tester.pumpAndSettle();
  }

  List<FakePlayer> alive() => [for (final e in engines) if (!e.player.disposed) e.player];

  testWidgets('the scene plays muted in its card, from the first stop, in one player', (tester) async {
    await pump(tester, streams: true);
    expect(engines, isEmpty, reason: 'a card swiped past at once opens nothing');
    await open(tester);
    final player = alive().single;
    expect(player.opened.single.uri, 'http://stash.test/scene/1/stream');
    expect(player.openedStarts.single, const Duration(seconds: 6));
    expect(player.volumes, [0]);
    expect(player.state.playing, isTrue);
    expect(container.read(nowPlayingProvider), isNull);

    player.position.add(const Duration(seconds: 6));
    player.position.add(const Duration(seconds: 9));
    await tester.pump();
    expect(player.seeks, [const Duration(seconds: 12)]);

    await tester.tap(find.byTooltip('Unmute'));
    await tester.pumpAndSettle();
    expect(player.volumes.last, 100);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await open(tester);
    expect(player.disposed, isTrue);
    expect(alive().single.opened.single.uri, 'http://stash.test/scene/2/stream');
    expect(alive().single.volumes, [100], reason: 'the sound stays on');
  });

  testWidgets('a drag on the timeline jumps and does not turn the card', (tester) async {
    await pump(tester, streams: true);
    await open(tester);
    final player = alive().single;
    final bar = tester.getRect(find.byType(PreviewSeekBar));
    await tester.dragFrom(bar.centerLeft + const Offset(5, 0), Offset(bar.width * 0.75, 0));
    await tester.pumpAndSettle();
    expect(find.text('Scene 1'), findsOneWidget);
    final target = player.seeks.single;
    expect(target.inSeconds, inInclusiveRange(44, 49));
    // It plays there for a hop, then goes on with the next stop.
    player.position.add(target);
    player.position.add(target + const Duration(seconds: 3));
    await tester.pump();
    expect(player.seeks.last, const Duration(seconds: 54));
    // The touched timeline loaded its thumbnails, which stay cached a while.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
  });

  testWidgets('scrubbing past the end keeps hopping', (tester) async {
    await pump(tester, streams: true);
    await open(tester);
    final player = alive().single;
    final bar = tester.getRect(find.byType(PreviewSeekBar));
    await tester.dragFrom(bar.centerLeft + const Offset(5, 0), Offset(bar.width * 1.2, 0));
    await tester.pumpAndSettle();
    expect(player.seeks, [const Duration(seconds: 57)]);
    player.position.add(const Duration(seconds: 57));
    player.position.add(const Duration(milliseconds: 200));
    await tester.pump();
    expect(player.seeks.last, const Duration(seconds: 6));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
  });

  testWidgets('a tap pauses; covered or hidden, nothing plays', (tester) async {
    await pump(tester, streams: true);
    await open(tester);
    final player = alive().single;
    await tester.tapAt(tester.getCenter(find.byType(CleanupPreview)));
    await tester.pumpAndSettle();
    expect(player.state.playing, isFalse);
    await tester.tap(find.byTooltip('Play'));
    await tester.pumpAndSettle();
    expect(player.state.playing, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pumpAndSettle();
    expect(player.state.playing, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(player.state.playing, isTrue);

    // The list of marked scenes covers the card.
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await open(tester);
    final second = alive().single;
    await tester.tap(find.byTooltip('Review 1 marked scene'));
    await tester.pumpAndSettle();
    expect(second.state.playing, isFalse);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(second.state.playing, isTrue);

    await tester.pumpWidget(const SizedBox());
    expect(alive(), isEmpty);
  });

  testWidgets('saving does not restart the video', (tester) async {
    await pump(tester, streams: true);
    await open(tester);
    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Blender'));
    await tester.pumpAndSettle();
    await open(tester);
    expect(repo.updates, isNotEmpty);
    expect(engines, hasLength(1));
    expect(engines.single.player.opened, hasLength(1));
  });

  testWidgets('with previews off it starts on a tap', (tester) async {
    await pump(tester, streams: true);
    await container.read(feedPreviewsProvider.notifier).set(false);
    await tester.pumpAndSettle();
    engines.clear();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await open(tester);
    expect(engines, isEmpty);
    await tester.tap(find.byTooltip('Play'));
    await tester.pumpAndSettle();
    await open(tester);
    expect(alive().single.state.playing, isTrue);
  });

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
