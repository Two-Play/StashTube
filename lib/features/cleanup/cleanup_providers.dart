import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/server_config.dart';
import '../../data/models/list_queries.dart';
import '../../data/models/scene.dart';
import '../../data/providers.dart';
import '../../data/repositories/stash_repository.dart';

/// Scenes marked for deletion in the clean-up stack. Nothing happens to them
/// until the user confirms the list; the marks last while the app runs.
class CleanupMarksNotifier extends Notifier<List<Scene>> {
  @override
  List<Scene> build() {
    ref.watch(activeServerIdProvider); // ids are per server
    ref.listen(deletedItemsProvider.select((d) => d.scenes), (_, ids) {
      if (state.any((s) => ids.contains(s.id))) {
        state = [for (final s in state) if (!ids.contains(s.id)) s];
      }
    });
    return const [];
  }

  bool contains(String id) => state.any((s) => s.id == id);

  void mark(Scene scene) {
    if (!contains(scene.id)) state = [...state, scene];
  }

  void unmark(String id) => state = [for (final s in state) if (s.id != id) s];

  /// Takes over a marked scene's new metadata.
  void replace(Scene scene) => state = [for (final s in state) s.id == scene.id ? scene : s];
}

final cleanupMarksProvider = NotifierProvider<CleanupMarksNotifier, List<Scene>>(CleanupMarksNotifier.new);

/// The cards of the clean-up stack.
@immutable
class CleanupState {
  const CleanupState({
    this.scenes = const [],
    this.organized = const {},
    this.total = 0,
    this.loading = false,
    this.atEnd = false,
    this.error,
  });

  /// Every scene loaded so far, in the order shown. Handled ones stay, so
  /// cards don't move under the user's finger.
  final List<Scene> scenes;

  /// Ids marked organized here.
  final Set<String> organized;

  /// How many scenes weren't organized when the stack opened.
  final int total;
  final bool loading;

  /// The server has no more.
  final bool atEnd;
  final Object? error;

  CleanupState copyWith({
    List<Scene>? scenes,
    Set<String>? organized,
    int? total,
    bool? loading,
    bool? atEnd,
    Object? error,
    bool clearError = false,
  }) => CleanupState(
    scenes: scenes ?? this.scenes,
    organized: organized ?? this.organized,
    total: total ?? this.total,
    loading: loading ?? this.loading,
    atEnd: atEnd ?? this.atEnd,
    error: clearError ? null : (error ?? this.error),
  );
}

/// Loads the scenes not marked organized, newest first, a page at a time.
/// Not a [PagedNotifier]: marking scenes organized shrinks the server's
/// result, so the next page isn't "the one after the last".
class CleanupStackNotifier extends Notifier<CleanupState> {
  static const perPage = 24;

  @override
  CleanupState build() {
    ref.watch(stashRepositoryProvider);
    ref.listen(deletedItemsProvider.select((d) => d.scenes), (_, ids) {
      if (state.scenes.any((s) => ids.contains(s.id))) {
        state = state.copyWith(scenes: [for (final s in state.scenes) if (!ids.contains(s.id)) s]);
        // With the cards gone, no swipe may be left to load the next page.
        Future.microtask(loadMore);
      }
    });
    Future.microtask(loadMore);
    return const CleanupState(loading: true);
  }

  bool _fetching = false;

  Future<void> loadMore() async {
    if (!ref.mounted || _fetching || state.atEnd) return;
    _fetching = true;
    state = state.copyWith(loading: true, clearError: true);
    final repository = ref.read(stashRepositoryProvider);
    final query = SceneQuery(unorganizedOnly: true);
    try {
      // The server still lists what was loaded and not organized, ahead of
      // everything unseen. Start one page early, in case scenes were
      // organized elsewhere in the meantime.
      final stillListed = state.scenes.where((s) => !state.organized.contains(s.id)).length;
      var page = stillListed ~/ perPage;
      if (page < 1) page = 1;
      while (true) {
        final result = await repository.findScenes(query, page: page, perPage: perPage);
        if (!ref.mounted) return;
        final seen = {for (final s in state.scenes) s.id};
        final fresh = [for (final s in result.items) if (!seen.contains(s.id)) s];
        final atEnd = result.items.isEmpty || page * perPage >= result.totalCount;
        if (fresh.isNotEmpty || atEnd) {
          state = state.copyWith(
            scenes: [...state.scenes, ...fresh],
            total: state.scenes.isEmpty ? result.totalCount : state.total,
            loading: false,
            atEnd: atEnd,
          );
          return;
        }
        page++;
      }
    } catch (e) {
      if (ref.mounted) state = state.copyWith(loading: false, error: e);
    } finally {
      _fetching = false;
    }
  }

  /// Takes over a scene's new metadata.
  void replace(Scene scene) => state = state.copyWith(
    scenes: [for (final s in state.scenes) s.id == scene.id ? scene : s],
    organized: scene.organized ? {...state.organized, scene.id} : ({...state.organized}..remove(scene.id)),
  );
}

final cleanupStackProvider = NotifierProvider.autoDispose<CleanupStackNotifier, CleanupState>(CleanupStackNotifier.new);
