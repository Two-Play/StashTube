import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../core/config/server_config.dart';
import '../../data/models/scene.dart';
import '../../data/models/scene_details.dart';
import '../../data/providers.dart';
import '../../data/repositories/stash_repository.dart';
import '../../data/repositories/stash_session.dart';
import '../cast/cast_media.dart';
import '../cast/cast_providers.dart';
import '../cast/cast_service.dart';
import '../pip/pip.dart' show playbackModesProvider;
import 'captions.dart';
import 'marker_reel.dart';
import 'playback_tracker.dart';
import 'skip_segments.dart';
import 'sliding_panel.dart';
import 'video_zoom.dart';

const double kMiniPlayerHeight = 64;

/// One player for the whole app, so playback survives expanding/collapsing
/// the miniplayer and navigating between tabs.
final playerProvider = Provider<Player>((ref) {
  final player = Player();
  ref.onDispose(player.dispose);
  return player;
});

final videoControllerProvider = Provider<VideoController>(
  (ref) => VideoController(ref.watch(playerProvider)),
);

final miniplayerControllerProvider = Provider<SlidingPanelController>((ref) => SlidingPanelController());

/// Current miniplayer height in pixels; drives the bottom navigation bar.
final miniplayerHeightProvider = Provider<ValueNotifier<double>>((ref) {
  final notifier = ValueNotifier<double>(kMiniPlayerHeight);
  ref.onDispose(notifier.dispose);
  return notifier;
});

/// Resume positions saved during this app session, by scene id. Lists use
/// them so progress bars are current without refetching.
class ResumeTimesNotifier extends Notifier<Map<String, double>> {
  String? _serverId;

  @override
  Map<String, double> build() {
    _serverId = ref.watch(activeServerIdProvider); // scene ids are per server
    return const {};
  }

  /// Ignored once the app is torn down, and for a [serverId] that is no
  /// longer the list's server: a save can finish after either.
  void set(String sceneId, double resumeTime, {String? serverId}) {
    if (!ref.mounted || (serverId != null && serverId != _serverId)) return;
    state = {...state, sceneId: resumeTime};
  }
}

final resumeTimesProvider = NotifierProvider<ResumeTimesNotifier, Map<String, double>>(ResumeTimesNotifier.new);

/// Resume position of [scene], preferring what was saved in this session.
double effectiveResumeTime(WidgetRef ref, Scene scene) =>
    ref.watch(resumeTimesProvider.select((m) => m[scene.id])) ?? scene.resumeTime;

/// Connects the player's streams to a [PlaybackTracker] (resume + play count).
final playbackTrackerProvider = Provider<PlaybackTracker>((ref) {
  final player = ref.watch(playerProvider);
  // The last save runs while this provider is disposed, when `ref` can't be
  // used any more: everything it needs is read here.
  final serverId = ref.watch(activeServerIdProvider);
  final resumeTimes = ref.read(resumeTimesProvider.notifier);
  var disposing = false;
  final tracker = PlaybackTracker(
    api: ref.watch(stashRepositoryProvider),
    onResumeSaved: (id, time) {
      void update() => resumeTimes.set(id, time, serverId: serverId);
      // A provider can't be changed from within `onDispose`.
      disposing ? scheduleMicrotask(update) : update();
    },
  );
  // While casting, the TV plays and the local player only waits (paused):
  // the tracker then follows the cast device instead.
  bool casting() => ref.read(isCastingProvider);
  final subscriptions = [
    player.stream.position.listen((position) {
      if (!casting()) tracker.onPosition(position);
    }),
    player.stream.playing.listen((playing) {
      if (!casting()) tracker.onPlaying(playing);
    }),
    player.stream.duration.listen(tracker.onDuration),
  ];
  ref.listen(castPlaybackProvider, (_, next) {
    final playback = next.value;
    if (playback == null || !casting()) return;
    tracker.onPlaying(playback.playing);
    tracker.onPosition(playback.position);
  });
  // Handing over in either direction ends a stretch of watching: save it.
  ref.listen(isCastingProvider, (_, _) => tracker.onPlaying(false));
  // Save progress when the app is backgrounded or closed.
  final lifecycle = AppLifecycleListener(onHide: tracker.flush, onDetach: tracker.flush);

  ref.onDispose(() {
    for (final s in subscriptions) {
      s.cancel();
    }
    lifecycle.dispose();
    disposing = true;
    unawaited(tracker.stop());
  });
  return tracker;
});

