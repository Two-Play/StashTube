import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/haptics.dart';
import '../../core/config/server_config.dart';
import '../../core/config/theme.dart';
import '../../core/pagination/paged_notifier.dart';
import '../../core/pagination/paging_mode.dart';
import '../../data/models/image_item.dart';
import '../../data/models/list_queries.dart';
import '../../data/providers.dart';
import '../../data/repositories/stash_repository.dart';
import '../../l10n/l10n.dart';
import '../channel/channel_rating.dart' show starsOf;
import '../edit/edit_common.dart';
import '../edit/edit_pages.dart';
import '../edit/manage_actions.dart';
import '../../widgets/text_input_dialog.dart';
import '../player/scene_actions.dart' show showStarsSheet;

/// Stars and O-counts given to images in this session, by image id; they
/// take precedence over the loaded values, so the viewer shows them at once.
class ImageEditsNotifier extends Notifier<Map<String, ({int? stars, int? oCounter})>> {
  @override
  Map<String, ({int? stars, int? oCounter})> build() {
    ref.watch(activeServerIdProvider); // ids are per server
    return const {};
  }

  void _set(String id, {int? stars, int? oCounter}) {
    final old = state[id];
    state = {...state, id: (stars: stars ?? old?.stars, oCounter: oCounter ?? old?.oCounter)};
  }

  /// Shows [stars] (0 removes the rating) right away and saves them;
  /// reverts and rethrows when the server rejects it.
  Future<void> rate(String id, int stars, {required int current}) async {
    final previous = state[id]?.stars ?? current;
    _set(id, stars: stars);
    try {
      await ref.read(stashRepositoryProvider).updateImage(id, {'rating100': stars == 0 ? null : stars * 20});
    } catch (_) {
      if (ref.mounted) _set(id, stars: previous);
      rethrow;
    }
    if (ref.mounted) ref.invalidate(imageDetailsProvider(id));
  }

  Future<void> changeO(String id, {required bool add}) async {
    final repo = ref.read(stashRepositoryProvider);
    final count = add ? await repo.addImageO(id) : await repo.removeImageO(id);
    if (ref.mounted) _set(id, oCounter: count);
  }
}

final imageEditsProvider =
    NotifierProvider<ImageEditsNotifier, Map<String, ({int? stars, int? oCounter})>>(ImageEditsNotifier.new);

/// The image's stars with this session's changes.
int effectiveImageStars(WidgetRef ref, ImageItem image) =>
    ref.watch(imageEditsProvider.select((m) => m[image.id]?.stars)) ?? starsOf(image.rating100);

/// The viewer's "⋮" for [image] (at [index] in [query]'s list): rate, O-counter,
/// edit, in a gallery set the cover or add a chapter, and delete.
/// [onDeleted] runs once the image is gone.
Future<void> showImageMenu(
  BuildContext context,
  WidgetRef viewerRef, {
  required ImageItem image,
  required ImageQuery query,
  required int index,
  required VoidCallback onDeleted,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  showDragHandle: true,
  builder: (sheetContext) => Consumer(
    builder: (sheetContext, ref, _) {
      final l = sheetContext.l10n;
      final error = Theme.of(sheetContext).colorScheme.error;
      final stars = effectiveImageStars(ref, image);
      final galleryId = query.galleryId;
      // With numbered pages the list holds only the shown one.
      final page = ref.read(pagingModeProvider) == PagingMode.pages ? ref.read(imageListProvider(query)).value?.page : null;
      final listIndex = index + ((page ?? 1) - 1) * PagedNotifier.pageSize;
      void go(Future<void> Function() action) {
        Navigator.pop(sheetContext);
        action();
      }

      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(stars > 0 ? Icons.star_rounded : Icons.star_outline_rounded),
                title: Text(stars > 0 ? l.ratingValue(stars) : l.rateThisImage),
                onTap: () => go(() => _rate(context, image, query)),
              ),
              ListTile(
                leading: const Icon(Icons.water_drop_outlined),
                title: Text(l.oCounterTitle),
                onTap: () => go(() => showImageOCounterSheet(context, image.id)),
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(l.editImage),
                onTap: () => go(() => _edit(context, viewerRef, image, query, onDeleted)),
              ),
              if (galleryId != null) ...[
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: Text(l.setGalleryCover),
                  onTap: () => go(() => _setGalleryCover(context, galleryId, image.id)),
                ),
                // Chapters count all of the gallery's images in file order:
                // a searched or filtered list has other positions.
                if (query == ImageQuery(sort: ImageSort.path, galleryId: galleryId))
                  ListTile(
                    leading: const Icon(Icons.bookmark_add_outlined),
                    title: Text(l.galleryChapterAddHere),
                    onTap: () => go(() => editGalleryChapter(context, galleryId: galleryId, imageIndex: listIndex + 1)),
                  ),
              ],
              ListTile(
                leading: Icon(Icons.delete_outline, color: error),
                title: Text(l.deleteImage, style: TextStyle(color: error)),
                onTap: () => go(() async {
                  if (await deleteImageAsked(context, image, query)) onDeleted();
                }),
              ),
            ],
          ),
        ),
      );
    },
  ),
);

