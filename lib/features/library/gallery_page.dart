import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/haptics.dart';
import '../../data/models/gallery.dart';
import '../../data/repositories/stash_repository.dart';
import '../edit/manage_actions.dart';
import 'image_actions.dart';
import 'image_viewer_page.dart';
import '../../core/utils/format.dart';
import '../../data/models/list_queries.dart';
import '../../data/providers.dart';
import '../../widgets/status_views.dart';
import '../edit/edit_common.dart';
import '../edit/edit_pages.dart';
import '../shell/navigation.dart';
import 'images_tab.dart';
import '../../l10n/l10n.dart';

/// One gallery: header with its details, then all of its images in file
/// order; tapping one opens the fullscreen viewer.
class GalleryPage extends ConsumerWidget {
  const GalleryPage({super.key, required this.galleryId});

  final String galleryId;

  /// The gallery's images in file order, which chapters count in. One
  /// instance per page, so the chapters open the grid's own list.
  ImageQuery get _imagesQuery => ImageQuery(sort: ImageSort.path, galleryId: galleryId);

  Future<void> _resetCover(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(stashRepositoryProvider).resetGalleryCover(galleryId);
      ref
        ..invalidate(galleryProvider(galleryId))
        ..invalidate(galleryListProvider);
      messenger.showSnackBar(SnackBar(content: Text(l.galleryCoverSet)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l.saveFailed(errorText(l, e)))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gallery = ref.watch(galleryProvider(galleryId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(gallery.value?.title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (gallery.value case final value?) ...[
            IconButton(
              tooltip: context.l10n.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => closeIfDeleted(context, openEditor(context, ref, GalleryEditPage(gallery: value))),
            ),
            PopupMenuButton<void>(
              tooltip: context.l10n.moreOptions,
              itemBuilder: (_) => [
                PopupMenuItem(
                  onTap: () => _resetCover(context, ref),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.restart_alt),
                    title: Text(context.l10n.galleryCoverReset),
                  ),
                ),
                PopupMenuItem(
                  onTap: () async {
                    if (await deleteAsked(context, DeletableKind.gallery, id: value.id, name: value.title) &&
                        context.mounted) {
                      Navigator.of(context).maybePop();
                    }
                  },
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.delete_outline),
                    title: Text(context.l10n.deleteGallery),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      body: ImageGridView(
        initialQuery: _imagesQuery,
        sorts: const [ImageSort.path, ImageSort.title, ImageSort.newest, ImageSort.random],
        headerSlivers: [
          SliverToBoxAdapter(
            child: gallery.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(galleryProvider(galleryId))),
              data: (g) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        context.l10n.imagesCount(g.imageCount),
                        if (g.date != null) formatDate(g.date!),
                      ].join(' \u2022 '),
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    if (g.details != null) ...[
                      const SizedBox(height: 4),
                      Text(g.details!, maxLines: 3, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
                    ],
                    _ChapterRow(galleryId: galleryId, query: _imagesQuery),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (g.studio != null)
                            ActionChip(
                              avatar: const Icon(Icons.subscriptions_outlined, size: 16),
                              label: Text(g.studio!.name),
                              onPressed: () => openStudio(ref, g.studio!.id),
                            )
                          else
                            Chip(
                              avatar: const Icon(Icons.subscriptions_outlined, size: 16),
                              label: Text(context.l10n.unknownStudio),
                            ),
                          if (g.performers.isEmpty)
                            Chip(
                              avatar: const Icon(Icons.person_outline, size: 16),
                              label: Text(context.l10n.unknownPerformer),
                            ),
                          for (final p in g.performers)
                            ActionChip(
                              avatar: const Icon(Icons.person_outline, size: 16),
                              label: Text(p.name),
                              onPressed: () => openPerformer(ref, p.id),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The gallery's chapters as chips: a tap opens the viewer at the chapter's
/// first image, a long press renames or deletes it. Hidden without
/// chapters.
class _ChapterRow extends ConsumerWidget {
  const _ChapterRow({required this.galleryId, required this.query});

  final String galleryId;
  final ImageQuery query;

  Future<void> _menu(BuildContext context, WidgetRef ref, GalleryChapter chapter) async {
    Haptics.heavy();
    final l = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(l.galleryChapterAt(chapter.title, chapter.imageIndex))),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l.galleryChapterRename),
              onTap: () {
                Navigator.pop(sheetContext);
                editGalleryChapter(
                  context,
                  galleryId: galleryId,
                  imageIndex: chapter.imageIndex,
                  chapterId: chapter.id,
                  initialTitle: chapter.title,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l.galleryChapterDelete),
              onTap: () async {
                Navigator.pop(sheetContext);
                final messenger = ScaffoldMessenger.of(context);
                try {
                  await ref.read(stashRepositoryProvider).deleteGalleryChapter(chapter.id);
                  ref.invalidate(galleryChaptersProvider(galleryId));
                  messenger.showSnackBar(SnackBar(content: Text(l.galleryChapterDeleted)));
                } catch (e) {
                  messenger.showSnackBar(SnackBar(content: Text(l.deleteFailed(errorText(l, e)))));
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chapters = ref.watch(galleryChaptersProvider(galleryId)).value ?? const <GalleryChapter>[];
    if (chapters.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.galleryChapters, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final chapter in chapters)
                Semantics(
                  onLongPressHint: l.galleryChapterRename,
                  child: GestureDetector(
                    onLongPress: () => _menu(context, ref, chapter),
                    child: ActionChip(
                      avatar: const Icon(Icons.bookmark_outline, size: 16),
                      label: Text('${chapter.title} \u00B7 ${chapter.imageIndex}'),
                      onPressed: () => openImageViewerAt(context, ref, query, chapter.imageIndex - 1),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
