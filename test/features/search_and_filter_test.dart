import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/models/gallery.dart';
import 'package:stash_app_mobile/data/models/image_item.dart';
import 'package:stash_app_mobile/data/models/list_queries.dart';
import 'package:stash_app_mobile/data/models/page_result.dart';
import 'package:stash_app_mobile/data/models/performer.dart';
import 'package:stash_app_mobile/data/models/saved_filter.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/scene_filter.dart';
import 'package:stash_app_mobile/data/models/studio.dart';
import 'package:stash_app_mobile/data/models/tag.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/player/player_providers.dart';
import 'package:stash_app_mobile/features/search/search_history.dart';
import 'package:stash_app_mobile/features/search/search_page.dart';
import 'package:stash_app_mobile/features/shell/app_shell.dart';
import 'package:stash_app_mobile/features/shell/navigation.dart';
import 'package:stash_app_mobile/widgets/scene_feed.dart';
import 'package:stash_app_mobile/widgets/scene_filter_sheet.dart';

import '../fixtures.dart';
import '../helpers.dart';

class FakeRepository implements StashRepository {
  final sceneQueries = <SceneQuery>[];
  final imageQueries = <ImageQuery>[];
  final galleryQueries = <GalleryQuery>[];
  final studioQueries = <StudioQuery>[];
  List<SavedFilter> saved = const [];
  List<Scene> scenes = const [];

  @override
  Future<PageResult<Scene>> findScenes(SceneQuery query, {int page = 1, int perPage = 24}) async {
    sceneQueries.add(query);
    return PageResult(items: scenes, totalCount: scenes.length);
  }

  @override
  Future<PageResult<Performer>> findPerformers(PerformerQuery query, {int page = 1, int perPage = 24}) async =>
      const PageResult(items: [], totalCount: 0);

  @override
  Future<PageResult<Tag>> findTags(TagQuery query, {int page = 1, int perPage = 24}) async => const PageResult(
        items: [Tag(id: '1', name: 'Outdoor', sceneCount: 4)],
        totalCount: 1,
      );

  @override
  Future<List<SavedFilter>> savedSceneFilters() async => saved;

  @override
  Future<PageResult<ImageItem>> findImages(ImageQuery query, {int page = 1, int perPage = 24}) async {
    imageQueries.add(query);
    return const PageResult(items: [], totalCount: 0);
  }

  @override
  Future<PageResult<Gallery>> findGalleries(GalleryQuery query, {int page = 1, int perPage = 24}) async {
    galleryQueries.add(query);
    return const PageResult(items: [], totalCount: 0);
  }

  @override
  Future<PageResult<Studio>> findStudios(StudioQuery query, {int page = 1, int perPage = 24}) async {
    studioQueries.add(query);
    return const PageResult(items: [], totalCount: 0);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Open the real panel without starting a native media player.
class _TestPlayer extends NowPlayingNotifier {
  @override
  Scene? build() => null;

  @override
  void play(Scene scene, {double? at, bool remember = true}) {
    state = scene;
    WidgetsBinding.instance.addPostFrameCallback((_) => expand());
  }
}

void main() {
  late FakeRepository repo;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    repo = FakeRepository();
  });

