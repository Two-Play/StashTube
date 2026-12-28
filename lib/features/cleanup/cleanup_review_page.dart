import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/theme.dart';
import '../../l10n/l10n.dart';
import '../../widgets/stash_image.dart';
import '../../widgets/status_views.dart';
import '../edit/manage_actions.dart';
import 'cleanup_providers.dart';

/// The scenes marked for deletion, to look through before anything goes:
/// take marks back, or delete them all after the usual confirmation.
class CleanupReviewPage extends ConsumerWidget {
  const CleanupReviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final marks = ref.watch(cleanupMarksProvider);
    final error = Theme.of(context).colorScheme.error;
    return Scaffold(
      appBar: AppBar(title: Text(l.cleanupReviewTitle, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: marks.isEmpty
          ? Center(child: EmptyView(message: l.cleanupNothingMarked, icon: Icons.delete_outline))
          : ListView.builder(
              itemCount: marks.length,
              itemBuilder: (_, i) {
                final scene = marks[i];
                return ListTile(
                  leading: SizedBox(
                    width: 72,
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: ClipRRect(
                        borderRadius: AppRadius.thumbnailBorder,
                        child: StashImage(scene.screenshotUrl, fallbackIcon: Icons.movie_outlined),
                      ),
                    ),
                  ),
                  title: Text(scene.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    tooltip: l.cleanupKeep,
                    icon: const Icon(Icons.restore_from_trash_outlined),
                    onPressed: () => ref.read(cleanupMarksProvider.notifier).unmark(scene.id),
                  ),
                );
              },
            ),
      bottomNavigationBar: marks.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l.deleteScenesAction(marks.length)),
                  // Deleted scenes leave the marks by themselves.
                  onPressed: () => deleteScenesAsked(context, marks),
                ),
              ),
            ),
    );
  }
}
