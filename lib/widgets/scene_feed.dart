import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/haptics.dart';
import '../data/models/list_queries.dart';
import '../data/models/scene.dart';
import '../data/models/saved_filter.dart';
import '../data/providers.dart';
import '../data/repositories/stash_repository.dart';
import '../features/edit/manage_actions.dart' show confirmDelete;
import '../features/edit/bulk_edit.dart';
import 'animated_previews.dart';
import 'auto_preview.dart';
import 'chip_bar.dart';
import 'paged_sliver.dart';
import 'scene_card.dart';
import 'scene_filter_sheet.dart';
import 'scene_selection.dart';
import 'text_input_dialog.dart';
import 'skeleton.dart';
import '../l10n/l10n.dart';

enum SceneFeedLayout {
  /// Full-width YouTube cards ([SceneCard]).
  cards,

  /// Compact rows ([SceneListTile]).
  list,

  /// Dense thumbnail grid ([SceneGridTile]).
  grid,
}

/// A scrollable, refreshable, infinitely loading scene feed with sort chips.
///
/// [headerSlivers] are placed above the chips (app bar, channel header, ...),
/// [belowChipsSlivers] between the chips and the scenes (shelves, ...).
class SceneFeedView extends ConsumerStatefulWidget {
  const SceneFeedView({
    super.key,
    required this.initialQuery,
    this.headerSlivers = const [],
    this.sorts = SceneSort.feed,
    this.layout = SceneFeedLayout.cards,
    this.showCount = false,
    this.refreshable = true,
    this.filterable = false,
    this.showSavedFilters = false,
    this.physics,
    this.emptyMessage,
    this.emptyIcon = Icons.movie_outlined,
    this.emptyHint,
    this.onRefresh,
    this.belowChipsSlivers = const [],
    this.pinChips = true,
    this.chipsTopSpace = 0,
    this.keepChipsTopSpace = false,
    this.unfilteredEmptyView,
    this.selectable = true,
  });

  final SceneQuery initialQuery;
  final List<Widget> headerSlivers;
  final List<SceneSort> sorts;

  final SceneFeedLayout layout;

  /// Show the total number of matching scenes above the list.
  final bool showCount;

  /// Pull-to-refresh; off where a downward swipe means something else
  /// (e.g. minimizing the player).
  final bool refreshable;

  /// Show a filter button (tags, rating, duration, quality) before the sort chips.
  final bool filterable;

  /// Show the user's saved Stash scene filters as a chip row.
  final bool showSavedFilters;

  /// Scroll physics; defaults to always-scrollable platform physics.
  final ScrollPhysics? physics;
  final String? emptyMessage;
  final IconData emptyIcon;
  final String? emptyHint;

  /// Called on pull-to-refresh in addition to reloading the feed, e.g. to
  /// reload content in [headerSlivers].
  final VoidCallback? onRefresh;

  /// Slivers between the chips and the scenes, e.g. the home shelves.
  final List<Widget> belowChipsSlivers;

  /// Keeps the filter button, sort chips and saved filters at the top while
  /// the content scrolls beneath them (HOME-1); on by default, like every
  /// list's chip bar ([PinnedBar]).
  final bool pinChips;

  /// With [pinChips]: space above the chips, e.g. for an app bar laid over
  /// the list. Scrolls away with the content unless [keepChipsTopSpace].
  final double chipsTopSpace;

  /// With [pinChips]: the pinned chips stay [chipsTopSpace] below the top,
  /// e.g. while the overlaid app bar shows. Changes are animated.
  final bool keepChipsTopSpace;

  /// Shown instead of the empty message when there are no scenes at all:
  /// no filter, no search term (e.g. a library Stash hasn't scanned yet).
  final Widget? unfilteredEmptyView;

  /// A long press on a scene selects it, for changing several at once
  /// ([SceneSelectionBar]).
  final bool selectable;

  @override
  ConsumerState<SceneFeedView> createState() => _SceneFeedViewState();
}

class _SceneFeedViewState extends ConsumerState<SceneFeedView> {
  late SceneQuery _query = widget.initialQuery;
  String? _savedFilterId;

