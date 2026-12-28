import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/scene_details.dart';
import 'package:stash_app_mobile/data/providers.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/player/player_providers.dart';

import '../fake_player.dart';

class _Repo implements StashRepository {
  @override
  Future<void> saveActivity(String sceneId, {required double resumeTime, required double playDuration}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Subtitles added to a file go with it: another quality of the same scene
/// gets them again, another scene doesn't.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('subtitles come back after switching the quality', () async {
    SharedPreferences.setMockInitialValues({'url': 'http://s'});
    final player = FakePlayer();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      playerProvider.overrideWithValue(player),
      stashRepositoryProvider.overrideWithValue(_Repo()),
      sceneDetailsProvider.overrideWith((ref, id) async => const SceneDetails()),
    ]);
    addTearDown(container.dispose);
    container.listen(nowPlayingProvider, (_, _) {});
    final nowPlaying = container.read(nowPlayingProvider.notifier);

    Future<void> loaded() async {
      player.duration.add(Duration.zero);
      player.duration.add(const Duration(seconds: 100));
      await pumpEventQueue();
    }

    nowPlaying.play(const Scene(id: '1', title: 'A', streamUrl: 'http://s/1', duration: 100));
    await loaded();
    const caption = SceneCaption(url: 'http://s/1/caption?lang=en', languageCode: 'en', type: 'vtt');
    await nowPlaying.selectCaption(caption);
    expect(player.subtitles, hasLength(1));

    nowPlaying.selectStream(const SceneStream(url: 'http://s/1.m3u8', label: 'HLS 720p', mimeType: 'x'));
    await loaded();
    expect(player.opened, hasLength(2));
    expect(player.subtitles, hasLength(2));
    expect(player.subtitles.last.id, caption.url);
    await loaded();
    expect(player.subtitles, hasLength(2), reason: 'once per file');

    nowPlaying.play(const Scene(id: '2', title: 'B', streamUrl: 'http://s/2', duration: 100));
    await loaded();
    expect(player.subtitles, hasLength(2));
  });
}