/// Stream label (e.g. "HLS 720p") to use when available, see
/// [pickPreferredStream]; null = direct file.
class PreferredStreamNotifier extends Notifier<String?> {
  static const _key = 'preferred_stream';

  @override
  String? build() => ref.watch(sharedPreferencesProvider).getString(_key);

  Future<void> set(String? label) async {
    state = label;
    final prefs = ref.read(sharedPreferencesProvider);
    if (label == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, label);
    }
  }
}

final preferredStreamProvider = NotifierProvider<PreferredStreamNotifier, String?>(PreferredStreamNotifier.new);

/// The transcode currently playing; null while playing the direct file.
class CurrentStreamNotifier extends Notifier<SceneStream?> {
  @override
  SceneStream? build() => null;

  void set(SceneStream? stream) => state = stream;
}

final currentStreamProvider = NotifierProvider<CurrentStreamNotifier, SceneStream?>(CurrentStreamNotifier.new);

/// True while the miniplayer slides away after tapping close.
class PlayerClosingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool closing) => state = closing;
}

final playerClosingProvider = NotifierProvider<PlayerClosingNotifier, bool>(PlayerClosingNotifier.new);

/// Scenes played one after another (watch later, a group), with the one
/// currently playing.
class PlayQueue {
  const PlayQueue({required this.title, required this.scenes, this.index = 0});

  final String title;
  final List<Scene> scenes;
  final int index;

  bool get hasNext => index + 1 < scenes.length;

  bool get hasPrevious => index > 0;

  PlayQueue at(int index) => PlayQueue(title: title, scenes: scenes, index: index);
}

class PlayQueueNotifier extends Notifier<PlayQueue?> {
  @override
  PlayQueue? build() {
    ref.watch(activeServerIdProvider);
    return null;
  }

  void set(PlayQueue? queue) => state = queue;
}

final playQueueProvider = NotifierProvider<PlayQueueNotifier, PlayQueue?>(PlayQueueNotifier.new);

/// A scene left in the open player, and where.
typedef PlayerHistoryEntry = ({Scene scene, double at});

/// The scenes left in the open player, like a browser's history: [back]
/// (newest last) and, after going back, [forward] (next one last).
class PlayerHistory {
  const PlayerHistory({this.back = const [], this.forward = const []});

  final List<PlayerHistoryEntry> back;
  final List<PlayerHistoryEntry> forward;

  bool get canGoBack => back.isNotEmpty;
  bool get canGoForward => forward.isNotEmpty;
  bool get isEmpty => back.isEmpty && forward.isEmpty;
}

/// See [PlayerHistory]; [NowPlayingNotifier.goBack]/[NowPlayingNotifier.goForward]
/// move through it.
class PlayerHistoryNotifier extends Notifier<PlayerHistory> {
  /// Enough to retrace a browsing session, not a whole evening.
  static const limit = 20;

  @override
  PlayerHistory build() => const PlayerHistory();

  static List<PlayerHistoryEntry> _add(List<PlayerHistoryEntry> list, PlayerHistoryEntry entry) {
    final kept = [for (final e in list) if (e.scene.id != entry.scene.id) e, entry];
    return kept.length > limit ? kept.sublist(kept.length - limit) : kept;
  }

  /// A new scene was picked: [left] goes back, the way forward is gone.
  void push(PlayerHistoryEntry left) => state = PlayerHistory(back: _add(state.back, left));

  /// The scene to go back to; [current] becomes the way forward.
  PlayerHistoryEntry? back(PlayerHistoryEntry current) {
    if (!state.canGoBack) return null;
    final target = state.back.last;
    state = PlayerHistory(back: state.back.sublist(0, state.back.length - 1), forward: _add(state.forward, current));
    return target;
  }

  /// The scene to go forward to; [current] goes back again.
  PlayerHistoryEntry? forward(PlayerHistoryEntry current) {
    if (!state.canGoForward) return null;
    final target = state.forward.last;
    state = PlayerHistory(back: _add(state.back, current), forward: state.forward.sublist(0, state.forward.length - 1));
    return target;
  }

  void clear() {
    if (!state.isEmpty) state = const PlayerHistory();
  }

  /// Shows edited scenes as they are now.
  void replace(Map<String, Scene> scenes) {
    PlayerHistoryEntry now(PlayerHistoryEntry e) => (scene: scenes[e.scene.id] ?? e.scene, at: e.at);
    state = PlayerHistory(back: state.back.map(now).toList(), forward: state.forward.map(now).toList());
  }

