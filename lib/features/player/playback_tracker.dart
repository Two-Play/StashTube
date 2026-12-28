import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../data/models/scene.dart';

/// The server calls the tracker needs; implemented by `StashRepository`.
abstract interface class PlaybackActivityApi {
  /// Stores the resume position and adds [playDuration] seconds to the
  /// scene's total watch time (`sceneSaveActivity`).
  Future<void> saveActivity(String sceneId, {required double resumeTime, required double playDuration});

  /// Increments the play count (`sceneAddPlay`).
  Future<void> addPlay(String sceneId);
}

/// Bookkeeping for "continue watching" (backlog 4.8) and play counts (4.9).
///
/// Fed with player events; it is free of Flutter/media_kit types so the
/// policy can be unit tested:
/// * Only time actually watched counts: position jumps (seeks) are ignored.
/// * The activity is saved every [saveInterval] of watching, on pause and on [stop].
/// * A play is counted once per session after watching [playThresholdFraction]
///   of the scene, capped at [maxPlayThreshold].
/// * Near the end ([finishedFraction]) the resume position is reset to 0.
/// * During a marker reel ([freeze]) the resume position stays where it was
///   and no play is counted: jumping through the marked parts isn't watching
///   the scene. [unfreeze] keeps that position until something is actually
///   watched.
/// * While a file opens ([opening] to [opened]) the player reports 0, or
///   still the previous file's position: such positions don't count, else
///   closing the player early would overwrite the resume position.
class PlaybackTracker {
  PlaybackTracker({
    required this.api,
    this.onResumeSaved,
    this.saveInterval = const Duration(seconds: 15),
    this.playThresholdFraction = 0.1,
    this.maxPlayThreshold = const Duration(seconds: 60),
    this.finishedFraction = 0.95,
  });

  final PlaybackActivityApi api;

  /// Called after the resume position was saved, so lists can show progress
  /// without refetching.
  final void Function(String sceneId, double resumeTime)? onResumeSaved;
  final Duration saveInterval;
  final double playThresholdFraction;
  final Duration maxPlayThreshold;
  final double finishedFraction;

  /// Position jumps larger than this between two updates are treated as seeks.
  static const _maxTickSeconds = 2.0;

  Scene? _scene;
  double _position = 0;
  double _duration = 0;
  bool _playing = false;
  double _unsavedWatched = 0;
  double _sessionWatched = 0;
  double? _lastSavedResume;
  bool _playCounted = false;
  bool _reeling = false;
  bool _releaseOnPlay = false;
  double? _frozenResume;

  /// The file being opened (see [opening]); null once it is open.
  Object? _opening;

  /// Whether the open file still has to report its first position.
  bool _awaitingPosition = false;

  Scene? get scene => _scene;

  /// The resume position held by a reel; null when positions count as usual.
  double? get frozenResume => _frozenResume;

  /// Whether a file is being opened: the player's position isn't this
  /// scene's yet.
  bool get isOpening => _opening != null;

  /// The scene's last known position, in seconds; until its file is open,
  /// where that will start.
  double get position => _position;

  /// A file (another scene, quality, device) is being opened: until
  /// [opened] gets the returned token, positions don't count. Opening
  /// another one meanwhile makes the older token void.
  Object opening() => _opening = Object();

  /// The file is open: positions count from its first one after 0 on (0 is
  /// what a player reports that hasn't loaded anything).
  void opened(Object token) {
    if (!identical(_opening, token)) return;
    _opening = null;
    _awaitingPosition = true;
  }

  /// Keeps the resume position as it is now, until [unfreeze].
  void freeze() {
    if (_scene == null) return;
    _frozenResume ??= resumeTimeFor(_position);
    _reeling = true;
    _releaseOnPlay = false;
  }

  /// Positions count again, from the next stretch of watching on. With
  /// [onReplay] only once playback has stopped and started anew: after a
  /// finished reel the player still reports positions until its pause lands.
  void unfreeze({bool onReplay = false}) {
    if (onReplay) {
      _releaseOnPlay = true;
    } else {
      _reeling = false;
      _releaseOnPlay = false;
    }
  }

  /// Starts a new session; saves the previous one first.
  Future<void> start(Scene scene) async {
    final previous = _flush();
    _reeling = false;
    _releaseOnPlay = false;
    _frozenResume = null;
    _scene = scene;
    _position = scene.resumeTime;
    _duration = scene.duration;
    _playing = false;
    _unsavedWatched = 0;
    _sessionWatched = 0;
    _lastSavedResume = scene.resumeTime;
    _playCounted = false;
    await previous;
  }

  /// Saves and ends the current session.
  Future<void> stop() async {
    final pending = _flush();
    _reeling = false;
    _releaseOnPlay = false;
    _frozenResume = null;
    _opening = null;
    _awaitingPosition = false;
    _scene = null;
    await pending;
  }

  /// Saves without ending the session, e.g. when the app goes to background.
  Future<void> flush() => _flush();

  void onDuration(Duration duration) {
    if (duration > Duration.zero) _duration = duration.inMilliseconds / 1000;
  }

  void onPlaying(bool playing) {
    final paused = _playing && !playing;
    if (playing && !_playing && _releaseOnPlay) unfreeze();
    _playing = playing;
    if (paused) _flush();
  }

  void onPosition(Duration position) {
    if (_opening != null) return;
    if (_awaitingPosition) {
      if (position <= Duration.zero) return;
      _awaitingPosition = false;
    }
    final seconds = position.inMilliseconds / 1000;
    final delta = seconds - _position;
    _position = seconds;
    if (_scene == null || !_playing || delta <= 0 || delta > _maxTickSeconds) return;

    _unsavedWatched += delta;
    if (!_reeling) {
      _frozenResume = null;
      _sessionWatched += delta;
      _maybeCountPlay();
    }
    if (_unsavedWatched >= saveInterval.inMilliseconds / 1000) _flush();
  }

  /// Resume position to store for [position]: 0 once the scene is (nearly) finished.
  double resumeTimeFor(double position) =>
      _duration > 0 && position >= _duration * finishedFraction ? 0 : position;

  void _maybeCountPlay() {
    final scene = _scene;
    if (_playCounted || scene == null) return;
    final cap = maxPlayThreshold.inMilliseconds / 1000;
    final threshold = _duration > 0 ? min(_duration * playThresholdFraction, cap) : cap;
    if (_sessionWatched < threshold) return;

    _playCounted = true;
    api.addPlay(scene.id).catchError((Object e) {
      debugPrint('sceneAddPlay failed: $e');
    });
  }

  Future<void> _flush() async {
    final scene = _scene;
    if (scene == null) return;
    final resume = _frozenResume ?? resumeTimeFor(_position);
    final watched = _unsavedWatched;
    if (watched <= 0 && resume == _lastSavedResume) return;

    // Snapshot before the await: the session may change meanwhile.
    _unsavedWatched = 0;
    _lastSavedResume = resume;
    // Known at once, so a scene reopened right away starts from here even
    // while the save is still on its way.
    onResumeSaved?.call(scene.id, resume);
    try {
      await api.saveActivity(scene.id, resumeTime: resume, playDuration: watched);
    } catch (e) {
      debugPrint('sceneSaveActivity failed: $e');
      if (identical(_scene, scene)) {
        // Retry with the next save.
        _unsavedWatched += watched;
        _lastSavedResume = null;
      }
    }
  }
}
