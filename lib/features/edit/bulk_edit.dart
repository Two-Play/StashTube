import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/haptics.dart';
import '../../core/config/theme.dart';
import '../../data/models/scene.dart';
import '../../data/providers.dart';
import '../../data/repositories/stash_repository.dart';
import '../../l10n/l10n.dart';
import '../../widgets/scene_selection.dart';
import '../../widgets/stash_image.dart';
import '../library/watch_later.dart';
import '../player/player_providers.dart';
import '../player/scene_actions.dart' show showStarsSheet;
import '../player/scene_edits.dart';
import 'edit_common.dart';
import 'manage_actions.dart';

/// The bar over a list while scenes are selected: how many, select all
/// loaded, close, and the changes for all of them (tags, performers,
/// studio, rating, organized, merge, delete).
class SceneSelectionBar extends ConsumerWidget {
  const SceneSelectionBar({super.key, required this.selection, required this.loaded});

  final SceneSelection selection;

  /// The scenes the list has loaded, for "Select all".
  final List<Scene> loaded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final allSelected = loaded.isNotEmpty && loaded.every((s) => selection.contains(s.id));
    return Semantics(
      container: true,
      liveRegion: true,
      child: Material(
        color: scheme.secondaryContainer,
        elevation: 6,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
          child: Row(
            children: [
              IconButton(
                tooltip: l.selectionClear,
                icon: const Icon(Icons.close),
                onPressed: selection.clear,
              ),
              Expanded(
                child: Text(
                  l.selectedCount(selection.length),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(color: scheme.onSecondaryContainer),
                ),
              ),
              IconButton(
                tooltip: allSelected ? l.selectionClear : l.selectAllLoaded,
                icon: Icon(allSelected ? Icons.deselect : Icons.select_all),
                onPressed: allSelected ? selection.clear : () => selection.addAll(loaded),
              ),
              IconButton(
                tooltip: l.addTags,
                icon: const Icon(Icons.sell_outlined),
                onPressed: () => _changeTags(context, selection, add: true),
              ),
              IconButton(
                tooltip: l.bulkMoreActions,
                icon: const Icon(Icons.more_vert),
                onPressed: () => _showActions(context, selection),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showActions(BuildContext context, SceneSelection selection) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  showDragHandle: true,
  builder: (sheetContext) {
    final l = sheetContext.l10n;
    final error = Theme.of(sheetContext).colorScheme.error;
    // Closes the sheet, then acts on the list's context.
    void go(Future<void> Function() action) {
      Navigator.pop(sheetContext);
      action();
    }

    final count = selection.length;
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.l, 0, AppSpacing.l, AppSpacing.s),
              child: Text(l.selectedCount(count), style: Theme.of(sheetContext).textTheme.titleMedium),
            ),
            ListTile(
              leading: const Icon(Icons.sell_outlined),
              title: Text(l.addTags),
              onTap: () => go(() => _changeTags(context, selection, add: true)),
            ),
            ListTile(
              leading: const Icon(Icons.label_off_outlined),
              title: Text(l.bulkRemoveTags),
              onTap: () => go(() => _changeTags(context, selection, add: false)),
            ),
            ListTile(
              leading: const Icon(Icons.person_add_alt),
              title: Text(l.bulkAddPerformers),
              onTap: () => go(() => _changePerformers(context, selection, add: true)),
            ),
            ListTile(
              leading: const Icon(Icons.person_remove_outlined),
              title: Text(l.bulkRemovePerformers),
              onTap: () => go(() => _changePerformers(context, selection, add: false)),
            ),
            ListTile(
              leading: const Icon(Icons.subscriptions_outlined),
              title: Text(l.bulkSetStudio),
              onTap: () => go(() => _setStudio(context, selection)),
            ),
            ListTile(
              leading: const Icon(Icons.star_outline),
              title: Text(l.bulkRate),
              onTap: () => go(() => _rate(context, selection)),
            ),
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: Text(l.bulkMarkOrganized),
              onTap: () => go(() => _apply(context, selection, {'organized': true})),
            ),
            ListTile(
              leading: const Icon(Icons.radio_button_unchecked),
              title: Text(l.bulkMarkUnorganized),
              onTap: () => go(() => _apply(context, selection, {'organized': false})),
            ),
            if (count > 1)
              ListTile(
                leading: const Icon(Icons.merge),
                title: Text(l.mergeScenes),
                subtitle: Text(l.mergeScenesHint),
                onTap: () => go(() => _merge(context, selection)),
              ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: error),
              title: Text(l.deleteScenesAction(count), style: TextStyle(color: error)),
              onTap: () => go(() async {
                if (await deleteScenesAsked(context, selection.scenes)) selection.clear();
              }),
            ),
          ],
        ),
      ),
    );
  },
);

/// Saves [changes] for every selected scene, then reloads the lists and
/// ends the selection.
Future<void> _apply(BuildContext context, SceneSelection selection, Map<String, dynamic> changes) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final scenes = selection.scenes;
  try {
    await container.read(stashRepositoryProvider).bulkUpdateScenes([for (final s in scenes) s.id], changes);
  } catch (e) {
    Haptics.error();
    messenger?.showSnackBar(SnackBar(content: Text(l.saveFailed(errorText(l, e)))));
    return;
  }
  Haptics.medium();
  final edits = container.read(sceneEditsProvider.notifier);
  for (final s in scenes) {
    edits.forget(s.id);
  }
  container
    ..invalidate(sceneListProvider)
    ..invalidate(watchLaterScenesProvider);
  selection.clear();
  messenger?.showSnackBar(SnackBar(content: Text(l.bulkSaved(scenes.length))));
  await container.read(nowPlayingProvider.notifier).refreshScenes({for (final s in scenes) s.id});
}

