import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/haptics.dart';
import '../../core/config/theme.dart';
import '../../data/models/scene_details.dart';
import '../../l10n/l10n.dart';
import 'marker_parts.dart';
import 'marker_reel.dart';
import 'player_providers.dart';
import 'skip_segments.dart';

/// What the video offers about the marked parts: the running marker reel
/// (19.3), else the Skip button inside a part to skip (19.4), else nothing.
/// Scales down rather than overflowing.
class PlayerPartActions extends ConsumerWidget {
  const PlayerPartActions({super.key, this.alignment = Alignment.center, this.showSteps = false});

  final Alignment alignment;

  /// With previous/next, where the controls don't have them in the middle.
  final bool showSteps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reel = ref.watch(markerReelProvider);
    final Widget child;
    if (reel != null) {
      child = _ReelBar(reel: reel, showSteps: showSteps);
    } else if (ref.watch(skipSegmentProvider) != null) {
      child = const _SkipButton();
    } else {
      return const SizedBox.shrink();
    }
    return Align(
      alignment: alignment,
      child: FittedBox(fit: BoxFit.scaleDown, child: child),
    );
  }
}

/// [PlayerPartActions] over the video while the controls are hidden: the
/// reel at the top left, the Skip button at the bottom right.
class HiddenControlsPartActions extends ConsumerWidget {
  const HiddenControlsPartActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reeling = ref.watch(markerReelProvider) != null;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s),
      child: PlayerPartActions(alignment: reeling ? Alignment.topLeft : Alignment.bottomRight),
    );
  }
}

class _SkipButton extends ConsumerWidget {
  const _SkipButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) => FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.of(context).videoScrim,
          foregroundColor: Colors.white,
        ),
        icon: const Icon(Icons.skip_next_rounded),
        label: Text(context.l10n.skipMarked),
        onPressed: () {
          Haptics.light();
          ref.read(skipSegmentProvider.notifier).skip();
        },
      );
}

/// "Reel 2/5" with a way back to the full video.
class _ReelBar extends ConsumerWidget {
  const _ReelBar({required this.reel, required this.showSteps});

  final MarkerReel reel;
  final bool showSteps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final notifier = ref.read(markerReelProvider.notifier);
    Widget step(IconData icon, String tooltip, VoidCallback onPressed) => IconButton(
          tooltip: tooltip,
          color: Colors.white,
          visualDensity: VisualDensity.compact,
          icon: Icon(icon),
          onPressed: () {
            Haptics.light();
            onPressed();
          },
        );
    return DecoratedBox(
      decoration: BoxDecoration(color: AppColors.of(context).videoScrim, borderRadius: AppRadius.pillBorder),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.m, right: AppSpacing.xs),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showSteps) step(Icons.skip_previous_rounded, l.previousPart, notifier.previous),
              Semantics(
                label: '${l.markerReel}, ${reel.part.marker.title}',
                child: Text(
                  l.reelPart(reel.index + 1, reel.parts.length),
                  style: const TextStyle(color: Colors.white, fontSize: AppTextSize.overlayBody),
                ),
              ),
              if (showSteps) step(Icons.skip_next_rounded, l.nextPart, notifier.next),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.white, visualDensity: VisualDensity.compact),
                onPressed: () {
                  Haptics.light();
                  notifier.leave();
                },
                child: Text(l.leaveReel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The heading of the markers under the video, with the button that starts
/// the reel; while it runs, the reel's part and its controls.
class ChapterHeader extends ConsumerWidget {
  const ChapterHeader({super.key, required this.sceneId, required this.markers});

  final String sceneId;
  final List<SceneMarker> markers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final scene = ref.watch(nowPlayingProvider);
    final reel = ref.watch(markerReelProvider);
    final notifier = ref.read(markerReelProvider.notifier);
    final playing = scene != null && scene.id == sceneId;

    Widget step(IconData icon, String tooltip, VoidCallback onPressed) => IconButton(
          tooltip: tooltip,
          icon: Icon(icon),
          onPressed: () {
            Haptics.light();
            onPressed();
          },
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      // Under the heading when large text leaves no room beside it.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.s,
        children: [
          Text(l.chapters, style: theme.textTheme.titleSmall),
          if (reel != null && reel.sceneId == sceneId)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                step(Icons.skip_previous_rounded, l.previousPart, notifier.previous),
                Text(l.reelPart(reel.index + 1, reel.parts.length), style: theme.textTheme.labelLarge),
                step(Icons.skip_next_rounded, l.nextPart, notifier.next),
                TextButton(onPressed: notifier.leave, child: Text(l.leaveReel)),
              ],
            )
          else if (playing && reelParts(markers, duration: scene.duration).isNotEmpty)
            TextButton.icon(
              icon: const Icon(Icons.playlist_play_rounded),
              label: Text(l.playMarkerReel),
              onPressed: () {
                Haptics.light();
                notifier.start(scene, markers);
              },
            ),
        ],
      ),
    );
  }
}
