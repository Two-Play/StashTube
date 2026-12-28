import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/models/list_queries.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/library/watch_later.dart';
import 'package:stash_app_mobile/features/player/playback_tracker.dart';
import 'package:stash_app_mobile/features/player/player_providers.dart';

import 'fake_player.dart';
import '../fixtures.dart';

class _NoopActivity implements PlaybackActivityApi {
  @override
  Future<void> addPlay(String sceneId) async {}
  @override
  Future<void> saveActivity(String sceneId, {required double resumeTime, required double playDuration}) async {}
}

Scene _scene(String id) => Scene(id: id, title: 'Scene $id', streamUrl: 'http://s/scene/$id/stream');

void main() {
  test('history and group queries', () {
    final history = SceneQuery(sort: SceneSort.lastPlayed, playedOnly: true);
    expect(history.toSceneFilter(), {
      'play_count': {'value': 0, 'modifier': 'GREATER_THAN'},
    });
    final group = SceneQuery(groupId: '5', sort: SceneSort.groupOrder);
    expect(group.toSceneFilter(), {
      'groups': {
        'value': ['5'],
        'modifier': 'INCLUDES',
      },
    });
    expect(group.direction, 'ASC');
    expect(group.sortField, 'group_scene_number');
    expect(SceneSort.feed, isNot(contains(SceneSort.groupOrder)));
  });

  test('Group from the generated type', () {
    final g = groupFrom({
      'id': '5',
      'name': 'Trilogy',
      'duration': 5400,
      'front_image_path': 'http://s/g',
      'scene_count': 3,
      'studio': studioRefJson({'id': '1', 'name': 'Studio'}),
    });
    expect(g.name, 'Trilogy');
    expect(g.duration, 5400);
    expect(g.sceneCount, 3);
    expect(g.studio?.name, 'Studio');
  });

  test('findScenesByIds keeps the requested order and skips unknown ids', () async {
    final repo = StashRepository(GraphQLClient(
      // The fake response only has the fields this test needs.
      cache: GraphQLCache(partialDataPolicy: PartialDataCachePolicy.accept),
      link: Link.function((request, [forward]) => Stream.value(Response(
            response: {},
            data: {
              '__typename': 'Query',
              'findScenes': {
                '__typename': 'FindScenesResultType',
                'scenes': [
                  {'__typename': 'Scene', ...sceneJson({'id': '1', 'title': 'One'})},
                  {'__typename': 'Scene', ...sceneJson({'id': '3', 'title': 'Three'})},
                ],
              },
            },
          ))),
    ));
    final scenes = await repo.findScenesByIds(['3', '2', '1']);
    expect(scenes.map((s) => s.id), ['3', '1']);
    expect(await repo.findScenesByIds(const []), isEmpty);
  });

  group('watch later and the play queue', () {
    late FakePlayer player;
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'url': 'http://s'});
      final prefs = await SharedPreferences.getInstance();
      player = FakePlayer();
      container = ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        playerProvider.overrideWithValue(player),
        playbackTrackerProvider.overrideWithValue(PlaybackTracker(api: _NoopActivity())),
      ]);
      container.listen(nowPlayingProvider, (_, _) {});
    });
    tearDown(() => container.dispose());

    test('watch later toggles and is stored on the device', () async {
      final wl = container.read(watchLaterProvider.notifier);
      expect(await wl.toggle('1'), isTrue);
      expect(await wl.toggle('2'), isTrue);
      expect(await wl.toggle('1'), isFalse);
      expect(container.read(watchLaterProvider), ['2']);
      final server = container.read(activeServerIdProvider);
      expect(server, isNotNull, reason: 'the legacy login was migrated into a server profile');
      expect(container.read(sharedPreferencesProvider).getStringList('watch_later:$server'), ['2']);
    });

    testWidgets('a queue plays in order and advances when a scene ends', (tester) async {
      final notifier = container.read(nowPlayingProvider.notifier);
      notifier.playQueue([_scene('a'), _scene('b'), _scene('c')], title: 'Watch later');
      await tester.pump();
      expect(container.read(nowPlayingProvider)?.id, 'a');
      expect(container.read(playQueueProvider)?.index, 0);

      player.completed.add(true);
      await tester.pump();
      // A countdown first; cancelling it keeps the scene, letting it run plays the next.
      expect(container.read(autoplayCountdownProvider)?.next.id, 'b');
      expect(container.read(nowPlayingProvider)?.id, 'a');
      container.read(autoplayCountdownProvider.notifier).cancel();
      await tester.pump(const Duration(seconds: 6));
      expect(container.read(nowPlayingProvider)?.id, 'a');
      player.completed.add(false);
      player.completed.add(true);
      await tester.pump();
      await tester.pump(const Duration(seconds: AutoplayCountdownNotifier.delay));
      expect(container.read(nowPlayingProvider)?.id, 'b');
      expect(player.opened.last.uri, 'http://s/scene/b/stream');

      // Jumping within the queue moves its position.
      notifier.play(container.read(playQueueProvider)!.scenes[2]);
      expect(container.read(playQueueProvider)?.index, 2);

      // The end of the queue: nothing more to play.
      player.completed.add(true);
      await tester.pump();
      expect(container.read(nowPlayingProvider)?.id, 'c');
    });

    testWidgets('seeking back after the end stops the countdown', (tester) async {
      container.read(nowPlayingProvider.notifier).playQueue([_scene('a'), _scene('b')], title: 'Group');
      await tester.pump();
      player.completed.add(true);
      await tester.pump();
      expect(container.read(autoplayCountdownProvider), isNotNull);
      player.completed.add(false);
      await tester.pump();
      expect(container.read(autoplayCountdownProvider), isNull);
      await tester.pump(const Duration(seconds: 6));
      expect(container.read(nowPlayingProvider)?.id, 'a');
    });

    testWidgets('deleting scenes keeps the place in the queue', (tester) async {
      final notifier = container.read(nowPlayingProvider.notifier);
      notifier.playQueue([for (final id in ['a', 'b', 'c', 'd', 'e']) _scene(id)], title: 'Group', start: 2);
      await tester.pump();
      notifier.forgetScenes({'a', 'c'});
      await tester.pump();
      expect(container.read(nowPlayingProvider)?.id, 'd', reason: 'the one after the deleted scene');
      expect(container.read(playQueueProvider)?.index, 1);
    });

    testWidgets('previous goes back in the queue, or restarts the scene after 3 s', (tester) async {
      final notifier = container.read(nowPlayingProvider.notifier);
      notifier.playQueue([_scene('a'), _scene('b'), _scene('c')], title: 'Group', start: 1);
      await tester.pump();
      expect(container.read(playQueueProvider)?.hasPrevious, isTrue);
      expect(container.read(playQueueProvider)?.hasNext, isTrue);

      // More than 3 s in: back to the start of the same scene.
      await player.seek(const Duration(seconds: 20));
      notifier.playPrevious();
      expect(player.seeks.last, Duration.zero);
      expect(container.read(nowPlayingProvider)?.id, 'b');

      // At the start: the previous scene.
      notifier.playPrevious();
      await tester.pump();
      expect(container.read(nowPlayingProvider)?.id, 'a');
      expect(container.read(playQueueProvider)?.index, 0);
      expect(container.read(playQueueProvider)?.hasPrevious, isFalse);

      // The first scene has no previous one: it restarts.
      final seeks = player.seeks.length;
      notifier.playPrevious();
      expect(container.read(nowPlayingProvider)?.id, 'a');
      expect(player.seeks.length, seeks + 1);
      expect(player.seeks.last, Duration.zero);

      // Next to the end, where nothing follows.
      notifier.playNext();
      notifier.playNext();
      await tester.pump();
      expect(container.read(nowPlayingProvider)?.id, 'c');
      expect(container.read(playQueueProvider)?.hasNext, isFalse);
      notifier.playNext();
      expect(container.read(nowPlayingProvider)?.id, 'c');
      expect(container.read(playQueueProvider)?.index, 2);
    });

    testWidgets('playing a scene outside the queue ends it', (tester) async {
      final notifier = container.read(nowPlayingProvider.notifier);
      notifier.playQueue([_scene('a'), _scene('b')], title: 'Group');
      notifier.play(_scene('x'));
      await tester.pump();
      expect(container.read(playQueueProvider), isNull);
    });
  });
}