  /// The sort as the saved filter set it; while it is unchanged, saving
  /// keeps the filter's own, which the app may not know.
  SceneSort? _savedFilterSort;
  final _selection = SceneSelection();

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final next = await showSceneFilterSheet(context, _query.filter);
    if (next != null && mounted) setState(() => _query = _query.copyWith(filter: next));
  }

  /// Applies a saved filter's criteria, search and sort; tapping the active
  /// one again turns it off.
  void _toggleSavedFilter(SavedFilter saved) {
    Haptics.selection();
    if (_savedFilterId == saved.id) {
      setState(() {
        _savedFilterId = null;
        _query = _query.copyWith(filter: _query.filter.copyWith(clearSavedFilter: true), clearSearch: true);
      });
      return;
    }
    setState(() {
      _savedFilterId = saved.id;
      _query = _query.copyWith(
        sort: SceneSort.fromSavedFilter(saved.sort, saved.direction),
        filter: _query.filter.copyWith(savedFilter: saved.sceneFilter),
        search: saved.search,
        clearSearch: saved.search == null,
      );
      _savedFilterSort = _query.sort;
    });
    if (saved.unsupportedCriteria.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.l10n.savedFilterUnsupported(saved.name, saved.unsupportedCriteria.join(', '))),
      ));
    }
  }

  bool get _canSaveFilter =>
      _query.filter.activeCount > 0 || (_query.search ?? '').isNotEmpty || _savedFilterId != null;

  /// Saves the filter, search and sort as a Stash filter (shown as a chip
  /// here and in the web UI); with a saved filter on, it can replace that.
  /// The list then shows the saved filter alone: its chip is on and the
  /// criteria picked here go, so nothing unsaved applies on top of it.
  Future<void> _saveFilter() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final saved = ref.read(savedSceneFiltersProvider).value ?? const <SavedFilter>[];
    final active = saved.where((f) => f.id == _savedFilterId).firstOrNull;
    final result = await _askFilterName(context, title: l.saveFilter, initialName: active?.name ?? '', replaceName: active?.name);
    if (result == null || !mounted) return;
    try {
      final id = await ref
          .read(stashRepositoryProvider)
          .saveSceneFilter(
            id: result.replace ? active?.id : null,
            name: result.name,
            query: _query,
            base: active,
            keepSort: active != null && _query.sort == _savedFilterSort,
          );
      Haptics.medium();
      final filters = await ref.refresh(savedSceneFiltersProvider.future);
      final savedNow = filters.where((f) => f.id == id).firstOrNull;
      if (mounted && savedNow != null) {
        setState(() {
          _savedFilterId = null;
          _query = _query.copyWith(filter: widget.initialQuery.filter, clearSearch: true);
        });
        _toggleSavedFilter(savedNow);
      }
      messenger.showSnackBar(SnackBar(content: Text(l.filterSaved(result.name))));
    } on SavedFilterConflict catch (e) {
      Haptics.error();
      messenger.showSnackBar(
        SnackBar(content: Text(l.savedFilterConflict(active?.name ?? result.name, e.criteria.join(', ')))),
      );
    } catch (e) {
      Haptics.error();
      messenger.showSnackBar(SnackBar(content: Text(l.saveFailed(errorText(l, e)))));
    }
  }

  /// A saved filter's long press: rename or delete it.
  Future<void> _savedFilterMenu(SavedFilter filter) async {
    Haptics.heavy();
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(stashRepositoryProvider);
    final action = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(filter.name)),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l.renameFilter),
              onTap: () => Navigator.pop(sheetContext, 'rename'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l.deleteFilter),
              onTap: () => Navigator.pop(sheetContext, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    try {
      if (action == 'rename') {
        final result = await _askFilterName(context, title: l.renameFilter, initialName: filter.name);
        if (result == null || !mounted) return;
        await repo.renameSavedFilter(filter, result.name);
      } else {
        final ok = await confirmDelete(context, title: l.deleteFilterTitle, message: l.deleteFilterMessage(filter.name));
        if (ok == null || !mounted) return;
        await repo.deleteSavedFilter(filter.id);
        if (_savedFilterId == filter.id) _toggleSavedFilter(filter);
        messenger.showSnackBar(SnackBar(content: Text(l.deleted(filter.name))));
      }
      Haptics.light();
      ref.invalidate(savedSceneFiltersProvider);
    } catch (e) {
      Haptics.error();
      messenger.showSnackBar(SnackBar(content: Text(l.saveFailed(errorText(l, e)))));
    }
  }

  @override
  void didUpdateWidget(SceneFeedView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.initialQuery;
    if (oldWidget.initialQuery == next) return;
    if (oldWidget.initialQuery.copyWith(search: next.search, clearSearch: next.search == null) == next) {
      // A new search term (the search page) keeps the chosen sort and filters.
      _query = _query.copyWith(search: next.search, clearSearch: next.search == null);
    } else {
      // A changed filter from the parent (e.g. a toggle) keeps the chosen sort.
      _query = next.copyWith(sort: _query.sort);
    }
  }

  bool get hasSortRow => widget.sorts.length > 1 || widget.filterable;

  /// The filter button and the sort chips.
  Widget _sortRow(BuildContext context) => Row(
        children: [
          if (widget.filterable)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: IconButton(
                tooltip: context.l10n.filter,
                onPressed: _openFilters,
                icon: Badge(
                  isLabelVisible: _query.filter.activeCount > 0,
                  label: Text('${_query.filter.activeCount}'),
                  child: const Icon(Icons.tune),
                ),
              ),
            ),
          if (widget.showSavedFilters && _canSaveFilter)
            IconButton(
              tooltip: context.l10n.saveFilter,
              onPressed: _saveFilter,
              icon: const Icon(Icons.bookmark_add_outlined),
            ),
          Expanded(
            child: ChipBar<SceneSort>(
              values: widget.sorts,
              selected: _query.sort,
              labelOf: (s) => s.label(context.l10n),
              onSelected: (s) => setState(() => _query = _query.copyWith(sort: s)),
            ),
          ),
        ],
      );

  bool get _showsSavedFilters =>
      widget.showSavedFilters && (ref.watch(savedSceneFiltersProvider).value ?? const <SavedFilter>[]).isNotEmpty;

  double get _pinnedChipsHeight =>
      (hasSortRow ? ChipBar.height : 0.0) + (_showsSavedFilters ? _SavedFilterChips.height : 0.0);

  /// Where pull-to-refresh's spinner starts: below the pinned chips (and the
  /// space for an overlaid app bar, as on home), so it doesn't show inside
  /// them. With header slivers (a channel's header) the list's top is the
  /// header, and the spinner starts at the top.
  double get _refreshEdgeOffset =>
      widget.pinChips && widget.headerSlivers.isEmpty ? widget.chipsTopSpace + _pinnedChipsHeight : 0;

  /// The chips as a pinned header of a fixed height (a sliver header can't
  /// size itself to its content).
  Widget _pinnedChips(BuildContext context) {
    final saved = _showsSavedFilters;
    final chips = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasSortRow) SizedBox(height: ChipBar.height, child: _sortRow(context)),
        if (saved) _SavedFilterChips(activeId: _savedFilterId, onSelected: _toggleSavedFilter, onLongPress: _savedFilterMenu),
      ],
    );
    final height = _pinnedChipsHeight;
    if (height == 0 && widget.chipsTopSpace == 0) return const SliverToBoxAdapter();
    return TweenAnimationBuilder<double>(
      tween: Tween(end: widget.keepChipsTopSpace ? widget.chipsTopSpace : 0.0),
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      builder: (context, inset, _) => SliverPersistentHeader(
        pinned: true,
        delegate: PinnedBarDelegate(
          topSpace: widget.chipsTopSpace,
          inset: inset.clamp(0.0, widget.chipsTopSpace),
          height: height,
          child: chips,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = sceneListProvider(_query);
    final value = ref.watch(provider);

    // The first fully shown video plays its preview once scrolling stops.
    final list = AutoPreviewScope(
      delay: ref.watch(feedPreviewDelayProvider),
      child: LoadMoreListener(
      onLoadMore: () => ref.read(provider.notifier).loadMore(),
      child: CustomScrollView(
          // Pull-to-refresh must work even when the list is shorter than the screen.
          physics: widget.physics ?? const AlwaysScrollableScrollPhysics(),
          slivers: [
            ...widget.headerSlivers,
            if (widget.pinChips)
              _pinnedChips(context)
            else ...[
              if (hasSortRow) SliverToBoxAdapter(child: _sortRow(context)),
              if (widget.showSavedFilters)
                SliverToBoxAdapter(
                  child: _SavedFilterChips(activeId: _savedFilterId, onSelected: _toggleSavedFilter, onLongPress: _savedFilterMenu),
                ),
            ],
            ...widget.belowChipsSlivers,
            if (widget.showCount && value.current != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    context.l10n.scenesCount(value.current!.totalCount),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              ),
            PagedSliver<Scene>(
              value: value,
              emptyMessage: widget.emptyMessage ?? context.l10n.scenesEmpty,
              emptyIcon: widget.emptyIcon,
              emptyHint: widget.emptyHint,
              emptyView: _query.filter.isEmpty && (_query.search ?? '').isEmpty ? widget.unfilteredEmptyView : null,
              onRetry: () => ref.invalidate(provider),
              onLoadMore: () => ref.read(provider.notifier).loadMore(retry: true),
              onGoToPage: (page) => ref.read(provider.notifier).goToPage(page),
              padding: widget.layout == SceneFeedLayout.grid ? const EdgeInsets.symmetric(horizontal: 12) : EdgeInsets.zero,
              gridDelegate: widget.layout == SceneFeedLayout.grid
                  ? const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 240,
                      childAspectRatio: 0.88,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                    )
                  : null,
              // Cards and rows get columns on tablets and in landscape (13.5).
              columnWidth: widget.layout == SceneFeedLayout.list ? 480 : 420,
              skeletonCount: widget.layout == SceneFeedLayout.grid ? 8 : 4,
              skeletonBuilder: (_) => switch (widget.layout) {
                SceneFeedLayout.cards => const SceneCardSkeleton(),
                SceneFeedLayout.list => const ListTileSkeleton(thumbnailWidth: 168),
                SceneFeedLayout.grid => const GridTileSkeleton(),
              },
              itemBuilder: (_, scene) => switch (widget.layout) {
                SceneFeedLayout.cards => SceneCard(scene: scene),
                SceneFeedLayout.list => SceneListTile(scene: scene),
                SceneFeedLayout.grid => SceneGridTile(scene: scene),
              },
            ),
            // Room for the selection bar, so it doesn't cover the last scenes.
            if (widget.selectable)
              SliverToBoxAdapter(
                child: ListenableBuilder(
                  listenable: _selection,
                  builder: (_, _) => SizedBox(height: _selection.active ? 80 : 0),
                ),
              ),
          ],
        ),
    ),
    );
    final feed = widget.refreshable
        ? RefreshIndicator(
            edgeOffset: _refreshEdgeOffset,
            onRefresh: () {
              widget.onRefresh?.call();
              return refreshFuture(ref, provider.future);
            },
            child: list,
          )
        : list;
    if (!widget.selectable) return feed;
    return SceneSelectionScope(
      selection: _selection,
      child: ListenableBuilder(
        listenable: _selection,
        builder: (context, child) => PopScope(
          // Back ends the selection first.
          canPop: !_selection.active,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _selection.clear();
          },
          child: Stack(
            children: [
              child!,
              if (_selection.active)
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  child: SafeArea(
                    top: false,
                    child: SceneSelectionBar(selection: _selection, loaded: value.current?.items ?? const []),
                  ),
                ),
            ],
          ),
        ),
        child: feed,
      ),
    );
  }
}