  /// Drops deleted scenes.
  void remove(Set<String> sceneIds) {
    bool keep(PlayerHistoryEntry e) => !sceneIds.contains(e.scene.id);
    state = PlayerHistory(back: state.back.where(keep).toList(), forward: state.forward.where(keep).toList());
  }
}

final playerHistoryProvider = NotifierProvider<PlayerHistoryNotifier, PlayerHistory>(PlayerHistoryNotifier.new);

/// Emits true when the current media played to the end.
final playerCompletedProvider = StreamProvider<bool>((ref) => ref.watch(playerProvider).stream.completed);

/// A playback failure of the main player: mpv's message and the last
/// position that played before it, if any (to retry from there).
class PlaybackError {
  const PlaybackError(this.message, {this.position});

  final String message;
  final Duration? position;
}

/// The current playback error of the main player, or null (WATCH-1).
///
/// mpv also reports errors it recovers from (a broken frame), so an error
/// only counts once playback hasn't moved on for [confirmDelay]; playback
/// moving forward afterwards clears it again, and so does opening a file
/// (another scene, quality or [retry]). Watches the player only while a
/// scene is open, so the native player isn't created just for this.
class PlaybackErrorNotifier extends Notifier<PlaybackError?> {
  static const confirmDelay = Duration(seconds: 2);

  /// Last position that played since the current file was opened.
  Duration? _played;
  Duration? _pendingFrom;
  Timer? _confirm;

  @override
  PlaybackError? build() {
    _reset();
    _played = null;
    final sceneId = ref.watch(nowPlayingProvider.select((s) => s?.id));
    if (sceneId == null) return null;
    final player = ref.watch(playerProvider);
    final subscriptions = [
      player.stream.error.listen(_onError),
      player.stream.position.listen(_onPosition),
      // A file is opening (quality switch, retry).
      player.stream.playlist.listen((_) => clear()),
    ];
    ref.onDispose(() {
      _confirm?.cancel();
      for (final s in subscriptions) {
        s.cancel();
      }
    });
    return null;
  }

  void _onError(String message) {
    // While casting the local player only waits; the TV plays.
    if (ref.read(isCastingProvider) || _confirm != null) return;
    final from = _played;
    _pendingFrom = from ?? Duration.zero;
    _confirm = Timer(confirmDelay, () {
      _confirm = null;
      if (!ref.mounted || _pendingFrom == null) return;
      _pendingFrom = null;
      state = PlaybackError(message, position: from);
    });
  }

  void _onPosition(Duration position) {
    final from = _pendingFrom ?? state?.position ?? (state != null ? Duration.zero : null);
    if (from != null && position > from + const Duration(seconds: 1)) {
      // Playback went on: the error didn't stop it.
      _reset();
      if (state != null) state = null;
    }
    if (position > Duration.zero) _played = position;
  }

  void _reset() {
    _confirm?.cancel();
    _confirm = null;
    _pendingFrom = null;
  }

  /// Opens the scene again from where it stopped, or where it was opened
  /// if it never played.
  void retry() {
    final start = state?.position;
    clear();
    ref.read(nowPlayingProvider.notifier).reopen(start);
  }

  /// A new file is opening: forget the old one's error and position.
  void clear() {
    _reset();
    _played = null;
    if (state != null) state = null;
  }
}

final playbackErrorProvider =
    NotifierProvider<PlaybackErrorNotifier, PlaybackError?>(PlaybackErrorNotifier.new);

/// The scene in the player, or null when the player is closed.
class NowPlayingNotifier extends Notifier<Scene?> {
  /// Last position reported by the cast device, to continue locally after
  /// disconnecting.
  Duration _lastCastPosition = Duration.zero;

  /// Where the current file was opened, to retry from there when it failed
  /// before playing.
  Duration _openedAt = Duration.zero;

  /// Counts the seeks asked for here (not by dragging the bar): whoever
  /// predicts the position (`backgroundPlaybackProvider`) notices them.
  int seekCount() => _seeks;
  int _seeks = 0;

  /// Whether the cast device last reported the scene's end.
  bool _castCompleted = false;

