import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/models/gallery.dart';
import 'package:stash_app_mobile/data/models/group.dart';
import 'package:stash_app_mobile/data/models/image_item.dart';
import 'package:stash_app_mobile/data/models/list_queries.dart';
import 'package:stash_app_mobile/data/models/marker.dart';
import 'package:stash_app_mobile/data/models/page_result.dart';
import 'package:stash_app_mobile/data/models/performer.dart';
import 'package:stash_app_mobile/data/models/saved_filter.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/studio.dart';
import 'package:stash_app_mobile/data/models/tag.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/library/images_tab.dart';
import 'package:stash_app_mobile/features/library/library_menu_tip.dart';
import 'package:stash_app_mobile/features/library/library_page.dart';
import 'package:stash_app_mobile/features/performers/performers_page.dart';
import 'package:stash_app_mobile/features/shell/navigation.dart';
import 'package:stash_app_mobile/features/studios/studios_page.dart';
import 'package:stash_app_mobile/features/you/you_page.dart';
import 'package:stash_app_mobile/widgets/scene_shelf.dart';

import '../helpers.dart';

class _Repo implements StashRepository {
  @override
  Future<PageResult<Scene>> findScenes(SceneQuery query, {int page = 1, int perPage = 24}) async => PageResult(
        items: page > 1 ? const [] : [for (var i = 0; i < 5; i++) Scene(id: 'v$i', title: 'Video $i')],
        totalCount: 5,
      );

  @override
  Future<List<Scene>> findScenesByIds(List<String> ids) async => const [];

  @override
  Future<PageResult<Group>> findGroups(GroupQuery query, {int page = 1, int perPage = 24}) async =>
      const PageResult(items: [Group(id: 'g1', name: 'A group', sceneCount: 3)], totalCount: 1);

  @override
  Future<PageResult<Marker>> findMarkers(MarkerQuery query, {int page = 1, int perPage = 24}) async => const PageResult(
        items: [
          Marker(
            id: 'm1',
            title: 'A marker',
            seconds: 12,
            tag: Tag(id: 't1', name: 'A tag'),
            scene: Scene(id: 'v1', title: 'Video 1'),
          ),
        ],
        totalCount: 1,
      );

  @override
  Future<PageResult<Performer>> findPerformers(PerformerQuery query, {int page = 1, int perPage = 24}) async =>
      const PageResult(items: [Performer(id: 'p1', name: 'Celia')], totalCount: 1);

  @override
  Future<PageResult<Studio>> findStudios(StudioQuery query, {int page = 1, int perPage = 24}) async =>
      const PageResult(items: [], totalCount: 0);

  @override
  Future<PageResult<ImageItem>> findImages(ImageQuery query, {int page = 1, int perPage = 24}) async =>
      const PageResult(items: [], totalCount: 0);

  @override
  Future<PageResult<Gallery>> findGalleries(GalleryQuery query, {int page = 1, int perPage = 24}) async =>
      const PageResult(items: [], totalCount: 0);

  @override
  Future<List<SavedFilter>> savedSceneFilters() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late ProviderContainer container;

