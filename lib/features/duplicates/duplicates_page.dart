import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/haptics.dart';
import '../../core/config/theme.dart';
import '../../core/utils/format.dart';
import '../../data/models/duplicates.dart';
import '../../data/models/scene.dart';
import '../../data/repositories/stash_repository.dart';
import '../../l10n/l10n.dart';
import '../../widgets/stash_image.dart';
import '../../widgets/status_views.dart';
import '../edit/bulk_edit.dart' show pickSceneToKeep;
import '../edit/manage_actions.dart';
import '../player/file_info.dart' show fileSummary;
import '../player/player_providers.dart';
import '../server_tasks/server_tasks_page.dart';
import '../settings/settings_button.dart';

/// What the duplicate search looks for: how alike, and whether the lengths
/// must match.
typedef DuplicateSearch = ({DuplicateAccuracy accuracy, bool sameLength});

/// Groups of look-alike scenes (Stash's perceptual hashes).
final duplicateScenesProvider = FutureProvider.autoDispose.family<List<List<DuplicateScene>>, DuplicateSearch>(
  (ref, search) => ref
      .watch(stashRepositoryProvider)
      .findDuplicateScenes(distance: search.accuracy.distance, durationDiff: search.sameLength ? 1 : null),
);

/// Scenes whose videos look alike, in groups: compare their files, play
/// them, keep one by merging the others into it, or delete copies. Like
/// the web UI's "Duplicate checker".
class DuplicatesPage extends ConsumerStatefulWidget {
  const DuplicatesPage({super.key});

  @override
  ConsumerState<DuplicatesPage> createState() => _DuplicatesPageState();
}

class _DuplicatesPageState extends ConsumerState<DuplicatesPage> {
  /// How long the chips wait for further taps before searching.
  static const searchDelay = Duration(milliseconds: 350);

  DuplicateAccuracy _accuracy = DuplicateAccuracy.exact;
  bool _sameLength = true;

  /// The search shown; follows the chips [searchDelay] after their last
  /// change, so tapping through them doesn't start a search per tap.
  late DuplicateSearch _search = _chosen;
  Timer? _searchTimer;

  DuplicateSearch get _chosen => (accuracy: _accuracy, sameLength: _sameLength);

  void _choose(VoidCallback change) {
    setState(change);
    _searchTimer?.cancel();
    _searchTimer = Timer(searchDelay, () {
      if (mounted) setState(() => _search = _chosen);
    });
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final provider = duplicateScenesProvider(_search);
    final groups = ref.watch(provider);
    return Scaffold(
      appBar: AppBar(title: Text(l.duplicatesTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(provider.future),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.l, AppSpacing.s, AppSpacing.l, 0),
                child: Wrap(
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: [
                    for (final accuracy in DuplicateAccuracy.values)
                      ChoiceChip(
                        label: Text(_accuracyLabel(l, accuracy)),
                        selected: accuracy == _accuracy,
                        onSelected: withHaptic((_) => _choose(() => _accuracy = accuracy)),
                      ),
                    FilterChip(
                      label: Text(l.duplicatesSameLength),
                      selected: _sameLength,
                      onSelected: withHaptic((v) => _choose(() => _sameLength = v)),
                    ),
                  ],
                ),
              ),
            ),
            switch (groups) {
              // The chips changed; the search waits for further taps.
              _ when _chosen != _search => const SliverFillRemaining(hasScrollBody: false, child: LoadingView()),
              AsyncValue(:final value?) when value.isEmpty => SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyView(
                  icon: Icons.content_copy_outlined,
                  message: l.duplicatesNone,
                  hint: l.duplicatesNoneHint,
                  actionIcon: Icons.task_alt,
                  actionLabel: l.serverTasks,
                  onAction: () => openSettings(context, ref, initialPage: const ServerTasksPage()),
                ),
              ),
              AsyncValue(:final value?) => SliverList.list(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.l, AppSpacing.m, AppSpacing.l, AppSpacing.xs),
                    child: Text(
                      l.duplicateGroupsCount(value.length),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  for (final group in value)
                    _GroupCard(group: group, onChanged: () => ref.invalidate(provider)),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
              AsyncValue(:final error?) => SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorView(error: error, onRetry: () => ref.invalidate(provider)),
              ),
              _ => const SliverFillRemaining(hasScrollBody: false, child: LoadingView()),
            },
          ],
        ),
      ),
    );
  }
}