  @override
  Scene? build() {
    ref.onDispose(_endBufferWait);
    // Switching servers: the scene belongs to the old server.
    ref.listen(activeServerIdProvider, (previous, next) {
      if (previous != next && state != null) close();
    });
    ref.listen(castPlaybackProvider, (_, next) {
      final playback = next.value;
      final completed = playback?.completed ?? false;
      // The TV may report nothing or an idle player after the end: only
      // playing on, or a position further back, means that the user went
      // back into the scene.
      final wentBack =
          playback != null &&
          (playback.playing ||
              playback.loading ||
              (playback.position > Duration.zero &&
                  playback.position < _lastCastPosition - const Duration(seconds: 2)));
      if (completed != _castCompleted && (completed || wentBack)) {
        _castCompleted = completed;
        if (state != null && ref.read(isCastingProvider) && !ref.read(playbackTrackerProvider).isOpening) {
          _onCompleted(completed);
        }
      }
      final position = next.value?.position;
      if (position != null && position > Duration.zero && ref.read(isCastingProvider)) {
        _lastCastPosition = position;
        // Here, as this listener is alive with or without the controls.
        ref.read(markerReelProvider.notifier).onPosition(position);
        ref.read(skipSegmentProvider.notifier).onPosition(position);
      }
    });
    ref.listen(isCastingProvider, (wasCasting, casting) {
      final scene = state;
      if (scene == null) return;
      final player = ref.read(playerProvider);
      if (casting && wasCasting != true) {
        // Hand the current scene over to the cast device.
        player.pause();
        final position = _localPosition;
        ref.read(markerReelProvider.notifier).expect(position);
        unawaited(_castScene(scene, position));
      } else if (!casting && wasCasting == true) {
        // Continue locally where the cast device was (paused).
        ref.read(markerReelProvider.notifier).expect(_lastCastPosition);
        // The local file has been open all along, also if casting failed.
        final tracker = ref.read(playbackTrackerProvider);
        tracker.opened(tracker.opening());
        player.seek(_lastCastPosition);
      }
    });
    return null;
  }

  /// Listens for "playback finished" only once a queue exists, so the native
  /// player isn't created just to watch for it.
  ProviderSubscription<AsyncValue<bool>>? _autoplay;

  /// Plays [scenes] in order, starting at [start] (9.3, 9.4); the next one
  /// starts automatically when a scene ends.
  void playQueue(List<Scene> scenes, {required String title, int start = 0}) {
    if (scenes.isEmpty) return;
    _autoplay ??= ref.listen(playerCompletedProvider, (_, next) {
      // While casting, the TV's end counts, not the waiting local file's.
      if (next.value case final completed? when !ref.read(isCastingProvider)) _onCompleted(completed);
    });
    final queue = PlayQueue(title: title, scenes: scenes, index: start.clamp(0, scenes.length - 1));
    ref.read(playQueueProvider.notifier).set(queue);
    play(queue.scenes[queue.index], remember: false);
  }

  /// The scene [completed], here or on the TV: the queue's next one follows
  /// after a countdown, unless the user goes back into the scene meanwhile
  /// (then it is no longer completed).
  void _onCompleted(bool completed) {
    final countdown = ref.read(autoplayCountdownProvider.notifier);
    if (!completed) return countdown.cancel();
    final queue = ref.read(playQueueProvider);
    if (queue == null || !queue.hasNext) return;
    // A marker reel ending with the file is not the scene's end.
    if (ref.read(markerReelProvider.notifier).holdsCompletion()) return;
    countdown.start(queue.scenes[queue.index + 1]);
  }

  /// Next scene of the queue, if any.
  void playNext() {
    final queue = ref.read(playQueueProvider);
    if (queue == null || !queue.hasNext) return;
    ref.read(playQueueProvider.notifier).set(queue.at(queue.index + 1));
    play(queue.scenes[queue.index + 1], remember: false);
  }

  /// How far into a scene "previous" restarts it instead of going back.
  static const restartThreshold = Duration(seconds: 3);

  /// Back in the queue like a media player: restarts the scene once more
  /// than [restartThreshold] has played (or at the queue's start), else
  /// plays the previous scene.
  void playPrevious() {
    if (state == null) return;
    final queue = ref.read(playQueueProvider);
    if (queue == null || !queue.hasPrevious || currentPosition() > restartThreshold) {
      seekTo(0);
      return;
    }
    ref.read(playQueueProvider.notifier).set(queue.at(queue.index - 1));
    play(queue.scenes[queue.index - 1], remember: false);
  }

