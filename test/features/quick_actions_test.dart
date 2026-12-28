import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/features/quick_actions/quick_action_service.dart';
import 'package:stash_app_mobile/features/quick_actions/quick_actions.dart';
import 'package:stash_app_mobile/features/security/app_icon.dart';
import 'package:stash_app_mobile/features/security/app_lock.dart';
import 'package:stash_app_mobile/features/shell/navigation.dart';
import 'package:stash_app_mobile/l10n/gen/app_localizations.dart';

class _Service implements QuickActionService {
  void Function(String type)? onAction;
  List<QuickActionEntry> shown = const [];

  @override
  void listen(void Function(String type) onAction) => this.onAction = onAction;

  @override
  Future<void> set(List<QuickActionEntry> entries) async => shown = entries;

  @override
  Future<void> clear() async => shown = const [];

  @override
  Future<void> restore() async {}
}

class _Lock extends AppLockStateNotifier {
  _Lock(this.locked);

  final bool locked;

  @override
  bool build() => locked;
}

class _Icon extends AppIconNotifier {
  _Icon(this.choice);

  final AppIconChoice choice;

  @override
  AppIconChoice build() => choice;
}

void main() {
  final l = lookupAppLocalizations(const Locale('en'));
  late _Service service;

  setUp(() => service = _Service());

  /// The scope and the runner over tab navigators of placeholder pages.
  Future<ProviderContainer> pump(
    WidgetTester tester, {
    bool locked = false,
    bool server = true,
    AppIconChoice icon = AppIconChoice.stash,
  }) async {
    final container = (await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      return ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        serverConfigProvider.overrideWithValue(server ? const ServerConfig(baseUrl: 'http://test') : null),
        activeServerIdProvider.overrideWithValue(server ? 'test' : null),
        appLockedProvider.overrideWith(() => _Lock(locked)),
        appIconProvider.overrideWith(() => _Icon(icon)),
        quickActionServiceProvider.overrideWithValue(service),
      ]);
    }))!;
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => QuickActionsScope(child: child!),
        home: const QuickActionRunner(child: Scaffold(body: Text('shell'))),
      ),
    ));
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('the menu lists the actions in the app language', (tester) async {
    await pump(tester);
    expect([for (final e in service.shown) e.type], ['random', 'shorts', 'watchLater', 'search']);
    expect(service.shown.first.title, l.randomScene);
  });

  testWidgets('without a server there is no menu, and actions are dropped', (tester) async {
    final container = await pump(tester, server: false);
    expect(service.shown, isEmpty);
    service.onAction!('search');
    expect(container.read(pendingQuickActionProvider), isNull);
  });

  testWidgets('a disguised icon has no menu', (tester) async {
    final container = await pump(tester, icon: AppIconChoice.notes);
    expect(service.shown, isEmpty);
    service.onAction!('shorts');
    expect(container.read(pendingQuickActionProvider), isNull);
  });

  testWidgets('an action waits for the app to be unlocked', (tester) async {
    final container = await pump(tester, locked: true);
    service.onAction!('shorts');
    await tester.pumpAndSettle();
    expect(container.read(pendingQuickActionProvider), QuickAction.shorts);
    expect(container.read(currentTabProvider), AppTab.home);

    container.read(appLockedProvider.notifier).unlock();
    await tester.pumpAndSettle();
    expect(container.read(pendingQuickActionProvider), isNull);
    expect(container.read(currentTabProvider), AppTab.shorts);
  });

  testWidgets('an action that arrives before the app is shown again waits', (tester) async {
    final container = await pump(tester);
    addTearDown(() => tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed));
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    service.onAction!('shorts');
    await tester.pump();
    expect(container.read(currentTabProvider), AppTab.home);

    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(container.read(currentTabProvider), AppTab.shorts);
  });

  testWidgets('closes what is on top of the app first', (tester) async {
    final container = await pump(tester);
    showDialog<void>(
      context: tester.element(find.text('shell')),
      builder: (_) => const AlertDialog(content: Text('dialog')),
    );
    await tester.pumpAndSettle();
    service.onAction!('shorts');
    await tester.pumpAndSettle();
    expect(find.text('dialog'), findsNothing);
    expect(container.read(currentTabProvider), AppTab.shorts);
  });
}
