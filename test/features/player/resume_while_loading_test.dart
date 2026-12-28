import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/scene_details.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/cast/cast_media.dart';
import 'package:stash_app_mobile/features/cast/cast_providers.dart';
import 'package:stash_app_mobile/features/cast/cast_service.dart';
import 'package:stash_app_mobile/features/player/player_providers.dart';

import '../fake_player.dart';
import 'part_fakes.dart';

/// Opens like media_kit: reports position 0 first, and is done only later
/// ([finishOpening]).
class _SlowPlayer extends FakePlayer {
  Completer<void> _opened = Completer();

  @override
  Future<void> open(Playable playable, {bool play = true}) async {
    _opened = Completer();
    await super.open(playable, play: play);
    await seek(Duration.zero);
    seeks.removeLast();
    await _opened.future;
  }

  Future<void> finishOpening() async {
    _opened.complete();
    await pumpEventQueue();
  }

  /// Playback reaches [seconds].
  Future<void> reach(int seconds) async {
    await seek(Duration(seconds: seconds));
    await pumpEventQueue();
  }
}

class _Repo implements StashRepository {
  final saved = <(String, double)>[];

  @override
  Future<void> saveActivity(String sceneId, {required double resumeTime, required double playDuration}) async =>
      saved.add((sceneId, resumeTime));

  @override
  Future<SceneDetails> findSceneDetails(String sceneId) =>
      sceneId == 'slow' ? Completer<SceneDetails>().future : Future.value(const SceneDetails());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Tv extends FakeCast {
  final connections = StreamController<CastConnection?>.broadcast();
  final positions = StreamController<CastPlayback>.broadcast();
  final starts = <Duration>[];

  @override
  Stream<CastConnection?> get connection => connections.stream;
  @override
  Stream<CastPlayback> get playback => positions.stream;
  @override
  Future<void> load(CastMedia media) async => starts.add(media.start);
}

Scene _scene(String id, double resume) =>
    Scene(id: id, title: id, streamUrl: 'http://s/$id', duration: 3600, resumeTime: resume);

/// The saved resume position survives everything that happens before a file
/// is open.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _SlowPlayer player;
  late _Repo repo;
  late _Tv tv;
  late ProviderContainer container;

  Future<NowPlayingNotifier> setUpPlayer({String? preferredStream}) async {
    SharedPreferences.setMockInitialValues({'url': 'http://s', 'preferred_stream': ?preferredStream});
    player = _SlowPlayer();
    repo = _Repo();
    tv = _Tv();
    container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      playerProvider.overrideWithValue(player),
      stashRepositoryProvider.overrideWithValue(repo),
      castServiceProvider.overrideWithValue(tv),
    ]);
    addTearDown(container.dispose);
    container.listen(nowPlayingProvider, (_, _) {});
    container.read(miniplayerHeightProvider).value = 800;
    return container.read(nowPlayingProvider.notifier);
  }

  test('closing before the video is open', () async {
    final notifier = await setUpPlayer();
    notifier.play(_scene('a', 600));
    await pumpEventQueue();
    notifier.close();
    await pumpEventQueue();
    expect(repo.saved, isEmpty);
  });

  test('closing a video that never loads', () async {
    final notifier = await setUpPlayer();
    notifier.play(_scene('a', 600));
    await player.finishOpening();
    await player.reach(0);
    notifier.close();
    await pumpEventQueue();
    expect(repo.saved, isEmpty);
  });

  test('once it plays, positions count again, also back at the start', () async {
    final notifier = await setUpPlayer();
    notifier.play(_scene('a', 600));
    await pumpEventQueue();
    await player.finishOpening();
    await player.reach(601);
    await player.reach(0);
    notifier.close();
    await pumpEventQueue();
    expect(repo.saved, [('a', 0.0)]);
  });

  test("the previous video's position while the next one's streams load", () async {
    final notifier = await setUpPlayer(preferredStream: 'HLS 720p');
    notifier.play(_scene('a', 0));
    await pumpEventQueue();
    await player.finishOpening();
    await player.reach(42);
    notifier.play(_scene('slow', 600));
    await player.reach(43);
    notifier.close();
    await pumpEventQueue();
    expect(repo.saved.where((s) => s.$1 == 'slow'), isEmpty);
  });

  test('closing right after switching the quality keeps the position', () async {
    final notifier = await setUpPlayer();
    notifier.play(_scene('a', 0));
    await player.finishOpening();
    await player.reach(300);
    unawaited(notifier.selectStream(const SceneStream(url: 'http://s/hls', label: 'HLS 720p')));
    await pumpEventQueue();
    // Switched again while loading: still from the same place.
    unawaited(notifier.selectStream(const SceneStream(url: 'http://s/hls2', label: 'HLS 480p')));
    await pumpEventQueue();
    expect(player.openedStarts.skip(1), everyElement(const Duration(seconds: 300)));
    notifier.close();
    await pumpEventQueue();
    expect(repo.saved.last, ('a', 300.0));
  });

  test('back to a video left before it was open starts at its position', () async {
    final notifier = await setUpPlayer();
    notifier.play(_scene('a', 600));
    await pumpEventQueue();
    container.read(miniplayerHeightProvider).value = 800;
    notifier.play(_scene('b', 0));
    expect(notifier.goBack(), isTrue);
    await pumpEventQueue();
    expect(player.openedStarts.last, const Duration(seconds: 600));
    expect(repo.saved, isEmpty);
  });

  test('handing over to the TV before the video is open', () async {
    final notifier = await setUpPlayer();
    container.listen(isCastingProvider, (_, _) {});
    notifier.play(_scene('a', 600));
    await pumpEventQueue();
    tv.connections.add(const CastConnection(deviceName: 'TV'));
    await pumpEventQueue();
    expect(tv.starts, [const Duration(seconds: 600)]);
    // The local file opening late changes nothing; the TV's position counts.
    await player.finishOpening();
    tv.positions.add(const CastPlayback(playing: true, position: Duration(seconds: 620)));
    await pumpEventQueue();
    notifier.close();
    await pumpEventQueue();
    expect(repo.saved, [('a', 620.0)]);
  });
}