  /// Plays [scene]. Inside the active queue this moves the queue position;
  /// any other scene ends the queue.
  /// Plays [scene], from [at] seconds if given (e.g. a marker), else from
  /// its resume position.
  ///
  /// Picked in the open player ("Up next", a channel opened from it), the
  /// scene it replaces goes into [playerHistoryProvider] unless [remember]
  /// is false (queue moves, going back or forward).
  void play(Scene scene, {double? at, bool remember = true}) {
    final url = scene.streamUrl;
    if (url == null) return;

    final here = _here;
    if (remember && here != null && here.scene.id != scene.id && _isOpen) {
      ref.read(playerHistoryProvider.notifier).push(here);
    }

    final queue = ref.read(playQueueProvider);
    if (queue != null) {
      final i = queue.scenes.indexWhere((s) => s.id == scene.id);
      ref.read(playQueueProvider.notifier).set(i < 0 ? null : queue.at(i));
    }

    ref.read(autoplayCountdownProvider.notifier).cancel();
    if (state == null) ref.read(miniplayerHeightProvider).value = kMiniPlayerHeight;
    ref.read(playerClosingProvider.notifier).set(false);
    if (state?.id != scene.id) {
      // A zoom belongs to its video; mpv would keep it for the next file.
      ref.read(videoZoomProvider.notifier).resetZoom();
      ref.read(markerReelProvider.notifier).clear();
      ref.read(skipSegmentProvider.notifier).start(scene.id, chosen: at != null);
      // Prefer the position saved in this session over the (possibly stale) list data.
      final resume = at ?? ref.read(resumeTimesProvider)[scene.id] ?? scene.resumeTime;
      unawaited(ref.read(playbackTrackerProvider).start(scene.copyWith(resumeTime: resume)));
      ref.read(currentStreamProvider.notifier).set(null);
      ref.read(activeCaptionProvider.notifier).set(null);
      _restoreCaption(scene);
      final start = Duration(milliseconds: (resume * 1000).round());
      // The previous video may go on while the stream list loads.
      ref.read(playbackTrackerProvider).opening();
      _openedAt = start;
      unawaited(_openPreferredStream(scene, url, start));
      if (ref.read(isCastingProvider)) unawaited(_castScene(scene, start));
    } else if (at != null) {
      seekTo(at);
    }
    state = scene;
    // On first play the miniplayer is only mounted in the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => expand());
  }

  Future<SceneCaption?>? _pendingCaption;
  StreamSubscription<Duration>? _captionWatch;

  /// Switches the subtitles on again for [scene] if the user's last pick has
  /// a file in their language: as soon as the file is loaded (mpv can only
  /// add subtitles to a loaded file), and only if this scene still plays.
  void _restoreCaption(Scene scene) {
    final language = ref.read(preferredCaptionProvider);
    if (language == null) {
      _pendingCaption = null;
      return;
    }
    _pendingCaption = () async {
      final details = ref.listen(sceneDetailsProvider(scene.id).future, (_, _) {});
      try {
        final captions = (await details.read()).captions;
        if (state?.id != scene.id) return null;
        return captions.where((c) => c.languageCode == language).firstOrNull;
      } catch (_) {
        return null; // subtitles are optional
      } finally {
        details.close();
      }
    }();
    _watchCaptions();
  }

  /// Shows the [_pendingCaption] once the file that opens is loaded.
  void _watchCaptions() {
    if (_captionWatch != null) return;
    _captionWatch = ref.read(playerProvider).stream.duration.listen((duration) async {
      final pending = _pendingCaption;
      if (duration <= Duration.zero || pending == null) return;
      _pendingCaption = null;
      final caption = await pending;
      if (caption != null && ref.mounted && state != null) await _showCaption(caption);
    });
    ref.onDispose(() => _captionWatch?.cancel());
  }

  Future<void> _showCaption(SceneCaption? caption) async {
    await ref.read(playerProvider).setSubtitleTrack(
          caption == null
              ? SubtitleTrack.no()
              : SubtitleTrack.uri(caption.url, language: caption.languageCode, title: caption.type),
        );
    if (ref.mounted) ref.read(activeCaptionProvider.notifier).set(caption);
  }

  /// Switches the subtitles of the current scene ([caption] null: off) and
  /// remembers the language for the next scenes.
  Future<void> selectCaption(SceneCaption? caption) async {
    if (state == null) return;
    _pendingCaption = null;
    await _showCaption(caption);
    if (ref.mounted) await ref.read(preferredCaptionProvider.notifier).set(caption?.languageCode);
  }

  /// Opens the user's preferred transcode if this scene offers it, else the
  /// direct file. Only waits for the stream list when a preference is set.
  Future<void> _openPreferredStream(Scene scene, String directUrl, Duration start) async {
    SceneStream? stream;
    final preferred = ref.read(preferredStreamProvider);
    if (preferred != null) {
      final details = ref.listen(sceneDetailsProvider(scene.id).future, (_, _) {});
      try {
        stream = pickPreferredStream((await details.read()).streams, preferred);
      } catch (_) {
        // Fall back to the direct file.
      } finally {
        details.close();
      }
      if (state?.id != scene.id) return; // another scene was picked meanwhile
    }
    // While casting, prepare the scene locally but play it on the cast device.
    _open(stream?.url ?? directUrl, start, play: !ref.read(isCastingProvider));
    ref.read(currentStreamProvider.notifier).set(stream);
  }

