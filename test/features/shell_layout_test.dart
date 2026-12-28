import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/features/player/player_providers.dart';
import 'package:stash_app_mobile/features/player/sliding_panel.dart';
import 'package:stash_app_mobile/features/shell/app_shell.dart';
import 'package:stash_app_mobile/features/shell/navigation.dart';
import 'package:stash_app_mobile/features/shell/shell_layout.dart';
import 'package:stash_app_mobile/features/shorts/shorts_page.dart';
import 'package:stash_app_mobile/l10n/gen/app_localizations.dart';

import '../helpers.dart';

/// NAV-4: bottom bar on phones, navigation rail from 600 dp, extended rail
/// from 1240 dp.
void main() {
  void setSize(WidgetTester tester, Size size, {EdgeInsets padding = EdgeInsets.zero}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = FakeViewPadding(
      left: padding.left,
      top: padding.top,
      right: padding.right,
      bottom: padding.bottom,
    );
    addTearDown(tester.view.reset);
  }

  group('ShellLayout', () {
    const destinations = <ShellDestination>[
      (icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
      (icon: Icons.slow_motion_video_outlined, selectedIcon: Icons.slow_motion_video, label: 'Shorts'),
      (icon: Icons.search, selectedIcon: Icons.saved_search, label: 'Search'),
      (icon: Icons.video_library_outlined, selectedIcon: Icons.video_library, label: 'Library'),
      (icon: Icons.account_circle_outlined, selectedIcon: Icons.account_circle, label: 'You'),
    ];
    const contentKey = Key('content');
    const panelKey = Key('panel');

    late ValueNotifier<double> height;

    Future<void> pump(
      WidgetTester tester, {
      bool player = false,
      bool hideNavigation = false,
      double textScale = 1,
      List<ShellDestination> destinations = destinations,
    }) async {
      height = ValueNotifier(kMiniPlayerHeight);
      addTearDown(height.dispose);
      await tester.pumpWidget(MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            final maxHeight = MediaQuery.sizeOf(context).height;
            return ShellLayout(
              destinations: destinations,
              selectedIndex: 0,
              onSelect: (_) {},
              playerHeight: height,
              hideNavigation: hideNavigation,
              content: const SizedBox.expand(key: contentKey),
              miniplayer: !player
                  ? null
                  : SlidingPanel(
                      controller: SlidingPanelController(),
                      height: height,
                      minHeight: kMiniPlayerHeight,
                      maxHeight: maxHeight,
                      builder: (_, _) => const ColoredBox(key: panelKey, color: Colors.red),
                    ),
            );
          },
        ),
      ));
    }

    testWidgets('bottom bar below 600 dp', (tester) async {
      setSize(tester, const Size(400, 800));
      await pump(tester);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(tester.getRect(find.byKey(contentKey)).left, 0);
    });

    testWidgets('navigation rail with labels from 600 dp, content right of it', (tester) async {
      setSize(tester, const Size(1024, 768));
      await pump(tester);
      expect(find.byType(NavigationBar), findsNothing);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isFalse);
      expect(rail.labelType, NavigationRailLabelType.all);
      expect(find.text('Library'), findsOneWidget);
      expect(tester.getRect(find.byKey(contentKey)), const Rect.fromLTRB(ShellNavigationRail.width, 0, 1024, 768));
    });

    testWidgets('extended rail from 1240 dp', (tester) async {
      setSize(tester, const Size(1366, 1024));
      await pump(tester);
      expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).extended, isTrue);
      expect(tester.getRect(find.byKey(contentKey)).left, ShellNavigationRail.extendedWidth);
    });

    testWidgets('long labels at 200 % text fit the rail and the extended rail', (tester) async {
      const long = [
        ...destinations,
        (icon: Icons.history, selectedIcon: Icons.history, label: 'Wiedergabeverlauf und mehr'),
      ];
      for (final width in [1024.0, 1366.0]) {
        setSize(tester, Size(width, 1024));
        await pump(tester, textScale: 2, destinations: long);
        expect(tester.takeException(), isNull, reason: 'at $width');
        expect(find.byType(NavigationRail), findsOneWidget);
      }
    });

    testWidgets('a phone in landscape gets the rail, beside the notch, without overflow', (tester) async {
      setSize(tester, const Size(844, 390), padding: const EdgeInsets.only(left: 47, right: 47, bottom: 21));
      await pump(tester, player: true);
      expect(tester.takeException(), isNull);
      expect(find.byType(NavigationRail), findsOneWidget);
      // The rail takes the notch's safe area; the content doesn't get it again.
      const railRight = 47 + ShellNavigationRail.width;
      expect(tester.getRect(find.byType(NavigationRail)).right, railRight);
      expect(tester.getRect(find.byKey(contentKey)).left, railRight);
      expect(MediaQuery.paddingOf(tester.element(find.byKey(contentKey))).left, 0);
      // The collapsed player sits right of the rail, above the home indicator.
      expect(tester.getRect(find.byKey(panelKey)), const Rect.fromLTRB(railRight, 390 - 21 - kMiniPlayerHeight, 844, 390 - 21));
      expect(tester.getRect(find.byKey(contentKey)).bottom, 390 - 21 - kMiniPlayerHeight);
    });

    testWidgets('the collapsed player sits right of the rail; expanded it covers the rail', (tester) async {
      setSize(tester, const Size(1024, 768));
      await pump(tester, player: true);
      final content = tester.getRect(find.byKey(contentKey));
      expect(tester.getRect(find.byKey(panelKey)), const Rect.fromLTRB(ShellNavigationRail.width, 768 - kMiniPlayerHeight, 1024, 768));
      expect(MediaQuery.sizeOf(tester.element(find.byKey(panelKey))).width, 1024 - ShellNavigationRail.width);

      // Halfway: the panel's left edge moves over the rail; the content
      // keeps its size (no layout jumps while dragging).
      height.value = (768 + kMiniPlayerHeight) / 2;
      await tester.pump();
      final half = tester.getRect(find.byKey(panelKey));
      expect(half.left, inExclusiveRange(0, ShellNavigationRail.width));
      expect(tester.getRect(find.byKey(contentKey)), content);

      height.value = 768;
      await tester.pump();
      expect(tester.getRect(find.byKey(panelKey)), const Rect.fromLTRB(0, 0, 1024, 768));
      expect(MediaQuery.sizeOf(tester.element(find.byKey(panelKey))).width, 1024);
      // A tap where the rail is reaches the player, not the rail.
      final hits = tester.hitTestOnBinding(const Offset(ShellNavigationRail.width / 2, 300));
      final panelBox = tester.renderObject(find.byKey(panelKey));
      expect(hits.path.any((entry) => entry.target == panelBox), isTrue);
      expect(tester.getRect(find.byKey(contentKey)), content);
    });

    testWidgets('the shorts fullscreen hides the rail', (tester) async {
      setSize(tester, const Size(1024, 768));
      await pump(tester, hideNavigation: true);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      expect(tester.getRect(find.byKey(contentKey)).left, 0);
    });
  });

  group('AppShell on a tablet', () {
    late ProviderContainer container;
    // The tabs whose root page was built.
    late Set<AppTab> built;

    Future<void> pumpShell(WidgetTester tester, Size size, {bool playing = false, bool selecting = false}) async {
      setSize(tester, size);
      built = {};
      final prefs = (await tester.runAsync(() async {
        SharedPreferences.setMockInitialValues({});
        return SharedPreferences.getInstance();
      }))!;
      container = ProviderContainer(overrides: [
        ...testServer,
        sharedPreferencesProvider.overrideWithValue(prefs),
        nowPlayingProvider.overrideWith(playing ? _Playing.new : _NothingPlaying.new),
      ]);
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppShell(
            panelBuilder: (_) => const ColoredBox(key: Key('panel'), color: Colors.red),
            pageBuilder: (tab) {
              built.add(tab);
              if (selecting) return const _SelectingPage();
              return Scaffold(
                body: ListView(
                  children: [for (var i = 0; i < 100; i++) SizedBox(height: 50, child: Text('${tab.name} $i'))],
                ),
              );
            },
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('switches tabs through the rail', (tester) async {
      await pumpShell(tester, const Size(1024, 768));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('home 0'), findsOneWidget);

      await tester.tap(find.descendant(of: find.byType(NavigationRail), matching: find.text('Search')));
      await tester.pumpAndSettle();
      expect(container.read(currentTabProvider), AppTab.search);
      expect(find.text('search 0'), findsOneWidget);
      expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).selectedIndex, 2);
    });

    testWidgets('builds a tab only once it is selected, then keeps it', (tester) async {
      await pumpShell(tester, const Size(1024, 768));
      expect(built, {AppTab.home}, reason: 'the other tabs would load their lists at launch');
      expect(find.text('search 0', skipOffstage: false), findsNothing);

      await tester.tap(find.descendant(of: find.byType(NavigationRail), matching: find.text('Search')));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byType(NavigationRail), matching: find.text('Home')));
      await tester.pumpAndSettle();
      expect(built, {AppTab.home, AppTab.search});
      expect(find.text('search 0', skipOffstage: false), findsOneWidget, reason: 'kept while hidden');
    });

    testWidgets('re-selecting the tab in the rail scrolls to the top', (tester) async {
      await pumpShell(tester, const Size(1024, 768));
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      final controller = container.read(tabScrollControllersProvider)[AppTab.home]!;
      expect(controller.offset, greaterThan(0));

      await tester.tap(find.descendant(of: find.byType(NavigationRail), matching: find.text('Home')));
      await tester.pumpAndSettle();
      expect(controller.offset, 0);
    });

    testWidgets('the shorts fullscreen hides the rail', (tester) async {
      await pumpShell(tester, const Size(1024, 768));
      container.read(shortsFullscreenProvider.notifier).set(true);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsNothing);
      container.read(shortsFullscreenProvider.notifier).set(false);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
    });

    testWidgets('back collapses the expanded player before leaving a page', (tester) async {
      await pumpShell(tester, const Size(390, 844), playing: true);
      final navigator = container.read(tabNavigatorKeysProvider)[AppTab.home]!.currentState!;
      navigator.push(MaterialPageRoute<void>(builder: (_) => const Text('detail page')));
      await tester.pumpAndSettle();
      container.read(nowPlayingProvider.notifier).expand();
      await tester.pumpAndSettle();
      final height = container.read(miniplayerHeightProvider);
      expect(height.value, 844);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(height.value, kMiniPlayerHeight);
      expect(navigator.canPop(), isTrue, reason: 'the page stays');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(navigator.canPop(), isFalse);
      expect(find.byKey(const Key('panel')), findsOneWidget);
    });

    testWidgets('back on a tab\'s root is offered to the page first', (tester) async {
      final popped = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') popped.add(call);
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await pumpShell(tester, const Size(390, 844), selecting: true);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('selecting'), findsNothing, reason: 'back ended the selection');
      expect(popped, isEmpty, reason: 'and did not leave the app');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(popped, hasLength(1));
    });

    testWidgets('only the shown tab animates, and not behind the open player', (tester) async {
      await pumpShell(tester, const Size(390, 844), playing: true);
      // The search tab is built once it was shown.
      container.read(currentTabProvider.notifier).select(AppTab.search);
      await tester.pumpAndSettle();
      container.read(currentTabProvider.notifier).select(AppTab.home);
      await tester.pumpAndSettle();
      bool ticking(String text) => TickerMode.valuesOf(tester.element(find.text(text, skipOffstage: false))).enabled;
      expect(ticking('home 0'), isTrue);
      expect(ticking('search 0'), isFalse, reason: 'a hidden tab');

      container.read(nowPlayingProvider.notifier).expand();
      await tester.pumpAndSettle();
      expect(ticking('home 0'), isFalse, reason: 'covered by the player');

      container.read(nowPlayingProvider.notifier).collapse();
      await tester.pumpAndSettle();
      expect(ticking('home 0'), isTrue);
    });

    testWidgets('a phone keeps the bottom bar', (tester) async {
      await pumpShell(tester, const Size(390, 844));
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });
  });
}

class _NothingPlaying extends NowPlayingNotifier {
  @override
  Scene? build() => null;
}

class _Playing extends NowPlayingNotifier {
  @override
  Scene? build() => const Scene(id: '1', title: 'A');
}

/// Like a list with a selection: back ends it before anything else.
class _SelectingPage extends StatefulWidget {
  const _SelectingPage();

  @override
  State<_SelectingPage> createState() => _SelectingPageState();
}

class _SelectingPageState extends State<_SelectingPage> {
  bool _selecting = true;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_selecting,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) setState(() => _selecting = false);
    },
    child: Scaffold(body: Text(_selecting ? 'selecting' : 'idle')),
  );
}