  /// The "You" tab as AppShell builds it: its navigator and scroll
  /// controller, selected.
  Future<void> pumpYou(WidgetTester tester, {Widget root = const YouPage(), bool tips = false}) async {
    final prefs = (await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      return SharedPreferences.getInstance();
    }))!;
    container = ProviderContainer(overrides: [
      ...(tips ? testServerShowingTips : testServer),
      sharedPreferencesProvider.overrideWithValue(prefs),
      stashRepositoryProvider.overrideWithValue(_Repo()),
    ]);
    addTearDown(container.dispose);
    container.read(currentTabProvider.notifier).select(AppTab.you);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Navigator(
          key: container.read(tabNavigatorKeysProvider)[AppTab.you],
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => PrimaryScrollController(
              controller: container.read(tabScrollControllersProvider)[AppTab.you]!,
              child: root,
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  void tallView(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final (name, page) in const [('performers', PerformersPage()), ('studios', StudiosPage())]) {
    testWidgets('the search button of the $name page is labelled', (tester) async {
      await pumpYou(tester, root: page);
      expect(find.byTooltip('Search'), findsOneWidget);
    });
  }

  testWidgets('shows the shelves, the views and the settings', (tester) async {
    tallView(tester);
    await pumpYou(tester);

    expect(find.widgetWithText(ShelfHeader, 'History'), findsOneWidget);
    expect(find.text('Video 0'), findsWidgets);
    // Watch later is empty: a hint instead of a row.
    expect(find.widgetWithText(ShelfHeader, 'Watch later'), findsOneWidget);
    expect(find.text('Tap "Later" on a scene to watch it afterwards.'), findsOneWidget);
    expect(find.widgetWithText(ShelfHeader, 'Groups'), findsOneWidget);
    expect(find.text('A group'), findsOneWidget);
    expect(find.widgetWithText(ShelfHeader, 'Markers'), findsOneWidget);
    expect(find.text('A marker'), findsOneWidget);

    for (final title in ['Stats', 'Favorites', 'Performers', 'Studios', 'Tags', 'Server tasks', 'Settings', 'Help and guide']) {
      expect(find.widgetWithText(ListTile, title), findsOneWidget, reason: title);
    }
    // Views not in the standard bar, but not those in it.
    expect(find.text('More views'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Scenes'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Galleries'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Home'), findsNothing);
    expect(find.widgetWithText(ListTile, 'Library'), findsNothing);
  });

  testWidgets('a view opens inside the "You" tab', (tester) async {
    tallView(tester);
    await pumpYou(tester);
    final navigator = container.read(tabNavigatorKeysProvider)[AppTab.you]!.currentState!;

    await tester.tap(find.widgetWithText(ListTile, 'Performers'));
    await tester.pumpAndSettle();
    expect(find.byType(PerformersPage), findsOneWidget);
    expect(find.text('Celia'), findsOneWidget);
    expect(navigator.canPop(), isTrue);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.widgetWithText(ShelfHeader, 'History'),
      matching: find.byType(TextButton),
    ));
    await tester.pumpAndSettle();
    expect(find.byWidgetPredicate((w) => w is LibrarySectionPage && w.section == LibrarySection.history),
        findsOneWidget);
  });

  testWidgets('re-selecting "You" scrolls it to the top', (tester) async {
    await pumpYou(tester);
    final controller = container.read(tabScrollControllersProvider)[AppTab.you]!;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0), reason: 'the page follows the tab\'s controller');

    reselectTab(container.read(tabNavigatorKeysProvider)[AppTab.you]!.currentState, controller);
    await tester.pumpAndSettle();
    expect(controller.offset, 0);
  });

  testWidgets('the library picks its view from the title menu and remembers it', (tester) async {
    await pumpYou(tester, root: const LibraryPage());
    expect(find.byType(TabBar), findsNothing);
    final menu = find.byType(LibrarySectionMenu);
    expect(find.descendant(of: menu, matching: find.text('Scenes')), findsOneWidget);

    await tester.tap(menu);
    await tester.pumpAndSettle();
    for (final label in ['Scenes', 'Images', 'Galleries', 'Markers', 'Performers', 'Studios', 'Tags', 'Groups', 'History', 'Watch later']) {
      expect(find.widgetWithText(PopupMenuItem<AppTab>, label), findsOneWidget, reason: label);
    }
    expect(find.byType(PopupMenuDivider), findsNWidgets(2));

    await tester.tap(find.widgetWithText(PopupMenuItem<AppTab>, 'Images'));
    await tester.pumpAndSettle();
    expect(find.descendant(of: menu, matching: find.text('Images')), findsOneWidget);
    expect(find.byType(ImagesTab), findsOneWidget);
    expect(container.read(sharedPreferencesProvider).getString('library_section'), 'images');

    // A channel list: its own page, with the menu as its title.
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PopupMenuItem<AppTab>, 'Performers'));
    await tester.pumpAndSettle();
    expect(find.byType(PerformersPage), findsOneWidget);
    expect(find.descendant(of: find.byType(AppBar), matching: find.byType(LibrarySectionMenu)).hitTestable(), findsOneWidget);
    expect(find.text('Performers').hitTestable(), findsOneWidget, reason: 'only the menu, no second title');
  });

  testWidgets("only the shown library view follows the tab's scroll controller", (tester) async {
    await pumpYou(tester, root: const LibraryPage());
    final controller = container.read(tabScrollControllersProvider)[AppTab.you]!;
    for (final label in ['Performers', 'Tags']) {
      await tester.tap(find.byType(LibrarySectionMenu).hitTestable());
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PopupMenuItem<AppTab>, label));
      await tester.pumpAndSettle();
      expect(controller.positions, hasLength(1), reason: label);
    }
  });

  testWidgets('the first visit points at the title menu once; tapping the spotlight opens it', (tester) async {
    await pumpYou(tester, root: const LibraryPage(), tips: true);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(LibraryMenuTip), findsOneWidget);
    expect(find.text('More in your library'), findsOneWidget);
    expect(container.read(sharedPreferencesProvider).getBool('library_menu_tip_seen'), isTrue);

    // The spotlight sits over the title and opens the menu.
    final title = tester.getRect(find.byType(LibrarySectionMenu));
    await tester.tapAt(title.center);
    await tester.pumpAndSettle();
    expect(find.byType(LibraryMenuTip), findsNothing);
    expect(find.widgetWithText(PopupMenuItem<AppTab>, 'Performers'), findsOneWidget);
  });

  testWidgets('"Got it" closes the tip without opening the menu, and it stays away', (tester) async {
    await pumpYou(tester, root: const LibraryPage(), tips: true);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.byType(LibraryMenuTip), findsNothing);
    expect(find.byType(PopupMenuItem<AppTab>), findsNothing);

    await tester.tap(find.byType(LibrarySectionMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PopupMenuItem<AppTab>, 'Images'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.byType(LibraryMenuTip), findsNothing);
  });
}