  /// Plays [scene] on the connected cast device from [start].
  Future<void> _castScene(Scene scene, Duration start) async {
    // Until the device reports its own: not the position of an earlier scene.
    _lastCastPosition = start;
    final tracker = ref.read(playbackTrackerProvider);
    final opening = tracker.opening();
    final details = ref.listen(sceneDetailsProvider(scene.id).future, (_, _) {});
    try {
      final media = castMediaFor(
        scene,
        await details.read().catchError((Object _) => const SceneDetails()),
        server: ref.read(serverConfigProvider),
        start: start,
        kind: ref.read(castConnectionProvider).value?.kind ?? CastKind.googleCast,
      );
      if (state?.id != scene.id) return;
      final service = ref.read(castServiceProvider);
      await service.load(media);
      // Closed while the TV was loading it.
      if (ref.mounted && state == null) return await service.stop();
      tracker.opened(opening);
      if (ref.mounted && state?.id == scene.id) ref.read(skipSegmentProvider.notifier).opened();
    } catch (e) {
      debugPrint('Casting failed: $e');
      if (ref.mounted) {
        ref.read(castFailureProvider.notifier).report(e, ref.read(castConnectionProvider).value?.deviceName);
      }
    } finally {
      details.close();
    }
  }

  /// Switches the quality of the current scene, keeping the position, and
  /// remembers the choice for future scenes.
  Future<void> selectStream(SceneStream stream) async {
    if (state == null) return;
    _open(stream.url, _localPosition, play: !ref.read(isCastingProvider));
    ref.read(currentStreamProvider.notifier).set(stream.isDirect ? null : stream);
    await ref.read(preferredStreamProvider.notifier).set(stream.isDirect ? null : stream.label);
  }

  /// Opens the current scene's stream again from [start], else from where
  /// it was opened, e.g. after a playback error ([PlaybackErrorNotifier.retry]).
  void reopen([Duration? start]) {
    final scene = state;
    if (scene == null) return;
    final url = ref.read(currentStreamProvider)?.url ?? scene.streamUrl;
    if (url == null) return;
    _open(url, start ?? _openedAt, play: !ref.read(isCastingProvider));
  }

  /// Where the local player is; while a file opens, where that starts (the
  /// player itself reports 0 then).
  Duration get _localPosition {
    final tracker = ref.read(playbackTrackerProvider);
    final position = ref.read(playerProvider).state.position;
    return tracker.isOpening || position == Duration.zero
        ? Duration(milliseconds: (tracker.position * 1000).round())
        : position;
  }

  /// Where playback is: on the cast device while casting, else in the
  /// local player.
  Duration currentPosition() =>
      ref.read(isCastingProvider) ? _lastCastPosition : ref.read(playerProvider).state.position;

  /// Seeks the video that plays: on the cast device while casting.
  void seekTo(double seconds) {
    _seeks++;
    final target = Duration(milliseconds: (seconds * 1000).round());
    if (ref.read(isCastingProvider)) {
      unawaited(ref.read(castServiceProvider).seek(target));
    } else {
      ref.read(playerProvider).seek(target);
    }
  }

  void _open(String url, Duration start, {bool play = true}) {
    _openedAt = start;
    // The same scene in another quality, or once more: mpv drops an added
    // subtitle file with the old video.
    if (ref.read(activeCaptionProvider) case final caption?) {
      _pendingCaption = Future.value(caption);
      _watchCaptions();
    }
    ref.read(markerReelProvider.notifier).expect(start);
    // While casting, only once the TV has the file (_castScene).
    if (!ref.read(isCastingProvider)) ref.read(skipSegmentProvider.notifier).opened();
    final player = ref.read(playerProvider);
    final buffering = play && ref.read(playbackModesProvider).fullBuffer;
    _endBufferWait();
    final platform = player.platform;
    if (platform is NativePlayer) {
      // Room for a whole video, else mpv stops reading ahead at its default.
      unawaited(platform.setProperty('demuxer-max-bytes', buffering ? '$_fullBufferBytes' : '$_defaultBufferBytes'));
      unawaited(platform.setProperty('demuxer-readahead-secs', buffering ? '86400' : '1'));
    }
    final opened = player.open(
      Media(
        url,
        httpHeaders: ref.read(authHeadersProvider).forUrl(url),
        start: start > Duration.zero ? start : null,
      ),
      play: play && !buffering,
    );
    // While casting, the tracker follows the TV (_castScene).
    if (!ref.read(isCastingProvider)) {
      final tracker = ref.read(playbackTrackerProvider);
      final opening = tracker.opening();
      unawaited(opened.then((_) => tracker.opened(opening)));
    }
    if (buffering) _playWhenBuffered(player);
  }

