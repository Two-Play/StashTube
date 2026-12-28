import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/haptics.dart';
import '../../core/config/server_config.dart';
import '../../core/config/theme.dart';
import '../../data/models/list_queries.dart';
import '../../l10n/l10n.dart';
import '../../widgets/scene_feed.dart';
import '../search/search_page.dart';
import '../performers/performers_page.dart';
import '../shell/navigation.dart';
import '../studios/studios_page.dart';
import '../tags/tags_page.dart';
import 'galleries_tab.dart';
import 'groups.dart';
import 'images_tab.dart';
import 'library_menu_tip.dart';
import 'library_title.dart';
import 'markers_tab.dart';
import 'stats_tab.dart';
import 'watch_later_tab.dart';
import '../auth/server_avatar.dart';

/// The parts of the library. The [media] are the tabs of [LibraryPage]; the
/// user's own lists and the stats are on the "You" page (NAV-1). Each can
/// also be its own tab in the navigation bar ([LibrarySectionPage], 13.7).
enum LibrarySection {
  scenes(Icons.movie_outlined),
  history(Icons.history),
  watchLater(Icons.watch_later_outlined),
  groups(Icons.playlist_play),
  markers(Icons.bookmarks_outlined),
  images(Icons.image_outlined),
  galleries(Icons.photo_library_outlined),
  stats(Icons.insights_outlined);

  const LibrarySection(this.icon);

  final IconData icon;

  /// The tabs of [LibraryPage]: the server's media.
  static const media = [scenes, images, galleries];

  String label(AppLocalizations l) => switch (this) {
        scenes => l.libraryScenes,
        history => l.libraryHistory,
        watchLater => l.libraryWatchLater,
        groups => l.libraryGroups,
        markers => l.libraryMarkers,
        images => l.libraryImages,
        galleries => l.libraryGalleries,
        stats => l.libraryStats,
      };

  /// What the app bar's search button searches in this section.
  SearchScope get searchScope => switch (this) {
        images => SearchScope.images,
        galleries => SearchScope.galleries,
        _ => SearchScope.scenes,
      };

  Widget body(AppLocalizations l) => switch (this) {
        scenes => SceneFeedView(
            initialQuery: SceneQuery(sort: SceneSort.recentlyAdded),
            layout: SceneFeedLayout.grid,
            showCount: true,
            filterable: true,
          ),
        history => SceneFeedView(
            initialQuery: SceneQuery(sort: SceneSort.lastPlayed, playedOnly: true),
            sorts: const [],
            layout: SceneFeedLayout.list,
            emptyMessage: l.historyEmpty,
            emptyIcon: Icons.history,
            emptyHint: l.historyEmptyHint,
          ),
        watchLater => const WatchLaterTab(),
        groups => const GroupsTab(),
        markers => const MarkersTab(),
        images => const ImagesTab(),
        galleries => const GalleriesTab(),
        stats => const StatsTab(),
      };
}

/// What the library's title menu offers, in groups: the media, the
/// channels and collections, and the user's own lists.
const libraryMenu = [
  [AppTab.scenes, AppTab.images, AppTab.galleries, AppTab.markers],
  [AppTab.performers, AppTab.studios, AppTab.tags, AppTab.groups],
  [AppTab.history, AppTab.watchLater, AppTab.stats],
];

/// The views [LibraryPage] can show, in the menu's order.
final libraryViews = [for (final group in libraryMenu) ...group];

/// The view [LibraryPage] shows, one of [libraryViews]; stored for all
/// servers, so the library opens where it was left.
class LibraryViewNotifier extends Notifier<AppTab> {
  static const _key = 'library_section';

  @override
  AppTab build() {
    try {
      final stored = AppTab.values.asNameMap()[ref.watch(sharedPreferencesProvider).getString(_key)];
      return libraryViews.contains(stored) ? stored! : AppTab.scenes;
    } catch (_) {
      return AppTab.scenes;
    }
  }

  Future<void> set(AppTab view) async {
    if (!libraryViews.contains(view) || view == state) return;
    state = view;
    await ref.read(sharedPreferencesProvider).setString(_key, view.name);
  }
}

final libraryViewProvider = NotifierProvider<LibraryViewNotifier, AppTab>(LibraryViewNotifier.new);

/// The page of a [libraryViews] entry, the same as its tab in the bar.
Widget libraryViewPage(AppTab view) => switch (view) {
      AppTab(:final section?) => LibrarySectionPage(section: section),
      AppTab.performers => const PerformersPage(),
      AppTab.studios => const StudiosPage(),
      AppTab.tags => const TagsPage(),
      _ => throw ArgumentError('$view is not in the library'),
    };