/// Saved Stash scene filters (5.5) as a chip row; hidden when there are none.
class _SavedFilterChips extends ConsumerWidget {
  const _SavedFilterChips({required this.activeId, required this.onSelected, required this.onLongPress});

  static const double height = 44;

  final String? activeId;
  final ValueChanged<SavedFilter> onSelected;

  /// Renames or deletes the filter.
  final ValueChanged<SavedFilter> onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(savedSceneFiltersProvider).value ?? const <SavedFilter>[];
    if (filters.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final filter = filters[i];
          final selected = filter.id == activeId;
          final colors = Theme.of(context).colorScheme;
          return Semantics(
            onLongPressHint: context.l10n.savedFilterOptions,
            child: GestureDetector(
              onLongPress: () => onLongPress(filter),
              child: FilterChip(
                avatar: Icon(Icons.bookmark_outline, size: 16, color: selected ? colors.surface : colors.onSurface),
                label: Text(filter.name),
                selected: selected,
                onSelected: (_) => onSelected(filter),
              ),
            ),
          );
        },
      ),
    );
  }
}


/// Asks for a saved filter's name; with [replaceName] it also offers to
/// replace that filter instead of saving a new one.
Future<({String name, bool replace})?> _askFilterName(
  BuildContext context, {
  required String title,
  required String initialName,
  String? replaceName,
}) async {
  final l = context.l10n;
  final result = await showTextInputDialog(
    context,
    title: title,
    label: l.fieldName,
    initialText: initialName,
    actions: [
      if (replaceName != null) (label: l.replaceFilter(replaceName), value: true),
      (label: replaceName == null ? l.save : l.saveAsNew, value: false),
    ],
  );
  return result == null ? null : (name: result.text, replace: result.value);
}