  static const _defaultBufferBytes = 32 * 1024 * 1024;
  static const _fullBufferBytes = 1024 * 1024 * 1024;
  StreamSubscription<Duration>? _bufferWait;

  /// Watches for mpv having stopped reading ahead before the end.
  Timer? _bufferFull;

  /// Starts [player] once everything is buffered (the playback setting
  /// "buffer fully"); the play button starts it earlier.
  void _playWhenBuffered(Player player) {
    void start() {
      _endBufferWait();
      if (ref.mounted && !ref.read(isCastingProvider)) unawaited(player.play());
    }

    bool done(Duration buffer) {
      final total = player.state.duration;
      return total > Duration.zero && buffer >= total - const Duration(seconds: 1);
    }

    _bufferWait = player.stream.buffer.listen((buffer) {
      if (done(buffer)) start();
    });
    // A video larger than the buffer never gets there: mpv stops reading
    // once it is full.
    final platform = player.platform;
    if (platform is NativePlayer) {
      var buffered = Duration.zero;
      _bufferFull = Timer.periodic(const Duration(seconds: 2), (timer) async {
        final now = player.state.buffer;
        final still = now > Duration.zero && now == buffered;
        buffered = now;
        if (!still) return;
        final idle = await platform.getProperty('demuxer-cache-idle');
        if (idle == 'yes' && timer.isActive) start();
      });
    }
    // The play button ends the wait.
    late final StreamSubscription<bool> playing;
    playing = player.stream.playing.listen((on) {
      if (!on) return;
      _endBufferWait();
      playing.cancel();
    });
  }

  void _endBufferWait() {
    _bufferWait?.cancel();
    _bufferWait = null;
    _bufferFull?.cancel();
    _bufferFull = null;
  }

  /// Whether the panel is open, not just the mini bar.
  bool get _isOpen => ref.read(miniplayerHeightProvider).value > kMiniPlayerHeight;

  /// The current scene and position, for the history.
  PlayerHistoryEntry? get _here {
    final scene = state;
    if (scene == null) return null;
    // A reel's position isn't where the user was watching.
    final kept = ref.read(playbackTrackerProvider).frozenResume;
    final here = ref.read(isCastingProvider) ? _lastCastPosition : _localPosition;
    return (scene: scene, at: kept ?? here.inMilliseconds / 1000);
  }

  /// Back to the scene left last in the open player, where it was; false
  /// when there is none.
  bool goBack() {
    if (!ref.read(playerHistoryProvider).canGoBack) return false;
    final here = _here;
    final entry = here == null ? null : ref.read(playerHistoryProvider.notifier).back(here);
    if (entry == null) return false;
    play(entry.scene, at: entry.at, remember: false);
    return true;
  }

  /// Forward again after [goBack]; false when there is nothing.
  bool goForward() {
    if (!ref.read(playerHistoryProvider).canGoForward) return false;
    final here = _here;
    final entry = here == null ? null : ref.read(playerHistoryProvider.notifier).forward(here);
    if (entry == null) return false;
    play(entry.scene, at: entry.at, remember: false);
    return true;
  }

  void expand() => ref.read(miniplayerControllerProvider).expand();

  void collapse() => ref.read(miniplayerControllerProvider).collapse();

  /// Shows edited metadata for the playing scene without reopening it.
  void replaceScene(Scene scene) {
    if (state?.id == scene.id) state = scene;
  }

  /// Loads those of [ids] again that the player holds (playing, in the queue
  /// or the history) after they changed on the server: editing them from
  /// here would otherwise start from the old tags and undo the change.
  Future<void> refreshScenes(Set<String> ids) async {
    final history = ref.read(playerHistoryProvider);
    final held = {
      ?state?.id,
      for (final s in ref.read(playQueueProvider)?.scenes ?? const <Scene>[]) s.id,
      for (final e in history.back) e.scene.id,
      for (final e in history.forward) e.scene.id,
    }.intersection(ids);
    if (held.isEmpty) return;
    final List<Scene> loaded;
    try {
      loaded = await ref.read(stashRepositoryProvider).findScenesByIds(held.toList());
    } on StashApiException catch (e) {
      debugPrint('Reloading the player\'s scenes failed: $e');
      return;
    }
    if (!ref.mounted) return;
    final byId = {for (final s in loaded) s.id: s};
    if (byId[state?.id] case final playing?) replaceScene(playing);
    // Read again: they may have moved on meanwhile.
    if (ref.read(playQueueProvider) case final queue?) {
      ref.read(playQueueProvider.notifier).set(
            PlayQueue(title: queue.title, scenes: [for (final s in queue.scenes) byId[s.id] ?? s], index: queue.index),
          );
    }
    ref.read(playerHistoryProvider.notifier).replace(byId);
  }

