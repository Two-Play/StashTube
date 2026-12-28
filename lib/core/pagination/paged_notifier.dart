import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/page_result.dart';
import '../../data/repositories/stash_repository.dart';
import '../config/server_config.dart';
import 'paging_mode.dart';

class PagedState<T> {
  const PagedState({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.perPage,
    this.removed = 0,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.refreshError,
    this.origin,
  });

  final List<T> items;
  final int totalCount;

  /// Last page that was loaded (1-based).
  final int page;
  final int perPage;

  /// Loaded items that were deleted since the last page was loaded: the
  /// server's list is that much shorter before the next one.
  final int removed;
  final bool isLoadingMore;
  final Object? loadMoreError;

  /// Reloading the list failed because the server couldn't be reached, so
  /// it still shows the items loaded before (STATE-1); the connection banner
  /// tells why, and the list reloads once the server answers again.
  final Object? refreshError;

  /// What the items were loaded for (server and paging mode), so a reload
  /// keeps them on a network error only when they still belong there.
  final Object? origin;

  // Based on pages, not items.length, because repositories may drop items
  // client-side (e.g. the currently playing scene).
  bool get hasMore => _loaded < totalCount;

  /// How far into the server's list the loaded pages reach.
  int get _loaded => page * perPage - removed;

  /// The page with the first item that isn't loaded yet; after a removal it
  /// may start with loaded ones.
  int get nextPage => _loaded ~/ perPage + 1;

  int get pageCount => totalCount <= 0 ? 1 : (totalCount + perPage - 1) ~/ perPage;

  PagedState<T> copyWith({
    List<T>? items,
    int? totalCount,
    int? page,
    int? removed,
    bool? isLoadingMore,
    Object? loadMoreError,
  }) =>
      PagedState(
        items: items ?? this.items,
        totalCount: totalCount ?? this.totalCount,
        page: page ?? this.page,
        perPage: perPage,
        removed: removed ?? this.removed,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreError: loadMoreError,
        origin: origin,
      );
}

extension PagedValue<T> on AsyncValue<PagedState<T>> {
  /// The list to show, or null to show loading/error instead.
  ///
  /// Unlike [AsyncValue.value] this drops the previous list when the
  /// provider rebuilds because a dependency changed ([isReloading]) – for
  /// paged lists that is a server switch, whose old items must not stay on
  /// screen – and when loading failed. A pull-to-refresh ([isRefreshing])
  /// keeps showing the list while it reloads, and if that fails because the
  /// server can't be reached, [PagedNotifier] keeps the list as data with a
  /// [PagedState.refreshError] instead of failing.
  PagedState<T>? get current => isReloading || hasError ? null : value;
}

/// Base for paged lists: loads page 1 in [build], then either appends
/// further pages via [loadMore] (infinite scrolling) or shows one page at a
/// time via [goToPage] ([PagingMode.pages]).
///
/// Used with `AsyncNotifierProvider.autoDispose.family`; the family argument
/// arrives through the constructor (Riverpod 3).
abstract class PagedNotifier<T, A> extends AsyncNotifier<PagedState<T>> {
  PagedNotifier(this._arg);

  final A _arg;

  static const pageSize = 24;

  /// The page being loaded, if any; a reload of the list drops it.
  Object? _loading;

  /// Counts the removals, to notice one while a page loads.
  int _removals = 0;

  Future<PageResult<T>> fetchPage(A arg, int page, int perPage);

  /// The item's id, unique in the list.
  String idOf(T item);

  @override
  Future<PagedState<T>> build() async {
    _loading = null;
    // Subclasses read the repository in fetchPage (also used by loadMore,
    // outside build), so watch the server here: switching servers reloads
    // every list, even ones the UI keeps subscribed during the switch.
    final server = ref.watch(serverConfigProvider);
    // Switching the paging mode starts the list over on page 1.
    final mode = ref.watch(pagingModeProvider);
    final origin = (server, mode);
    final previous = state.value;
    try {
      final result = await fetchPage(_arg, 1, pageSize);
      return PagedState(items: result.items, totalCount: result.totalCount, page: 1, perPage: pageSize, origin: origin);
    } on StashApiException catch (e) {
      // A reload of the same list (pull-to-refresh, the connection banner)
      // keeps what it showed when the server is out of reach. After a server
      // switch the old items belong to the other server: fail instead.
      if (!e.isNetworkError || previous == null || previous.items.isEmpty || previous.origin != origin) rethrow;
      return PagedState(
        items: previous.items,
        totalCount: previous.totalCount,
        page: previous.page,
        perPage: previous.perPage,
        removed: previous.removed,
        refreshError: e,
        origin: origin,
      );
    }
  }

