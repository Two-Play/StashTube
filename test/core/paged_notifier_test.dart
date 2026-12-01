import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/core/pagination/paging_mode.dart';
import 'package:stash_app_mobile/data/models/list_queries.dart';
import 'package:stash_app_mobile/data/models/page_result.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/providers.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';

import '../helpers.dart';

class FakeRepository implements StashRepository {
  FakeRepository(this.total);

  final int total;
  final requestedPages = <int>[];
  bool failNext = false;

  /// Fails every request as if the server were out of reach.
  bool offline = false;

  @override
  Future<PageResult<Scene>> findScenes(SceneQuery query, {int page = 1, int perPage = 24}) async {
    requestedPages.add(page);
    if (offline) throw const StashApiException('unreachable', isNetworkError: true);
    if (failNext) {
      failNext = false;
      throw const StashApiException('boom');
    }
    final start = (page - 1) * perPage;
    final end = (start + perPage).clamp(0, total);
    return PageResult(
      items: [for (var i = start; i < end; i++) Scene(id: '$i', title: 'Scene $i')],
      totalCount: total,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeRepository repo;
  late ProviderContainer container;
  final query = SceneQuery();

  setUp(() {
    repo = FakeRepository(50);
    container = ProviderContainer(overrides: [stashRepositoryProvider.overrideWithValue(repo), ...testServer]);
    // Keep the auto-dispose provider alive for the test.
    container.listen(sceneListProvider(query), (_, _) {});
  });

  tearDown(() => container.dispose());

  test('loads pages until totalCount is reached', () async {
    final notifier = container.read(sceneListProvider(query).notifier);
    var state = await container.read(sceneListProvider(query).future);
    expect(state.items, hasLength(24));
    expect(state.hasMore, isTrue);

    await notifier.loadMore();
    await notifier.loadMore();
    state = container.read(sceneListProvider(query)).requireValue;
    expect(state.items, hasLength(50));
    expect(state.hasMore, isFalse);

    await notifier.loadMore();
    expect(repo.requestedPages, [1, 2, 3], reason: 'no request past the last page');
  });

  test('changes and drops loaded items in place, without reloading', () async {
    final notifier = container.read(sceneListProvider(query).notifier);
    await container.read(sceneListProvider(query).future);
    notifier.updateItems((s) => s.id == '1' ? Scene(id: '1', title: 'Renamed') : s);
    notifier.removeWhere((s) => s.id == '0');
    final state = container.read(sceneListProvider(query)).requireValue;
    expect(state.items.take(2).map((s) => s.title), ['Renamed', 'Scene 2']);
    expect(state.items, hasLength(23));
    expect(state.totalCount, 49);
    expect(repo.requestedPages, [1]);
  });

  test('deleted scenes leave every loaded list at once, without reloading', () async {
    final other = SceneQuery(sort: SceneSort.title);
    container.listen(sceneListProvider(other), (_, _) {});
    await container.read(sceneListProvider(query).future);
    await container.read(sceneListProvider(other).future);
    repo.requestedPages.clear();

    container.read(deletedItemsProvider.notifier).scenes(['0', '3']);
    for (final q in [query, other]) {
      final state = container.read(sceneListProvider(q)).requireValue;
      expect(state.items.map((s) => s.id), isNot(anyOf(contains('0'), contains('3'))));
      expect(state.totalCount, 48);
    }
    expect(repo.requestedPages, isEmpty);
  });

  test('keeps loaded items and exposes the error when loading more fails', () async {
    final notifier = container.read(sceneListProvider(query).notifier);
    await container.read(sceneListProvider(query).future);

    repo.failNext = true;
    await notifier.loadMore();
    var state = container.read(sceneListProvider(query)).requireValue;
    expect(state.items, hasLength(24));
    expect(state.loadMoreError, isA<StashApiException>());

    // Scrolling on doesn't retry by itself; the "try again" button does.
    await notifier.loadMore();
    expect(repo.requestedPages, [1, 2], reason: 'no automatic retry after a failed page');

    await notifier.loadMore(retry: true);
    state = container.read(sceneListProvider(query)).requireValue;
    expect(state.items, hasLength(48));
    expect(state.loadMoreError, isNull);
  });

  group('reload failures (STATE-1)', () {
    late ProviderContainer noRetry;

    setUp(() {
      noRetry = ProviderContainer(
        retry: (_, _) => null,
        overrides: [stashRepositoryProvider.overrideWithValue(repo), ...testServer],
      );
      noRetry.listen(sceneListProvider(query), (_, _) {});
    });

    tearDown(() => noRetry.dispose());

    test('a reload that can\'t reach the server keeps the loaded items', () async {
      final notifier = noRetry.read(sceneListProvider(query).notifier);
      await noRetry.read(sceneListProvider(query).future);
      await notifier.loadMore();

      repo.offline = true;
      final state = await noRetry.refresh(sceneListProvider(query).future);
      expect(state.items, hasLength(48), reason: 'both pages stay');
      expect(state.refreshError, isA<StashApiException>());
      final value = noRetry.read(sceneListProvider(query));
      expect(value.hasError, isFalse);
      expect(value.current?.items, hasLength(48));

      // Once the server answers again, the next reload replaces them.
      repo.offline = false;
      final reloaded = await noRetry.refresh(sceneListProvider(query).future);
      expect(reloaded.items, hasLength(24));
      expect(reloaded.refreshError, isNull);
    });

    test('a reload the server rejects still shows the error', () async {
      await noRetry.read(sceneListProvider(query).future);
      repo.failNext = true;
      await expectLater(noRetry.refresh(sceneListProvider(query).future), throwsA(isA<StashApiException>()));
      final value = noRetry.read(sceneListProvider(query));
      expect(value.hasError, isTrue);
      expect(value.current, isNull);
    });

    test('a first load that can\'t reach the server fails', () async {
      repo.offline = true;
      await expectLater(noRetry.read(sceneListProvider(SceneQuery(search: 'x')).future), throwsA(isA<StashApiException>()));
    });
  });

  group('pages mode', () {
    late ProviderContainer pages;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'paging_mode': 'pages'});
      final prefs = await SharedPreferences.getInstance();
      repo.requestedPages.clear(); // the outer container loaded page 1 too
      pages = ProviderContainer(overrides: [
        stashRepositoryProvider.overrideWithValue(repo),
        sharedPreferencesProvider.overrideWithValue(prefs),
        ...testServer,
      ]);
      pages.listen(sceneListProvider(query), (_, _) {});
    });

    tearDown(() => pages.dispose());

    test('shows one page at a time and ignores scrolling to the end', () async {
      expect(pages.read(pagingModeProvider), PagingMode.pages);
      final notifier = pages.read(sceneListProvider(query).notifier);
      var state = await pages.read(sceneListProvider(query).future);
      expect(state.pageCount, 3);

      await notifier.loadMore();
      expect(pages.read(sceneListProvider(query)).requireValue.items, hasLength(24));

      await notifier.goToPage(3);
      state = pages.read(sceneListProvider(query)).requireValue;
      expect(state.page, 3);
      expect(state.items.map((s) => s.id), ['48', '49']);

      await notifier.goToPage(4); // past the end
      expect(pages.read(sceneListProvider(query)).requireValue.page, 3);
      expect(repo.requestedPages, [1, 3]);
    });

    test('switching back to infinite scrolling starts over on page 1', () async {
      final notifier = pages.read(sceneListProvider(query).notifier);
      await pages.read(sceneListProvider(query).future);
      await notifier.goToPage(2);

      await pages.read(pagingModeProvider.notifier).set(PagingMode.infinite);
      final state = await pages.read(sceneListProvider(query).future);
      expect(state.page, 1);
      expect(state.items.first.id, '0');
    });
  });
}