/// Library tab: one of [libraryViews] at a time, its page with the app bar
/// it has as a tab of its own, except that the title is the menu
/// ([LibrarySectionMenu], through [LibraryTitleScope]) that picks the view.
/// A view is built on its first visit and kept (scroll position, loaded
/// pages, filters) while another one shows. On the first visit a one-time
/// tip points at the menu ([showLibraryMenuTip]).
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final _visited = <AppTab>{};

  /// The scroll controllers of the views while they are hidden: only the
  /// shown one gets the tab's, or re-selecting the tab would scroll them all
  /// to the top.
  final _hiddenScroll = <AppTab, ScrollController>{};
  final _menuKey = GlobalKey<PopupMenuButtonState<AppTab>>();
  ValueListenable<TickerModeData>? _tickerMode;
  bool _tipPending = false;
  Timer? _retry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tickerMode = TickerMode.getValuesNotifier(context);
    if (tickerMode != _tickerMode) {
      _tickerMode?.removeListener(_maybeShowTip);
      _tickerMode = tickerMode..addListener(_maybeShowTip);
    }
    _maybeShowTip();
  }

  @override
  void dispose() {
    _retry?.cancel();
    _tickerMode?.removeListener(_maybeShowTip);
    for (final controller in _hiddenScroll.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Shows the tip once the library is really on screen: its tab selected
  /// (a hidden tab's tickers are off), on top of its navigator, not behind
  /// the open player.
  void _maybeShowTip() {
    _retry?.cancel();
    if (_tipPending || ref.read(libraryMenuTipSeenProvider)) return;
    if (!(_tickerMode?.value.enabled ?? true)) return;
    _tipPending = true;
    // After the frame: the title has its place, and a dialog (the theme
    // welcome, what's new) may still be on its way.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      _tipPending = false;
      if (!mounted || ref.read(libraryMenuTipSeenProvider)) return;
      if (!(_tickerMode?.value.enabled ?? true)) return;
      final box = _menuKey.currentContext?.findRenderObject();
      // Something covers the library (a page pushed in its tab, a dialog
      // or sheet over the app): try again in a moment.
      if (!(ModalRoute.of(context)?.isCurrent ?? true) ||
          Navigator.of(context, rootNavigator: true).canPop() ||
          box is! RenderBox ||
          !box.hasSize ||
          !box.attached) {
        _retry = Timer(const Duration(seconds: 1), _maybeShowTip);
        return;
      }
      final target = box.localToGlobal(Offset.zero) & box.size;
      unawaited(ref.read(libraryMenuTipSeenProvider.notifier).markSeen());
      final open = await showLibraryMenuTip(context, target);
      if (open == true && mounted) _menuKey.currentState?.showButtonMenu();
    });
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(libraryViewProvider);
    _visited.add(view);
    final tabScroll = PrimaryScrollController.maybeOf(context);
    return IndexedStack(
      index: libraryViews.indexOf(view),
      children: [
        for (final v in libraryViews)
          if (!_visited.contains(v))
            const SizedBox.shrink()
          else
            // Hidden views keep their state but don't tick, and their
            // create buttons don't take part in page transitions (heroes
            // with the same tag).
            HeroMode(
              enabled: v == view,
              child: TickerMode(
                enabled: v == view,
                child: PrimaryScrollController(
                  controller: (v == view ? tabScroll : null) ?? (_hiddenScroll[v] ??= ScrollController()),
                  child: LibraryTitleScope(
                    title: LibrarySectionMenu(
                      menuKey: v == view ? _menuKey : null,
                      view: v,
                      onSelected: (picked) => ref.read(libraryViewProvider.notifier).set(picked),
                    ),
                    child: libraryViewPage(v),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

/// The library's title: the shown view with a ▾, opening a menu of
/// [libraryMenu]'s groups.
class LibrarySectionMenu extends StatelessWidget {
  const LibrarySectionMenu({super.key, required this.view, required this.onSelected, this.menuKey});

  final AppTab view;

  /// The [PopupMenuButton]'s key, to open the menu from the tip.
  final GlobalKey<PopupMenuButtonState<AppTab>>? menuKey;
  final ValueChanged<AppTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return PopupMenuButton<AppTab>(
      key: menuKey,
      tooltip: l.librarySectionMenu,
      initialValue: view,
      position: PopupMenuPosition.under,
      onSelected: (v) {
        Haptics.selection();
        onSelected(v);
      },
      itemBuilder: (context) => [
        for (final (i, group) in libraryMenu.indexed) ...[
          if (i > 0) const PopupMenuDivider(),
          for (final v in group)
            PopupMenuItem(
              value: v,
              child: Row(
                children: [
                  Icon(v == view ? v.selectedIcon : v.icon, color: v == view ? scheme.primary : null),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(child: Text(v.title(l))),
                  if (v == view) Icon(Icons.check, color: scheme.primary),
                ],
              ),
            ),
        ],
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(view.label(l), maxLines: 1, overflow: TextOverflow.ellipsis)),
          const Icon(Icons.arrow_drop_down),
        ],
      ),
    );
  }
}

/// One [LibrarySection] on its own, as a tab of the navigation bar.
class LibrarySectionPage extends ConsumerWidget {
  const LibrarySectionPage({super.key, required this.section});

  final LibrarySection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
        appBar: AppBar(
          title: LibraryTitleScope.titleOr(context, Text(section.label(context.l10n))),
          actions: [
            IconButton(
              tooltip: context.l10n.search,
              icon: const Icon(Icons.search),
              onPressed: () => openSearch(ref, scope: section.searchScope),
            ),
            const ServerAvatarButton(),
          ],
        ),
        body: section.body(context.l10n),
      );
}
