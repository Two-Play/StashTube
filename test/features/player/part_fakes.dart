import 'package:stash_app_mobile/features/cast/cast_media.dart';
import 'package:stash_app_mobile/features/cast/cast_service.dart';
import 'package:stash_app_mobile/features/player/playback_tracker.dart';
import 'package:stash_app_mobile/features/settings/skip_settings.dart';

/// Records what is sent to the TV.
class FakeCast implements CastService {
  final seeks = <Duration>[];
  int pauses = 0;

  @override
  bool get isSupported => true;
  @override
  bool get supportsAirPlay => false;
  @override
  Future<void> showAirPlayPicker() async {}
  @override
  Stream<List<CastTarget>> get devices => Stream.value(const []);
  @override
  Stream<CastConnection?> get connection => const Stream.empty();
  @override
  Stream<CastPlayback> get playback => const Stream.empty();
  @override
  Future<void> connect(CastTarget target) async {}
  @override
  Future<void> disconnect() async {}
  @override
  Future<void> load(CastMedia media) async {}
  @override
  Future<void> play() async {}
  @override
  Future<void> pause() async => pauses++;
  @override
  Future<void> stop() async {}
  @override
  Future<void> seek(Duration position) async => seeks.add(position);
}

/// Records the saved resume positions.
class FakeActivity implements PlaybackActivityApi {
  final saves = <double>[];

  @override
  Future<void> saveActivity(String sceneId, {required double resumeTime, required double playDuration}) async =>
      saves.add(resumeTime);

  @override
  Future<void> addPlay(String sceneId) async {}
}

/// Fixed skip settings.
class FixedSkip extends SkipSettingsNotifier {
  FixedSkip(this.settings);

  final SkipSettings settings;

  @override
  SkipSettings build() => settings;
}