Future<void> _rate(BuildContext context, ImageItem image, ImageQuery query) => showStarsSheet(
  context,
  title: context.l10n.rateThisImage,
  stars: (ref) => effectiveImageStars(ref, image),
  onRate: (ref, stars) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final l = context.l10n;
    // The sheet closes on the tap: not its ref once the server answered.
    final container = ProviderScope.containerOf(context, listen: false);
    container
        .read(imageEditsProvider.notifier)
        .rate(image.id, stars, current: starsOf(image.rating100))
        .then((_) {
          container.read(imageListProvider(query).notifier).updateItems(
            (i) => i.id == image.id ? i.copyWith(rating100: stars * 20, clearRating: stars == 0) : i,
          );
        })
        .catchError((Object e) {
          messenger?.showSnackBar(SnackBar(content: Text(l.saveFailed(errorText(l, e)))));
        });
  },
);

/// The image's O-counter: − count +, each tap saved right away.
Future<void> showImageOCounterSheet(BuildContext context, String imageId) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  showDragHandle: true,
  builder: (_) => _ImageOSheet(imageId: imageId),
);

class _ImageOSheet extends ConsumerWidget {
  const _ImageOSheet({required this.imageId});

  final String imageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final changed = ref.watch(imageEditsProvider.select((m) => m[imageId]?.oCounter));
    final count = changed ?? ref.watch(imageDetailsProvider(imageId)).value?.oCounter;

    Future<void> change({required bool add}) async {
      add ? Haptics.medium() : Haptics.light();
      final messenger = ScaffoldMessenger.maybeOf(context);
      try {
        await ref.read(imageEditsProvider.notifier).changeO(imageId, add: add);
      } catch (e) {
        messenger?.showSnackBar(SnackBar(content: Text(l.saveFailed(errorText(l, e)))));
      }
    }

    final style = IconButton.styleFrom(minimumSize: const Size.square(64), iconSize: 32);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.l, 0, AppSpacing.l, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.oCounterTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.l),
            Semantics(
              container: true,
              label: l.oCounterTitle,
              value: count == null ? null : '$count',
              child: Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: l.removeO,
                    style: style,
                    icon: const Icon(Icons.remove),
                    onPressed: count == null || count == 0 ? null : () => change(add: false),
                  ),
                  Expanded(
                    child: count == null
                        ? const Center(child: CircularProgressIndicator())
                        : Text(
                            '$count',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                  ),
                  IconButton.filledTonal(
                    tooltip: l.addO,
                    style: style,
                    icon: const Icon(Icons.add),
                    onPressed: count == null ? null : () => change(add: true),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _edit(BuildContext context, WidgetRef ref, ImageItem image, ImageQuery query, VoidCallback onDeleted) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final l = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    final details = await container.read(imageDetailsProvider(image.id).future);
    if (!context.mounted) return;
    await openEditor(
      context,
      ref,
      ImageEditPage(
        image: details,
        onSaved: () async {
          final saved = await container.read(imageDetailsProvider(image.id).future);
          container.read(imageListProvider(query).notifier).updateItems(
            (i) => i.id == image.id
                ? i.copyWith(
                    title: saved.title ?? i.title,
                    date: saved.date,
                    clearDate: saved.date == null,
                    studio: saved.studio,
                    clearStudio: saved.studio == null,
                    performers: saved.performers,
                  )
                : i,
          );
        },
        onDelete: () async {
          final deleted = await deleteImageAsked(context, image, query);
          if (deleted) onDeleted();
          return deleted;
        },
      ),
    );
  } catch (e) {
    messenger?.showSnackBar(SnackBar(content: Text(errorText(l, e))));
  }
}