  ProviderContainer container({bool withPlayer = false}) {
    final c = ProviderContainer(overrides: [
      ...testServer,
      sharedPreferencesProvider.overrideWithValue(prefs),
      stashRepositoryProvider.overrideWithValue(repo),
      if (withPlayer) nowPlayingProvider.overrideWith(_TestPlayer.new),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  group('search history', () {
    test('newest first, case-insensitive de-duplication, capped, persisted', () async {
      final c = container();
      final history = c.read(searchHistoryProvider.notifier);
      await history.add('beach');
      await history.add('Sunset');
      await history.add('BEACH');
      expect(c.read(searchHistoryProvider), ['BEACH', 'Sunset']);

      for (var i = 0; i < 30; i++) {
        await history.add('term $i');
      }
      expect(c.read(searchHistoryProvider), hasLength(SearchHistoryNotifier.maxEntries));
      expect(c.read(searchHistoryProvider).first, 'term 29');
      expect(prefs.getStringList('search_history:test-server')?.first, 'term 29');

      await history.remove('term 29');
      expect(c.read(searchHistoryProvider).first, 'term 28');
      await history.clear();
      expect(c.read(searchHistoryProvider), isEmpty);
    });

    testWidgets('submitted searches appear as recent searches and can be picked again', (tester) async {
      final c = container();
      await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const MaterialApp(home: SearchPage())));
      await tester.pumpAndSettle();
      expect(find.text('Popular tags'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'sunset');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(c.read(searchHistoryProvider), ['sunset']);

      await tester.tap(find.byIcon(Icons.close).first); // clear the field
      await tester.pumpAndSettle();
      expect(find.text('Recent searches'), findsOneWidget);

      await tester.tap(find.widgetWithText(ListTile, 'sunset'));
      await tester.pumpAndSettle();
      expect(repo.sceneQueries.last.search, 'sunset');
    });
  });

  group('search scopes', () {
    Future<void> type(WidgetTester tester, String term) async {
      await tester.enterText(find.byType(TextField), term);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
    }

    testWidgets('Android back gesture collapses the player before leaving search results', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      repo.scenes = [sceneFrom({'title': 'Evening sky'})];
      final c = container(withPlayer: true);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          home: AppShell(
            pageBuilder: (_) => Consumer(
              builder: (_, ref, _) => TextButton(onPressed: () => openSearch(ref), child: const Text('Find')),
            ),
            panelBuilder: (_) => const ColoredBox(color: Colors.black),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Find'));
      await tester.pumpAndSettle();
      await type(tester, 'sky');
      await tester.tap(find.text('Evening sky'));
      await tester.pumpAndSettle();
      final height = c.read(miniplayerHeightProvider);
      expect(height.value, 844);

      // handlePopRoute alone skips Android's predictive page transitions.
      Future<void> send(MethodCall call) async {
        const channel = SystemChannels.backGesture;
        await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          channel.name, channel.codec.encodeMethodCall(call), (_) {},
        );
        await tester.pumpAndSettle();
      }

      const start = MethodCall('startBackGesture', {
        'touchOffset': <double>[5, 300],
        'progress': 0.0,
        'swipeEdge': 0,
      });
      await send(start);
      await send(const MethodCall('cancelBackGesture'));
      expect(height.value, 844);

      await send(start);
      await send(const MethodCall('commitBackGesture'));
      final home = c.read(tabNavigatorKeysProvider)[AppTab.home]!.currentState!;
      expect((home.canPop(), height.value), (true, kMiniPlayerHeight));
      expect(find.text('sky'), findsOneWidget);
      expect(find.text('Evening sky'), findsOneWidget);

      // Back from a different tab must not pop the search hidden behind it.
      c.read(currentTabProvider.notifier).select(AppTab.you);
      await tester.pumpAndSettle();
      await send(start);
      await send(const MethodCall('commitBackGesture'));
      expect(c.read(currentTabProvider), AppTab.home);
      expect(find.text('sky'), findsOneWidget);

      await send(start);
      await send(const MethodCall('commitBackGesture'));
      expect(find.text('Find'), findsOneWidget);
      expect(c.read(nowPlayingProvider)?.title, 'Evening sky');
    });

    testWidgets('one field searches scenes, images, galleries and studios', (tester) async {
      final c = container();
      await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const MaterialApp(home: SearchPage())));
      await tester.pumpAndSettle();

      await type(tester, 'beach');
      expect(repo.sceneQueries.last.search, 'beach');
      // Scene results have the filter button.
      expect(find.byIcon(Icons.tune), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Images'));
      await tester.pumpAndSettle();
      expect(repo.imageQueries.last.search, 'beach');
      // No second search field above the images.
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Search images'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Galleries'));
      await tester.pumpAndSettle();
      expect(repo.galleryQueries.last.search, 'beach');

      await tester.tap(find.widgetWithText(ChoiceChip, 'Studios'));
      await tester.pumpAndSettle();
      expect(repo.studioQueries.last.search, 'beach');
    });

    testWidgets('scene results keep their sort when the term changes', (tester) async {
      repo.scenes = [sceneFrom()];
      final c = container();
      await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const MaterialApp(home: SearchPage())));
      await tester.pumpAndSettle();

