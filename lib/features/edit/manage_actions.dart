import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/haptics.dart';
import '../../data/models/performer.dart';
import '../../data/models/scene.dart';
import '../../data/models/tag.dart';
import '../../data/providers.dart';
import '../../data/repositories/stash_repository.dart';
import '../../l10n/l10n.dart';
import '../library/watch_later.dart';
import '../player/player_providers.dart';
import 'edit_common.dart';

/// Asks before deleting: [title] and [message], and with [fileOption] a
/// check box to also delete the files from the server's disk (off at
/// first). Null when cancelled, else whether to delete the files.
Future<bool?> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
  String? fileOption,
}) {
  var deleteFiles = false;
  return showDialog<bool>(
    context: context,
    useRootNavigator: true,
    builder: (dialogContext) {
      final l = dialogContext.l10n;
      final error = Theme.of(dialogContext).colorScheme.error;
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          icon: Icon(Icons.delete_outline, color: error),
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
              if (fileOption != null)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: deleteFiles,
                  title: Text(fileOption),
                  subtitle: deleteFiles ? Text(l.deleteFilesWarning, style: TextStyle(color: error)) : null,
                  onChanged: withHaptic((v) => setState(() => deleteFiles = v ?? false)),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l.cancel)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: error, foregroundColor: Theme.of(context).colorScheme.onError),
              onPressed: () => Navigator.pop(dialogContext, deleteFiles),
              child: Text(l.delete),
            ),
          ],
        ),
      );
    },
  );
}

/// Asks, then deletes [scenes] (optionally with their files): closes the
/// player when it plays one of them, drops them from "Watch later" and
/// reloads the lists. Returns whether they were deleted.
Future<bool> deleteScenesAsked(BuildContext context, List<Scene> scenes) async {
  if (scenes.isEmpty) return false;
  final l = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final deleteFiles = await confirmDelete(
    context,
    title: scenes.length == 1 ? l.deleteSceneTitle : l.deleteScenesTitle(scenes.length),
    message: scenes.length == 1 ? l.deleteSceneMessage(scenes.single.title) : l.deleteScenesMessage(scenes.length),
    fileOption: l.deleteSceneFiles(scenes.length),
  );
  if (deleteFiles == null) return false;
  final ids = [for (final s in scenes) s.id];
  try {
    await container.read(stashRepositoryProvider).deleteScenes(ids, deleteFiles: deleteFiles);
  } catch (e) {
    Haptics.error();
    messenger?.showSnackBar(SnackBar(content: Text(l.deleteFailed(errorText(l, e)))));
    return false;
  }
  Haptics.medium();
  await scenesGone(container, ids);
  messenger?.showSnackBar(SnackBar(content: Text(l.scenesDeleted(ids.length))));
  return true;
}

/// Scenes that are gone from the server (deleted, merged into another)
/// leave the app at once: the loaded lists and their markers drop them
/// without reloading, the queue and the player's history forget them (the
/// queue goes on with the next one), and "Watch later" too.
Future<void> scenesGone(ProviderContainer container, List<String> ids) async {
  container.read(deletedItemsProvider.notifier).scenes(ids);
  container.read(nowPlayingProvider.notifier).forgetScenes(ids.toSet());
  final watchLater = container.read(watchLaterProvider.notifier);
  for (final id in ids) {
    if (watchLater.contains(id)) await watchLater.remove(id);
  }
  container
    ..invalidate(markerCountProvider)
    ..invalidate(libraryStatsProvider);
}

/// What else can be deleted, for [deleteAsked].
enum DeletableKind { performer, studio, tag, group, gallery }