/// Asks, then deletes [image] (optionally its file) and drops it from
/// [query]'s list without reloading it.
Future<bool> deleteImageAsked(BuildContext context, ImageItem image, ImageQuery query) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final deleteFiles = await confirmDelete(
    context,
    title: l.deleteImageTitle,
    message: l.deleteImageMessage(image.title),
    fileOption: l.deleteImageFile,
  );
  if (deleteFiles == null) return false;
  try {
    await container.read(stashRepositoryProvider).deleteImages([image.id], deleteFiles: deleteFiles);
  } catch (e) {
    Haptics.error();
    messenger?.showSnackBar(SnackBar(content: Text(l.deleteFailed(errorText(l, e)))));
    return false;
  }
  Haptics.medium();
  // Every loaded image list drops it at once, the viewer's too.
  container.read(deletedItemsProvider.notifier).images([image.id]);
  container
    ..invalidate(galleryListProvider)
    ..invalidate(libraryStatsProvider);
  if (query.galleryId case final id?) container.invalidate(galleryProvider(id));
  messenger?.showSnackBar(SnackBar(content: Text(l.imageDeleted)));
  return true;
}

Future<void> _setGalleryCover(BuildContext context, String galleryId, String imageId) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    await container.read(stashRepositoryProvider).setGalleryCover(galleryId, imageId);
    Haptics.medium();
    container
      ..invalidate(galleryProvider(galleryId))
      ..invalidate(galleryListProvider);
    messenger?.showSnackBar(SnackBar(content: Text(l.galleryCoverSet)));
  } catch (e) {
    messenger?.showSnackBar(SnackBar(content: Text(l.saveFailed(errorText(l, e)))));
  }
}

/// Asks for a chapter's title and saves it: a new chapter at [imageIndex]
/// (1-based), or with [chapterId] a new title for that one.
Future<void> editGalleryChapter(
  BuildContext context, {
  required String galleryId,
  required int imageIndex,
  String? chapterId,
  String initialTitle = '',
}) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final result = await showTextInputDialog(
    context,
    title: chapterId == null ? l.galleryChapterNew(imageIndex) : l.galleryChapterRename,
    label: l.fieldTitle,
    initialText: initialTitle,
    actions: [(label: l.save, value: true)],
  );
  final title = result?.text;
  if (title == null) return;
  final repo = container.read(stashRepositoryProvider);
  try {
    if (chapterId == null) {
      await repo.createGalleryChapter(galleryId: galleryId, title: title, imageIndex: imageIndex);
    } else {
      await repo.updateGalleryChapter(chapterId, title: title);
    }
    Haptics.light();
    container.invalidate(galleryChaptersProvider(galleryId));
    messenger?.showSnackBar(SnackBar(content: Text(l.saved)));
  } catch (e) {
    messenger?.showSnackBar(SnackBar(content: Text(l.saveFailed(errorText(l, e)))));
  }
}

/// The image's stars, O's and "Edit" as a row of buttons, on top of its
/// info sheet (swiped up in the viewer); the same actions as its ⋮.
class ImageQuickActions extends ConsumerWidget {
  const ImageQuickActions({
    super.key,
    required this.image,
    required this.query,
    required this.viewerRef,
    required this.onDeleted,
  });

  final ImageItem image;
  final ImageQuery query;
  final WidgetRef viewerRef;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    // The sheet loaded the details: fresher than the list's item.
    final details = ref.watch(imageDetailsProvider(image.id)).value;
    final changed = ref.watch(imageEditsProvider.select((m) => m[image.id]));
    final stars = changed?.stars ?? starsOf(details?.rating100 ?? image.rating100);
    final oCount = changed?.oCounter ?? details?.oCounter ?? 0;
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        FilledButton.tonalIcon(
          icon: Icon(stars > 0 ? Icons.star_rounded : Icons.star_outline_rounded),
          label: Text(stars > 0 ? '$stars' : l.bulkRate),
          onPressed: () => _rate(context, image, query),
        ),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.water_drop_outlined),
          label: Text('$oCount'),
          onPressed: () => showImageOCounterSheet(context, image.id),
        ),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.edit_outlined),
          label: Text(l.edit),
          onPressed: () => _edit(context, viewerRef, image, query, onDeleted),
        ),
      ],
    );
  }
}