      await type(tester, 'beach');
      await tester.tap(find.widgetWithText(ChoiceChip, 'Top rated'));
      await tester.pumpAndSettle();
      expect(repo.sceneQueries.last.sort, SceneSort.topRated);

      await type(tester, 'sunset');
      expect(repo.sceneQueries.last.search, 'sunset');
      expect(repo.sceneQueries.last.sort, SceneSort.topRated);
    });

    testWidgets('opens on the given scope', (tester) async {
      final c = container();
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: SearchPage(initialScope: SearchScope.images)),
      ));
      await tester.pumpAndSettle();
      await type(tester, 'cat');
      expect(repo.imageQueries.last.search, 'cat');
      expect(repo.sceneQueries, isEmpty);
    });
  });

  testWidgets('filter sheet returns the chosen filter', (tester) async {
    final c = container();
    SceneFilter? result;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showSceneFilterSheet(context, SceneFilter.none),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // The sheet scrolls on the small test screen.
    Future<void> pick(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pump();
    }

    await pick('#Outdoor');
    await pick('4\u2605');
    await pick('Over 30 min');
    await pick('1080p+');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(result?.tags.single.id, '1');
    expect(result?.minStars, 4);
    expect(result?.duration, DurationFilter.long);
    expect(result?.resolution, ResolutionFilter.fullHd);
  });

  testWidgets('filter sheet offers unwatched, performers and studios, but not for images', (tester) async {
    SceneFilter? result;
    var forImages = false;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container(),
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                result = await showSceneFilterSheet(context, SceneFilter.none, forImages: forImages),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    Future<void> scrollTo(Finder finder) async {
      await tester.scrollUntilVisible(finder, 200, scrollable: find.descendant(of: find.byType(SceneFilterSheet), matching: find.byType(Scrollable)).first);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await scrollTo(find.text('Unwatched'));
    expect(find.text('Choose performers'), findsOneWidget);
    expect(find.text('Add studio'), findsOneWidget);
    await tester.tap(find.text('Unwatched'));
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(result?.unwatched, isTrue);

    forImages = true;
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.drag(find.descendant(of: find.byType(SceneFilterSheet), matching: find.byType(Scrollable)).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Unwatched'), findsNothing);
    expect(find.text('Choose performers'), findsNothing);
  });

  testWidgets('duration chips change the order and a saved filter restores shortest first', (tester) async {
    repo.saved = [
      const SavedFilter(id: '1', name: 'Quick picks', sceneFilter: {}, sort: 'duration', direction: 'ASC'),
    ];
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container(),
      child: MaterialApp(
        home: Scaffold(body: SceneFeedView(initialQuery: SceneQuery(), showSavedFilters: true)),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.drag(find.text('Newest'), const Offset(-350, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Shortest'));
    await tester.pumpAndSettle();
    expect(repo.sceneQueries.last.sort, SceneSort.shortest);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Longest'));
    await tester.pumpAndSettle();
    expect(repo.sceneQueries.last.sort, SceneSort.longest);

    await tester.tap(find.text('Quick picks'));
    await tester.pumpAndSettle();
    expect(repo.sceneQueries.last.sort, SceneSort.shortest);
  });

  testWidgets('feed applies a saved filter and turns it off again', (tester) async {
    repo.saved = [
      const SavedFilter(id: '1', name: 'Best of', sceneFilter: {'organized': true}, search: 'beach', sort: 'rating'),
    ];
    final c = container();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        home: Scaffold(
          body: SceneFeedView(initialQuery: SceneQuery(), filterable: true, showSavedFilters: true),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Best of'));
    await tester.pumpAndSettle();
    final applied = repo.sceneQueries.last;
    expect(applied.toSceneFilter(), containsPair('organized', true));
    expect(applied.search, 'beach');
    expect(applied.sort, SceneSort.topRated);

    await tester.tap(find.text('Best of'));
    await tester.pumpAndSettle();
    expect(repo.sceneQueries.last.toSceneFilter(), isNull);
    expect(repo.sceneQueries.last.search, isNull);
  });
}
