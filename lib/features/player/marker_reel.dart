import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/scene.dart';
import '../../data/models/scene_details.dart';
import '../cast/cast_providers.dart';
import 'marker_parts.dart';
import 'player_providers.dart';

/// The running marker reel: [parts] of one scene played one after another.
class MarkerReel {
  const MarkerReel({required this.sceneId, required this.parts, this.index = 0});

  final String sceneId;
  final List<ReelPart> parts;
  final int index;

  ReelPart get part => parts[index];
  bool get hasNext => index + 1 < parts.length;

  MarkerReel at(int index) => MarkerReel(sceneId: sceneId, parts: parts, index: index);
}

/// Drives the marker reel in the normal player (19.3): follows the position
/// (local or the TV's) and jumps from part to part. Null without a reel.
///
/// The playback tracker is frozen meanwhile, so a reel neither moves the
/// resume position nor counts a play. The user leaves it with [leave], or by
/// seeking outside every part.
class MarkerReelNotifier extends Notifier<MarkerReel?> {
  /// How long a seek may take to show in the reported position.
  static const seekTimeout = Duration(seconds: 8);

  /// "Previous" restarts the part once this much of it has played.
  static const restartThreshold = 3.0;

  /// A position change larger than this between two updates is a seek.
  static const _jumpForward = 3.0;
  static const _jumpBack = -1.0;

  /// Where the last seek goes: until a position near it arrives, mpv and the
  /// TV still report the old one.
  double? _expected;
  Timer? _expectTimer;
  double? _last;
  double _duration = 0;
  bool _completionHeld = false;
  Timer? _completionTimer;
  List<StreamSubscription<Object?>> _subscriptions = const [];

  @override
  MarkerReel? build() {
    ref.onDispose(_cancel);
    return null;
  }

  /// Whether the player's "completed" belongs to the reel, so a queue must
  /// not go on to its next scene.
  bool holdsCompletion() => state != null || _completionHeld;

  /// Starts the reel of [scene]'s markers; false when there is nothing to
  /// play.
  bool start(Scene scene, List<SceneMarker> markers) {
    final player = ref.read(playerProvider);
    final duration = scene.duration > 0 ? scene.duration : player.state.duration.inMilliseconds / 1000;
    final parts = reelParts(markers, duration: duration);
    if (parts.isEmpty || ref.read(nowPlayingProvider)?.id != scene.id) return false;
    _cancel();
    _duration = duration;
    _completionHeld = false;
    // A queue's countdown would replace the scene under the reel.
    ref.read(autoplayCountdownProvider.notifier).cancel();
    // Before the first seek: this is the position to keep.
    ref.read(playbackTrackerProvider).freeze();
    state = MarkerReel(sceneId: scene.id, parts: parts);
    _subscriptions = [
      player.stream.position.listen((position) {
        if (!ref.read(isCastingProvider)) onPosition(position);
      }),
      player.stream.completed.listen((done) {
        if (done && !ref.read(isCastingProvider)) _onCompleted();
      }),
    ];
    _seek(0);
    if (ref.read(isCastingProvider)) {
      unawaited(ref.read(castServiceProvider).play());
    } else {
      unawaited(player.play());
    }
    return true;
  }

  void next() {
    final reel = state;
    if (reel == null) return;
    if (reel.hasNext) {
      _seek(reel.index + 1);
    } else {
      _finish();
    }
  }

  void previous() {
    final reel = state;
    if (reel == null) return;
    final position = _expected ?? _last ?? ref.read(nowPlayingProvider.notifier).currentPosition().inMilliseconds / 1000;
    final restart = reel.index == 0 || position > reel.part.start + restartThreshold;
    _seek(restart ? reel.index : reel.index - 1);
  }

  /// Ends the reel and plays the full video on from here.
  void leave() {
    if (state == null) return;
    clear();
    ref.read(playbackTrackerProvider).unfreeze();
  }

  /// Drops the reel without touching the tracker: the player moved to
  /// another scene or closed.
  void clear() {
    _cancel();
    _completionHeld = false;
    if (state != null) state = null;
  }

  /// The player is about to report [position] anew (a reload, a hand-over
  /// to or from the TV): not a seek of the user's.
  void expect(Duration position) {
    if (state != null) _expectAt(position.inMilliseconds / 1000);
  }

  void onPosition(Duration position) {
    final reel = state;
    if (reel == null) return;
    // Reported while a file opens.
    if (position <= Duration.zero) return;
    final seconds = position.inMilliseconds / 1000;
    final expected = _expected;
    if (expected != null) {
      if ((seconds - expected).abs() > 5 || seconds >= reel.part.end) return;
      _expected = null;
      _expectTimer?.cancel();
      _last = seconds;
    }
    final last = _last;
    _last = seconds;
    if (last != null && (seconds - last > _jumpForward || seconds - last < _jumpBack)) {
      // The user seeked: to another part, or out of the reel.
      final index = reel.parts.indexWhere((p) => p.contains(seconds, slack: 2));
      if (index < 0) {
        leave();
      } else if (index != reel.index) {
        state = reel.at(index);
      }
      return;
    }
    // A part up to the very end stops just short of it, before the player
    // reports the file as completed.
    final end = _duration > 0 && reel.part.end > _duration - 0.5 ? _duration - 0.5 : reel.part.end;
    if (seconds < end) return;
    if (!reel.hasNext) {
      _finish();
    } else if (reel.parts[reel.index + 1].start - reel.part.end < 0.1) {
      // Adjoining parts play through without a seek.
      state = reel.at(reel.index + 1);
    } else {
      _seek(reel.index + 1);
    }
  }

  void _onCompleted() {
    final reel = state;
    if (reel == null || _expected != null) return;
    if (reel.hasNext) {
      _seek(reel.index + 1);
      unawaited(ref.read(playerProvider).play());
    } else {
      _completionHeld = true;
      _finish();
    }
  }

  /// The last part is over: stop there.
  void _finish() {
    if (ref.read(isCastingProvider)) {
      unawaited(ref.read(castServiceProvider).pause());
    } else {
      unawaited(ref.read(playerProvider).pause());
    }
    final held = _completionHeld;
    clear();
    // The player may report positions until the pause lands.
    ref.read(playbackTrackerProvider).unfreeze(onReplay: true);
    if (held) {
      // Long enough for every listener of this "completed" to see it.
      _completionHeld = true;
      _completionTimer = Timer(const Duration(seconds: 1), () => _completionHeld = false);
    }
  }

  void _seek(int index) {
    final reel = state;
    if (reel == null) return;
    state = reel.at(index);
    final start = reel.parts[index].start;
    _expectAt(start);
    ref.read(nowPlayingProvider.notifier).seekTo(start);
  }

  void _expectAt(double seconds) {
    _expected = seconds;
    _last = null;
    _expectTimer?.cancel();
    _expectTimer = Timer(seekTimeout, () => _expected = null);
  }

  void _cancel() {
    _expectTimer?.cancel();
    _completionTimer?.cancel();
    _expected = null;
    _last = null;
    for (final s in _subscriptions) {
      s.cancel();
    }
    _subscriptions = const [];
  }
}

final markerReelProvider = NotifierProvider<MarkerReelNotifier, MarkerReel?>(MarkerReelNotifier.new);