  /// Closes with an animation: pauses right away, the shell slides the
  /// miniplayer down and then calls [close].
  void dismiss() {
    if (state == null) return;
    ref.read(playerProvider).pause();
    if (ref.read(isCastingProvider)) _toTv((tv) => tv.pause());
    ref.read(playerClosingProvider.notifier).set(true);
  }

  /// Sends the cast device a command that may fail quietly: it can be gone.
  void _toTv(Future<void> Function(CastService service) command) => unawaited(
    command(ref.read(castServiceProvider)).catchError((Object e) => debugPrint('Cast command failed: $e')),
  );

  /// Deleted scenes leave the queue and the history at once; when the one
  /// playing is among them, the queue goes on with the scene that took its
  /// place (or the one before at the end), and without a queue the player
  /// closes.
  void forgetScenes(Set<String> ids) {
    ref.read(playerHistoryProvider.notifier).remove(ids);
    final current = state;
    final queue = ref.read(playQueueProvider);
    if (queue != null) {
      final left = [
        for (final s in queue.scenes)
          if (!ids.contains(s.id)) s,
      ];
      if (left.isEmpty) {
        ref.read(playQueueProvider.notifier).set(null);
      } else if (current != null && ids.contains(current.id)) {
        final before = queue.scenes.take(queue.index).where((s) => !ids.contains(s.id)).length;
        final next = before.clamp(0, left.length - 1);
        ref.read(playQueueProvider.notifier).set(PlayQueue(title: queue.title, scenes: left, index: next));
        play(left[next], remember: false);
        return;
      } else {
        final index = left.indexWhere((s) => s.id == current?.id);
        ref
            .read(playQueueProvider.notifier)
            .set(index < 0 ? null : PlayQueue(title: queue.title, scenes: left, index: index));
      }
    }
    if (current != null && ids.contains(current.id)) close();
  }

  void close() {
    ref.read(autoplayCountdownProvider.notifier).cancel();
    ref.read(playerClosingProvider.notifier).set(false);
    ref.read(playQueueProvider.notifier).set(null);
    ref.read(playerHistoryProvider.notifier).clear();
    _autoplay?.close();
    _autoplay = null;
    _endBufferWait();
    unawaited(ref.read(playbackTrackerProvider).stop());
    // The TV would play on, with nothing in the app to stop it.
    if (ref.read(isCastingProvider)) _toTv((tv) => tv.stop());
    ref.read(markerReelProvider.notifier).clear();
    ref.read(skipSegmentProvider.notifier).stop();
    ref.read(videoZoomProvider.notifier).reset();
    _pendingCaption = null;
    ref.read(activeCaptionProvider.notifier).set(null);
    ref.read(playerProvider).stop();
    state = null;
  }
}

final nowPlayingProvider = NotifierProvider<NowPlayingNotifier, Scene?>(NowPlayingNotifier.new);

/// The queue's next scene waiting to start after one ended: a short
/// countdown the user can cancel or skip.
typedef AutoplayCountdown = ({Scene next, int seconds});

class AutoplayCountdownNotifier extends Notifier<AutoplayCountdown?> {
  /// How long the next scene waits.
  static const delay = 5;

  Timer? _timer;

  @override
  AutoplayCountdown? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void start(Scene next) {
    _timer?.cancel();
    state = (next: next, seconds: delay);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final current = state;
      if (current == null) return;
      if (current.seconds <= 1) {
        skip();
      } else {
        state = (next: current.next, seconds: current.seconds - 1);
      }
    });
  }

  /// Plays the next scene now.
  void skip() {
    if (state == null) return;
    cancel();
    ref.read(nowPlayingProvider.notifier).playNext();
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    if (state != null) state = null;
  }
}

final autoplayCountdownProvider =
    NotifierProvider<AutoplayCountdownNotifier, AutoplayCountdown?>(AutoplayCountdownNotifier.new);
