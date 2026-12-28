import 'dart:async';

import 'package:media_kit/media_kit.dart';

/// Minimal stand-in for media_kit's native [Player] in widget tests.
class FakePlayer implements Player {
  FakePlayer({Duration duration = const Duration(seconds: 100), bool playing = false, Duration position = Duration.zero})
      : _state = PlayerState(duration: duration, playing: playing, position: position);

  PlayerState _state;
  final seeks = <Duration>[];
  final position = StreamController<Duration>.broadcast();
  final completed = StreamController<bool>.broadcast();
  final error = StreamController<String>.broadcast();
  final playing = StreamController<bool>.broadcast();
  final rate = StreamController<double>.broadcast();
  final duration = StreamController<Duration>.broadcast();
  final playlist = StreamController<Playlist>.broadcast();

  @override
  PlayerState get state => _state;

  @override
  PlayerStream get stream => PlayerStream(
        playlist.stream,
        playing.stream,
        completed.stream,
        position.stream,
        duration.stream,
        const Stream.empty(), // volume
        rate.stream,
        const Stream.empty(), // pitch
        const Stream.empty(), // buffering
        const Stream.empty(), // bufferingPercentage
        const Stream.empty(), // buffer
        const Stream.empty(), // playlistMode
        const Stream.empty(), // shuffle
        const Stream.empty(), // audioParams
        const Stream.empty(), // videoParams
        const Stream.empty(), // audioBitrate
        const Stream.empty(), // audioDevice
        const Stream.empty(), // audioDevices
        const Stream.empty(), // track
        const Stream.empty(), // tracks
        const Stream.empty(), // width
        const Stream.empty(), // height
        const Stream.empty(), // subtitle
        const Stream.empty(), // log
        error.stream,
      );

  /// What mpv reports by itself, without a seek.
  void report({Duration? position, bool? playing}) {
    _state = _state.copyWith(position: position, playing: playing);
    if (position != null) this.position.add(position);
    if (playing != null) this.playing.add(playing);
  }

  /// Like mpv right after a seek: the position stays where it was.
  bool lagging = false;

  @override
  Future<void> seek(Duration duration) async {
    seeks.add(duration);
    if (lagging) return;
    _state = _state.copyWith(position: duration);
    position.add(duration);
  }

  int playOrPauseCalls = 0;
  int pauseCalls = 0;

  /// Opened media with whether it started playing.
  final opened = <({String uri, bool play})>[];

  /// Start positions of the opened media.
  final openedStarts = <Duration?>[];

  @override
  Future<void> open(Playable playable, {bool play = true}) async {
    opened.add((uri: (playable as Media).uri, play: play));
    openedStarts.add(playable.start);
    playlist.add(Playlist([playable]));
    _state = _state.copyWith(playing: play);
  }

  int playCalls = 0;

  @override
  Future<void> play() async {
    playCalls++;
    _state = _state.copyWith(playing: true);
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    _state = _state.copyWith(playing: false);
  }

  @override
  Future<void> stop() async {}

  final volumes = <double>[];
  bool disposed = false;

  @override
  Future<void> setVolume(double volume) async => volumes.add(volume);

  @override
  Future<void> setPlaylistMode(PlaylistMode playlistMode) async {}

  @override
  Future<void> dispose() async => disposed = true;

  final subtitles = <SubtitleTrack>[];

  @override
  Future<void> setSubtitleTrack(SubtitleTrack track) async => subtitles.add(track);

  @override
  PlatformPlayer? get platform => null;

  final rates = <double>[];

  @override
  Future<void> setRate(double rate) async {
    rates.add(rate);
    _state = _state.copyWith(rate: rate);
  }

  @override
  Future<void> playOrPause() async => playOrPauseCalls++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