/// Asks, then deletes one performer, studio, tag, group or gallery (a
/// gallery optionally with its files) and reloads what showed it. Returns
/// whether it was deleted.
Future<bool> deleteAsked(BuildContext context, DeletableKind kind, {required String id, required String name}) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final deleteFiles = await confirmDelete(
    context,
    title: switch (kind) {
      DeletableKind.performer => l.deletePerformerTitle,
      DeletableKind.studio => l.deleteStudioTitle,
      DeletableKind.tag => l.deleteTagTitle,
      DeletableKind.group => l.deleteGroupTitle,
      DeletableKind.gallery => l.deleteGalleryTitle,
    },
    message: kind == DeletableKind.gallery ? l.deleteGalleryMessage(name) : l.deleteItemMessage(name),
    fileOption: kind == DeletableKind.gallery ? l.deleteGalleryFiles : null,
  );
  if (deleteFiles == null) return false;
  final repo = container.read(stashRepositoryProvider);
  try {
    await switch (kind) {
      DeletableKind.performer => repo.deletePerformer(id),
      DeletableKind.studio => repo.deleteStudio(id),
      DeletableKind.tag => repo.deleteTag(id),
      DeletableKind.group => repo.deleteGroup(id),
      DeletableKind.gallery => repo.deleteGallery(id, deleteFiles: deleteFiles),
    };
  } catch (e) {
    Haptics.error();
    messenger?.showSnackBar(SnackBar(content: Text(l.deleteFailed(errorText(l, e)))));
    return false;
  }
  Haptics.medium();
  // The scenes' cards show their performers, studio and tags.
  container
    ..invalidate(sceneListProvider)
    ..invalidate(libraryStatsProvider);
  switch (kind) {
    case DeletableKind.performer:
      container.invalidate(performerListProvider);
    case DeletableKind.studio:
      container.invalidate(studioListProvider);
    case DeletableKind.tag:
      container.invalidate(tagListProvider);
    case DeletableKind.group:
      container.invalidate(groupListProvider);
    case DeletableKind.gallery:
      container
        ..invalidate(galleryListProvider)
        ..invalidate(imageListProvider);
  }
  messenger?.showSnackBar(SnackBar(content: Text(l.deleted(name))));
  return true;
}

/// Asks which performers to merge into [into], then merges them: their
/// scenes, images and galleries move to [into], and they are deleted.
Future<bool> mergePerformersAsked(BuildContext context, Performer into) async {
  final picked = await showPerformerPicker(context, const [], exclude: {into.id});
  if (picked == null || picked.isEmpty || !context.mounted) return false;
  return _mergeAsked(
    context,
    names: [for (final p in picked) p.name],
    into: into.name,
    merge: (repo) => repo.mergePerformers([for (final p in picked) p.id], into.id),
    invalidate: (container) => container
      ..invalidate(performerListProvider)
      ..invalidate(performerProvider(into.id))
      ..invalidate(performerProfileProvider(into.id)),
  );
}

/// Asks which tags to merge into [into], then merges them.
Future<bool> mergeTagsAsked(BuildContext context, Tag into) async {
  final picked = await showTagPicker(context, const [], exclude: {into.id});
  if (picked == null || picked.isEmpty || !context.mounted) return false;
  return _mergeAsked(
    context,
    names: [for (final t in picked) '#${t.name}'],
    into: '#${into.name}',
    merge: (repo) => repo.mergeTags([for (final t in picked) t.id], into.id),
    invalidate: (container) => container
      ..invalidate(tagListProvider)
      ..invalidate(tagProvider(into.id)),
  );
}

Future<bool> _mergeAsked(
  BuildContext context, {
  required List<String> names,
  required String into,
  required Future<void> Function(StashRepository repo) merge,
  required void Function(ProviderContainer container) invalidate,
}) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final ok = await showDialog<bool>(
    context: context,
    useRootNavigator: true,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.merge),
      title: Text(l.mergeTitle),
      content: Text(l.mergeMessage(names.join(', '), into)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.mergeAction)),
      ],
    ),
  );
  if (ok != true) return false;
  try {
    await merge(container.read(stashRepositoryProvider));
  } catch (e) {
    Haptics.error();
    messenger?.showSnackBar(SnackBar(content: Text(l.mergeFailed(errorText(l, e)))));
    return false;
  }
  Haptics.medium();
  invalidate(container);
  container.invalidate(sceneListProvider);
  messenger?.showSnackBar(SnackBar(content: Text(l.merged(names.length, into))));
  return true;
}
