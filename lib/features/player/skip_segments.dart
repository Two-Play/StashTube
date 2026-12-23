import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../cast/cast_providers.dart';
import '../settings/skip_settings.dart';
import 'marker_parts.dart';
import 'marker_reel.dart';
import 'player_providers.dart';

/// The stretch at the playback position that can be skipped, or null (19.4).
///
/// It follows the position by itself (also with the player collapsed or in the
/// background), so automatic skipping doesn't depend on the controls. It
/// skips a segment by itself only once per playback, and only when playback
/// ran into it: seeking into it, or starting a scene at a chosen marker,
/// only offers the button. Idle during a marker reel.
class SkipNotifier extends Notifier<SkipSegment?> {
  /// How long a skip may take to show in the reported position.
  static const seekTimeout = Duration(seconds: 5);

  String? _sceneId;
  ProviderSubscription<Object?>? _details;
  StreamSubscription<Duration>? _positions;

  /// Where the current uninterrupted stretch of playback began.
  double? _runFrom;
  double? _last;

  /// The scene's file is loading or loaded; until then the player or the TV
  /// still reports the previous one.
  bool _live = false;

  /// The stretch is the one the scene started with (not at a chosen time).
  bool _opening = false;

  /// Segments already skipped in this playback.
  final _done = <String>{};
  double? _skippingTo;
  Timer? _skipTimer;

  @override
  SkipSegment? build() {
    ref.onDispose(_cancel);
    return null;
  }

  /// A scene starts playing; [chosen] when at a time the user picked.
  void start(String sceneId, {required bool chosen}) {
    _cancel();
    _sceneId = sceneId;
    _opening = !chosen;
    if (state != null) state = null;
    _positions = ref.read(playerProvider).stream.position.listen((position) {
      if (!ref.read(isCastingProvider)) onPosition(position);
    });
  }

  /// The player (or the TV) now has the scene's file.
  void opened() {
    if (_live) return;
    _live = true;
    _last = null;
  }

  void stop() {
    _cancel();
    if (state != null) state = null;
  }

  /// Jumps over the current segment.
  void skip() {
    final segment = state;
    if (segment == null) return;
    _skip(segment);
  }

  void onPosition(Duration position) {
    final sceneId = _sceneId;
    // Zero is reported while a file opens.
    if (sceneId == null || !_live || position <= Duration.zero) return;
    final seconds = position.inMilliseconds / 1000;
    final last = _last;
    _last = seconds;
    if (last == null) {
      _runFrom = seconds;
    } else if (seconds - last > 3 || seconds - last < -1) {
      _runFrom = seconds;
      _opening = false;
    }

    final settings = ref.read(skipSettingsProvider);
    if (settings.tags.isEmpty || ref.read(markerReelProvider) != null) {
      if (state != null) state = null;
      return;
    }
    final skippingTo = _skippingTo;
    if (skippingTo != null) {
      // Still the position from before the skip.
      if (seconds < skippingTo - 1) return;
      _skippingTo = null;
      _skipTimer?.cancel();
    }
    _details ??= ref.listen(sceneDetailsProvider(sceneId), (_, _) {});
    final details = ref.read(sceneDetailsProvider(sceneId)).value;
    if (details == null) return;
    final segment = skipSegments(details.markers, settings.tagIds).where((s) => s.contains(seconds)).firstOrNull;
    if (segment != null &&
        settings.automatic &&
        !_done.contains(segment.id) &&
        (_opening || _runFrom! < segment.start - 0.5)) {
      _skip(segment);
      return;
    }
    if (segment?.id != state?.id || segment?.end != state?.end) state = segment;
  }

  void _skip(SkipSegment segment) {
    _done.add(segment.id);
    _skippingTo = segment.end;
    _skipTimer?.cancel();
    _skipTimer = Timer(seekTimeout, () => _skippingTo = null);
    state = null;
    ref.read(nowPlayingProvider.notifier).seekTo(segment.end);
  }

  void _cancel() {
    _positions?.cancel();
    _positions = null;
    _details?.close();
    _details = null;
    _skipTimer?.cancel();
    _skippingTo = null;
    _sceneId = null;
    _live = false;
    _runFrom = null;
    _last = null;
    _done.clear();
  }
}

final skipSegmentProvider = NotifierProvider<SkipNotifier, SkipSegment?>(SkipNotifier.new);
