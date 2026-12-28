import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/server_config.dart';

import '../../l10n/l10n.dart';
import '../library/library_page.dart';
import '../performers/performer_page.dart';
import '../player/player_providers.dart';
import '../search/search_page.dart';
import '../shorts/shorts_page.dart';
import '../studios/studio_page.dart';
import '../tags/tag_page.dart';
import '../tags/tags_page.dart';
import 'nav_bar_config.dart';

/// A destination of the bottom navigation bar. Which ones are shown, and in
/// which order, is configured in the settings ([navBarConfigProvider]).
/// Tabs with a [section] show that part of the library on its own.
enum AppTab {
  home(Icons.home_outlined, Icons.home),
  shorts(Icons.slow_motion_video_outlined, Icons.slow_motion_video),
  search(Icons.search, Icons.saved_search),
  library(Icons.video_library_outlined, Icons.video_library),
  performers(Icons.people_outline, Icons.people),
  studios(Icons.subscriptions_outlined, Icons.subscriptions),

  /// The favorite performers and their newest scenes (SUB-1).
  subscriptions(Icons.favorite_border, Icons.favorite),
  tags(Icons.sell_outlined, Icons.sell),
  scenes(Icons.movie_outlined, Icons.movie, LibrarySection.scenes),
  history(Icons.history, Icons.history, LibrarySection.history),
  watchLater(Icons.watch_later_outlined, Icons.watch_later, LibrarySection.watchLater),
  groups(Icons.playlist_play, Icons.playlist_play, LibrarySection.groups),
  markers(Icons.bookmarks_outlined, Icons.bookmarks, LibrarySection.markers),
  images(Icons.image_outlined, Icons.image, LibrarySection.images),
  galleries(Icons.photo_library_outlined, Icons.photo_library, LibrarySection.galleries),

  /// Library stats and server info.
  stats(Icons.insights_outlined, Icons.insights, LibrarySection.stats),

  /// The user's own things (history, watch later, groups, markers) and
  /// every view not in the bar (NAV-1/3); always in the bar, by default
  /// last. Replaces the former "all views" tab.
  you(Icons.account_circle_outlined, Icons.account_circle);

  const AppTab(this.icon, this.selectedIcon, [this.section]);

  final IconData icon;
  final IconData selectedIcon;
  final LibrarySection? section;

  /// Short label under the icon in the bar.
  String label(AppLocalizations l) => switch (this) {
        home => l.tabHome,
        shorts => l.tabShorts,
        performers => l.tabPerformers,
        studios => l.tabStudios,
        subscriptions => l.tabSubscriptions,
        library => l.tabLibrary,
        watchLater => l.tabWatchLater,
        tags => l.tabTags,
        search => l.tabSearch,
        you => l.tabYou,
        _ => section!.label(l),
      };

  /// Full name in the settings list.
  String title(AppLocalizations l) => switch (this) {
        stats => l.statsAndServer,
        _ => section?.label(l) ?? label(l),
      };
}

/// The selected tab. Starts on the first tab of the bar, and moves there
/// when the selected tab is hidden in the settings.
class CurrentTabNotifier extends Notifier<AppTab> {
  @override
  AppTab build() {
    ref.listen(navBarConfigProvider, (_, config) {
      if (!config.isVisible(state)) state = config.visible.first;
    });
    return ref.read(navBarConfigProvider).visible.first;
  }

  void select(AppTab tab) => state = tab;
}

final currentTabProvider = NotifierProvider<CurrentTabNotifier, AppTab>(CurrentTabNotifier.new);

/// Each tab has its own navigator so pushed pages keep the bottom bar and the
/// miniplayer visible, like YouTube.
///
/// New keys per server: with the same GlobalKeys, the shell rebuilt for a
/// new server would take over the old navigators, including pages opened on
/// the old server (a studio, a performer, ...).
final tabNavigatorKeysProvider = Provider<Map<AppTab, GlobalKey<NavigatorState>>>((ref) {
  final server = ref.watch(activeServerIdProvider);
  return {for (final tab in AppTab.values) tab: GlobalKey<NavigatorState>(debugLabel: '${tab.name}@$server')};
});

/// The scroll controller of each tab's root page, given to its lists as
/// their [PrimaryScrollController], so re-selecting the tab can scroll them
/// to the top. New ones per server, like the navigators.
final tabScrollControllersProvider = Provider<Map<AppTab, ScrollController>>((ref) {
  ref.watch(activeServerIdProvider);
  final controllers = {for (final tab in AppTab.values) tab: ScrollController(debugLabel: tab.name)};
  ref.onDispose(() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
  });
  return controllers;
});

/// Re-selecting the current tab, like YouTube: back to its root page, or
/// when already there, scrolls its lists to the top.
void reselectTab(NavigatorState? navigator, ScrollController controller) {
  if (navigator != null && navigator.canPop()) {
    navigator.popUntil((route) => route.isFirst);
  } else if (controller.hasClients) {
    controller.animateTo(0, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic);
  }
}

/// Pushes [page] onto the current tab. Works from anywhere, including the
/// expanded player (which lives above the tab navigators).
void openPage(WidgetRef ref, Widget page) {
  if (ref.read(nowPlayingProvider) != null) ref.read(nowPlayingProvider.notifier).collapse();
  final navigator = ref.read(tabNavigatorKeysProvider)[ref.read(currentTabProvider)]!.currentState;
  navigator?.push(_TabPageRoute(builder: (_) => page));
}

/// A page can be current in its own navigator even under the player or in
/// another tab. Don't let it claim Android's predictive back gesture there:
/// committing the gesture would pop the page directly, bypassing AppShell.
class _TabPageRoute extends MaterialPageRoute<void> {
  _TabPageRoute({required super.builder});

  @override
  bool get popGestureEnabled {
    if (!super.popGestureEnabled) return false;
    final container = ProviderScope.containerOf(navigator!.context, listen: false);
    final tab = container.read(currentTabProvider);
    return container.read(tabNavigatorKeysProvider)[tab]!.currentState == navigator &&
        !playerHandlesBack(container);
  }
}

/// Read the height when back starts, without rebuilding on every animation frame.
bool playerHandlesBack(ProviderContainer container) =>
    container.read(nowPlayingProvider) != null &&
    !container.read(shortsActiveProvider) &&
    container.read(miniplayerHeightProvider).value > kMiniPlayerHeight;

void openPerformer(WidgetRef ref, String id) => openPage(ref, PerformerPage(performerId: id));

void openStudio(WidgetRef ref, String id) => openPage(ref, StudioPage(studioId: id));

/// Opens the search, starting on [scope] (e.g. images from the library).
void openSearch(WidgetRef ref, {SearchScope scope = SearchScope.scenes}) =>
    openPage(ref, SearchPage(initialScope: scope));

void openTag(WidgetRef ref, String id) => openPage(ref, TagPage(tagId: id));

void openTags(WidgetRef ref) => openPage(ref, const TagsPage());

/// Notices a double tap on a tab of the bar or rail (two taps on the same
/// tab within [kDoubleTapTimeout]); the "You" tab's opens the server
/// switcher.
class TabDoubleTap {
  AppTab? _tab;
  DateTime? _at;

  /// Records a tap on [tab]; true when it completes a double tap.
  bool tap(AppTab tab, DateTime now) {
    final at = _at;
    final double = tab == _tab && at != null && now.difference(at) <= kDoubleTapTimeout;
    _tab = double ? null : tab;
    _at = double ? null : now;
    return double;
  }
}

final tabDoubleTapProvider = Provider<TabDoubleTap>((ref) => TabDoubleTap());
