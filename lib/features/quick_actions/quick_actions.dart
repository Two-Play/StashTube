import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/server_config.dart';
import '../../l10n/l10n.dart';
import '../home/random_scene.dart';
import '../player/player_providers.dart';
import '../security/app_icon.dart';
import '../security/app_lock.dart';
import '../shell/nav_bar_config.dart';
import '../shell/navigation.dart';
import '../shell/app_shell.dart';
import 'quick_action_service.dart';

/// The quick actions of the app icon (19.7), in this order.
enum QuickAction {
  random('ic_shortcut_random'),
  shorts('ic_shortcut_shorts'),
  watchLater('ic_shortcut_watch_later'),
  search('ic_shortcut_search');

  const QuickAction(this.icon);

  /// Drawable (Android) and image set (iOS) of the same name.
  final String icon;

  String title(AppLocalizations l) => switch (this) {
        random => l.randomScene,
        shorts => l.tabShorts,
        watchLater => l.tabWatchLater,
        search => l.tabSearch,
      };
}

/// The action picked on the home screen, until the app can do it: it has to
/// be open, unlocked and showing its server.
class PendingQuickActionNotifier extends Notifier<QuickAction?> {
  @override
  QuickAction? build() => null;

  void request(QuickAction action) => state = action;

  /// Returns the pending action and forgets it.
  QuickAction? take() {
    final action = state;
    state = null;
    return action;
  }
}

final pendingQuickActionProvider =
    NotifierProvider<PendingQuickActionNotifier, QuickAction?>(PendingQuickActionNotifier.new);

/// Keeps the icon's menu in step: the actions in the app's language while a
/// server is in use, and none while the icon is disguised. Also takes the
/// picked actions. In `MaterialApp.builder`, for its localizations.
class QuickActionsScope extends ConsumerStatefulWidget {
  const QuickActionsScope({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<QuickActionsScope> createState() => _QuickActionsScopeState();
}

class _QuickActionsScopeState extends ConsumerState<QuickActionsScope> {
  /// What was last sent to the system.
  String? _published;

  @override
  void initState() {
    super.initState();
    ref.read(quickActionServiceProvider).listen((type) {
      if (!mounted) return;
      final action = QuickAction.values.asNameMap()[type];
      // Without a server there is nothing to open; with a disguised icon
      // there are no actions, so this would be a leftover.
      if (action == null ||
          ref.read(serverConfigProvider) == null ||
          ref.read(appIconProvider) != AppIconChoice.stash) {
        return;
      }
      ref.read(pendingQuickActionProvider.notifier).request(action);
    });
  }

  void _publish(AppLocalizations l, {required bool show}) {
    final entries = [
      if (show)
        for (final action in QuickAction.values) (type: action.name, title: action.title(l), icon: action.icon),
    ];
    final key = [for (final e in entries) e.title].join('\n');
    if (key == _published) return;
    _published = key;
    final service = ref.read(quickActionServiceProvider);
    entries.isEmpty ? service.clear() : service.set(entries);
  }

  @override
  Widget build(BuildContext context) {
    final disguised = ref.watch(appIconProvider) != AppIconChoice.stash;
    final hasServer = ref.watch(serverConfigProvider) != null;
    // Unawaited: nothing waits for the menu.
    _publish(context.l10n, show: hasServer && !disguised);
    return widget.child;
  }
}

/// Does a pending quick action once the app is in the foreground and
/// unlocked. Sits in the shell, whose [context] it navigates from.
class QuickActionRunner extends ConsumerStatefulWidget {
  const QuickActionRunner({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<QuickActionRunner> createState() => _QuickActionRunnerState();
}

class _QuickActionRunnerState extends ConsumerState<QuickActionRunner> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _schedule);
    _schedule();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  // After the frame: the lock screen, or the tab's navigator, may just be on
  // its way.
  void _schedule() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _run())
      ..ensureVisualUpdate();
  }

  void _run() {
    if (!mounted || ref.read(pendingQuickActionProvider) == null) return;
    // Android reports the action before the app is shown again, and so
    // before the lock engages: wait until it is resumed.
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) return;
    if (ref.read(appLockedProvider)) return;
    final action = ref.read(pendingQuickActionProvider.notifier).take()!;

    // Close sheets, dialogs and full screens over the app, unless one asks
    // to stay (an editor that is saving).
    final root = Navigator.of(context, rootNavigator: true);
    var blocked = false;
    root.popUntil((route) {
      blocked = !route.isFirst && route.popDisposition == RoutePopDisposition.doNotPop;
      return route.isFirst || blocked;
    });
    if (blocked) return;

    final player = ref.read(nowPlayingProvider.notifier);
    switch (action) {
      case QuickAction.random:
        // The shorts would keep playing under the player.
        if (ref.read(currentTabProvider) == AppTab.shorts) {
          ref.read(currentTabProvider.notifier).select(ref.read(navBarConfigProvider).visible.first);
        }
        playRandomScene(context, ref);
      case QuickAction.shorts:
        _open(AppTab.shorts);
      case QuickAction.watchLater:
        _open(AppTab.watchLater);
      case QuickAction.search:
        if (ref.read(nowPlayingProvider) != null) player.collapse();
        openSearch(ref);
    }
  }

  /// The tab if it is in the bar, else its page on the current one.
  void _open(AppTab tab) {
    if (ref.read(nowPlayingProvider) != null) ref.read(nowPlayingProvider.notifier).collapse();
    if (ref.read(navBarConfigProvider).isVisible(tab)) {
      ref.read(currentTabProvider.notifier).select(tab);
      ref.read(tabNavigatorKeysProvider)[tab]!.currentState?.popUntil((route) => route.isFirst);
    } else {
      openPage(ref, AppShell.rootPage(tab));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(pendingQuickActionProvider, (_, action) {
      if (action != null) _schedule();
    });
    ref.listen(appLockedProvider, (_, locked) {
      if (!locked) _schedule();
    });
    return widget.child;
  }
}