Future<void> _changeTags(BuildContext context, SceneSelection selection, {required bool add}) async {
  final List<String>? ids;
  if (add) {
    ids = (await showTagPicker(context, const []))?.map((t) => t.id).toList();
  } else {
    // As shown: with the tags changed in this session.
    final edits = ProviderScope.containerOf(context, listen: false).read(sceneEditsProvider);
    ids = await _pickToRemove(context, context.l10n.bulkRemoveTags, [
      for (final s in selection.scenes)
        for (final t in edits[s.id]?.tags ?? s.tags) (id: t.id, name: '#${t.name}'),
    ]);
  }
  if (ids == null || ids.isEmpty || !context.mounted) return;
  await _apply(context, selection, {
    'tag_ids': {'ids': ids, 'mode': add ? 'ADD' : 'REMOVE'},
  });
}

Future<void> _changePerformers(BuildContext context, SceneSelection selection, {required bool add}) async {
  final ids = add
      ? (await showPerformerPicker(context, const []))?.map((p) => p.id).toList()
      : await _pickToRemove(context, context.l10n.bulkRemovePerformers, [
          for (final s in selection.scenes)
            for (final p in s.performers) (id: p.id, name: p.name),
        ]);
  if (ids == null || ids.isEmpty || !context.mounted) return;
  await _apply(context, selection, {
    'performer_ids': {'ids': ids, 'mode': add ? 'ADD' : 'REMOVE'},
  });
}

typedef _Removable = ({String id, String name});

/// Asks which of the selection's tags or performers to remove; nothing is
/// ticked at first. [found] has one entry for each scene that has it.
/// Null when closed without removing anything.
Future<List<String>?> _pickToRemove(BuildContext context, String title, List<_Removable> found) =>
    showModalBottomSheet<List<String>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RemoveSheet(title: title, found: found),
    );

class _RemoveSheet extends StatefulWidget {
  const _RemoveSheet({required this.title, required this.found});

  final String title;
  final List<_Removable> found;

  @override
  State<_RemoveSheet> createState() => _RemoveSheetState();
}

class _RemoveSheetState extends State<_RemoveSheet> {
  final _picked = <String>{};
  final _counts = <String, int>{};
  late final List<_Removable> _options;

  @override
  void initState() {
    super.initState();
    for (final f in widget.found) {
      _counts.update(f.id, (n) => n + 1, ifAbsent: () => 1);
    }
    _options = {for (final f in widget.found) f.id: f}.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.l, 0, AppSpacing.l, AppSpacing.s),
              child: Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
            ),
            if (_options.isEmpty)
              Padding(padding: const EdgeInsets.all(AppSpacing.l), child: Text(l.bulkNothingToRemove))
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final o in _options)
                      CheckboxListTile(
                        value: _picked.contains(o.id),
                        title: Text(o.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(l.scenesCount(_counts[o.id]!)),
                        onChanged: withHaptic(
                          (on) => setState(() => on == true ? _picked.add(o.id) : _picked.remove(o.id)),
                        ),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: FilledButton(
                onPressed: _picked.isEmpty ? null : () => Navigator.pop(context, _picked.toList()),
                child: Text(l.bulkRemoveCount(_picked.length)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _setStudio(BuildContext context, SceneSelection selection) async {
  final studio = await showStudioPicker(context);
  if (studio == null || !context.mounted) return;
  await _apply(context, selection, {'studio_id': studio.id});
}

Future<void> _rate(BuildContext context, SceneSelection selection) => showStarsSheet(
  context,
  title: context.l10n.bulkRateTitle(selection.length),
  stars: (_) => 0,
  onRate: (ref, stars) {
    // Stash leaves the ratings alone without a value: there is no "none".
    if (stars > 0) _apply(context, selection, {'rating100': stars * 20});
  },
);

/// Asks which of the selected scenes to keep, then merges the others into
/// it: their files become its files, their plays and O's add up.
Future<void> _merge(BuildContext context, SceneSelection selection) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final scenes = selection.scenes;
  final keep = await pickSceneToKeep(context, scenes);
  if (keep == null) return;
  final sources = [
    for (final s in scenes)
      if (s.id != keep.id) s.id,
  ];
  try {
    await container.read(stashRepositoryProvider).mergeScenes(sources, keep.id);
  } catch (e) {
    Haptics.error();
    messenger?.showSnackBar(SnackBar(content: Text(l.mergeFailed(errorText(l, e)))));
    return;
  }
  Haptics.medium();
  await scenesGone(container, sources);
  selection.clear();
  messenger?.showSnackBar(SnackBar(content: Text(l.merged(sources.length, keep.title))));
}

/// A dialog listing [scenes] to pick the one the others merge into; it
/// keeps its title and details. Null when cancelled.
Future<Scene?> pickSceneToKeep(BuildContext context, List<Scene> scenes, {String? subtitle}) =>
    showDialog<Scene>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) {
        final l = dialogContext.l10n;
        return AlertDialog(
          icon: const Icon(Icons.merge),
          title: Text(l.mergeScenesTitle),
          contentPadding: const EdgeInsets.only(top: AppSpacing.l),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.s),
                  child: Text(l.mergeScenesKeep),
                ),
                for (final scene in scenes)
                  ListTile(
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
                    subtitle: subtitle == null ? null : Text(subtitle),
                    onTap: () => Navigator.pop(dialogContext, scene),
                  ),
              ],
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l.cancel))],
        );
      },
    );