  /// Loads the next page. After a failed page only with [retry] (the "try
  /// again" button), so scrolling doesn't fire a request per scroll event.
  Future<void> loadMore({bool retry = false}) async {
    if (ref.read(pagingModeProvider) == PagingMode.pages) return;
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore || state.isLoading) return;
    if (current.loadMoreError != null && !retry) return;
    await _load((s) => s.nextPage, (s, result, page) {
      final loaded = {for (final item in s.items) idOf(item)};
      return [
        ...s.items,
        for (final item in result.items)
          if (loaded.add(idOf(item))) item,
      ];
    });
  }

  /// Fetches [pageOf] the current state and puts [merge]'s items into it.
  ///
  /// The list may change meanwhile ([updateItems], [removeWhere]): the page is
  /// merged into it as it is then. After a removal the fetched page may start
  /// in the wrong place, so it is fetched again.
  Future<void> _load(
    int Function(PagedState<T> state) pageOf,
    List<T> Function(PagedState<T> state, PageResult<T> result, int page) merge,
  ) async {
    final load = _loading = Object();
    // Disposed, or refreshed meanwhile so this page belongs to the old list.
    bool gone() => !ref.mounted || !identical(_loading, load) || state.value == null;

    state = AsyncData(state.requireValue.copyWith(isLoadingMore: true));
    try {
      while (true) {
        final removals = _removals;
        final before = state.requireValue;
        final page = pageOf(before);
        final result = await fetchPage(_arg, page, pageSize);
        if (gone()) return;
        if (removals != _removals) continue;
        final now = state.requireValue;
        final next = now.copyWith(
          items: merge(now, result, page),
          totalCount: result.totalCount,
          page: page,
          removed: 0,
          isLoadingMore: false,
        );
        // Only items already there (the list moved on the server): go on,
        // or scrolling would seem to end here.
        if (page > before.page && next.items.length == now.items.length && next.hasMore && result.items.isNotEmpty) {
          state = AsyncData(next.copyWith(isLoadingMore: true));
          continue;
        }
        _loading = null;
        state = AsyncData(next);
        return;
      }
    } catch (e) {
      if (gone()) return;
      _loading = null;
      state = AsyncData(state.requireValue.copyWith(isLoadingMore: false, loadMoreError: e));
    }
  }

  /// Changes loaded items in place (e.g. a new rating), without reloading.
  void updateItems(T Function(T item) update) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(
      items: [for (final item in current.items) update(item)],
      loadMoreError: current.loadMoreError,
    ));
  }

  /// Drops loaded items that were deleted, without reloading (a reload would
  /// start over on page 1, e.g. under the image viewer).
  void removeWhere(bool Function(T item) test) {
    final current = state.value;
    if (current == null) return;
    final items = [
      for (final item in current.items)
        if (!test(item)) item,
    ];
    final removed = current.items.length - items.length;
    if (removed == 0) return;
    _removals++;
    final paged = ref.read(pagingModeProvider) == PagingMode.pages;
    final left = current.copyWith(
      items: items,
      totalCount: current.totalCount - removed,
      // The pages after the loaded ones moved up on the server.
      removed: paged ? 0 : current.removed + removed,
      loadMoreError: current.loadMoreError,
    );
    state = AsyncData(left);
    // The last page is empty now: show the one that is last.
    if (paged && items.isEmpty && left.page > left.pageCount) goToPage(left.pageCount);
  }

  /// Replaces the shown page with [page] ([PagingMode.pages]).
  Future<void> goToPage(int page) async {
    final current = state.value;
    if (current == null || current.isLoadingMore || state.isLoading) return;
    if (page < 1 || page > current.pageCount || page == current.page) return;
    await _load((s) => page.clamp(1, s.pageCount), (_, result, _) => result.items);
  }
}
