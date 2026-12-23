import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/haptics.dart';
import '../../data/models/list_queries.dart';
import '../../data/repositories/stash_repository.dart';
import '../../l10n/l10n.dart';
import '../player/player_providers.dart';

/// Plays one scene from the whole library, picked by Stash (a single page of
/// one, sorted `random_<seed>`): home's dice and the quick action.
Future<void> playRandomScene(BuildContext context, WidgetRef ref) async {
  Haptics.medium();
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final page =
        await ref.read(stashRepositoryProvider).findScenes(SceneQuery(sort: SceneSort.random), perPage: 1);
    if (!context.mounted) return;
    final scene = page.items.firstOrNull;
    if (scene == null) {
      messenger.showSnackBar(SnackBar(content: Text(l.randomSceneNone)));
    } else {
      ref.read(nowPlayingProvider.notifier).play(scene);
    }
  } catch (e) {
    if (!context.mounted) return;
    Haptics.error();
    messenger.showSnackBar(SnackBar(content: Text(errorText(l, e))));
  }
}