String _accuracyLabel(AppLocalizations l, DuplicateAccuracy a) => switch (a) {
  DuplicateAccuracy.exact => l.duplicatesExact,
  DuplicateAccuracy.high => l.duplicatesHigh,
  DuplicateAccuracy.medium => l.duplicatesMedium,
  DuplicateAccuracy.low => l.duplicatesLow,
};

/// The copy that is likely best: the most pixels, then the highest bit rate,
/// then the largest file.
DuplicateScene bestOf(List<DuplicateScene> group) {
  int score(DuplicateScene d, num? Function(DuplicateScene) by) => (by(d) ?? 0).round();
  return group.reduce((a, b) {
    for (final by in <num? Function(DuplicateScene)>[
      (d) => (d.file?.width ?? 0) * (d.file?.height ?? 0),
      (d) => d.file?.bitRate,
      (d) => d.file?.size,
    ]) {
      final c = score(a, by).compareTo(score(b, by));
      if (c != 0) return c > 0 ? a : b;
    }
    return a;
  });
}

class _GroupCard extends ConsumerWidget {
  const _GroupCard({required this.group, required this.onChanged});

  final List<DuplicateScene> group;
  final VoidCallback onChanged;

  Future<void> _merge(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final keep = await pickSceneToKeep(context, [for (final d in group) d.scene]);
    if (keep == null) return;
    final sources = [
      for (final d in group)
        if (d.scene.id != keep.id) d.scene.id,
    ];
    try {
      // The page may be closed by now or while it runs (merging takes a
      // while): no `ref` here.
      await container.read(stashRepositoryProvider).mergeScenes(sources, keep.id);
      Haptics.medium();
      await scenesGone(container, sources);
      if (context.mounted) onChanged();
      messenger.showSnackBar(SnackBar(content: Text(l.merged(sources.length, keep.title))));
    } catch (e) {
      Haptics.error();
      messenger.showSnackBar(SnackBar(content: Text(l.mergeFailed(errorText(l, e)))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final best = bestOf(group);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.m, vertical: AppSpacing.xs),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final d in group)
              _DuplicateTile(
                duplicate: d,
                best: identical(d, best),
                onDelete: () async {
                  if (await deleteScenesAsked(context, [d.scene]) && context.mounted) onChanged();
                },
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.m, 0, AppSpacing.m, AppSpacing.xs),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  icon: const Icon(Icons.merge),
                  label: Text(l.mergeScenes),
                  onPressed: () => _merge(context, ref),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DuplicateTile extends ConsumerWidget {
  const _DuplicateTile({required this.duplicate, required this.best, required this.onDelete});

  final DuplicateScene duplicate;
  final bool best;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final Scene scene = duplicate.scene;
    final file = duplicate.file;
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return InkWell(
      onTap: () => ref.read(nowPlayingProvider.notifier).play(scene),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.s, 0, AppSpacing.s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: AppRadius.thumbnailBorder,
                  child: StashImage(scene.screenshotUrl, fallbackIcon: Icons.movie_outlined),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(scene.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
                  if (file != null) Text(fileSummary(l, file), maxLines: 2, style: muted),
                  Text(
                    [
                      if (scene.duration > 0) formatDuration(scene.duration),
                      l.playsCount(scene.playCount),
                      if (duplicate.files.length > 1) l.filesCount(duplicate.files.length),
                    ].join(' \u00B7 '),
                    style: muted,
                  ),
                  if (best)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text(
                        l.duplicatesBest,
                        style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary),
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: l.deleteScene,
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
