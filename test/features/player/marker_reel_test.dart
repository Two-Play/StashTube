import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/core/network/origin_guard.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/scene_details.dart';
import 'package:stash_app_mobile/data/models/tag.dart';
import 'package:stash_app_mobile/data/providers.dart';
import 'package:stash_app_mobile/data/repositories/stash_session.dart';
import 'package:stash_app_mobile/features/cast/cast_providers.dart';
import 'package:stash_app_mobile/features/cast/cast_service.dart';
import 'package:stash_app_mobile/features/player/marker_reel.dart';
import 'package:stash_app_mobile/features/player/playback_tracker.dart';
import 'package:stash_app_mobile/features/player/player_providers.dart';
import 'package:stash_app_mobile/features/player/skip_segments.dart';
import 'package:stash_app_mobile/features/settings/skip_settings.dart';

import '../../helpers.dart';
import '../fake_player.dart';
import 'part_fakes.dart';

const _scene = Scene(id: '1', title: 'A', duration: 100, streamUrl: 'http://stash/scene/1');

const _markers = [
  SceneMarker(id: 'i', title: 'Intro', seconds: 2, endSeconds: 8, tag: Tag(id: 'intro', name: 'Intro')),
  SceneMarker(id: 'a', title: 'A', seconds: 20, endSeconds: 30, tag: Tag(id: 't', name: 't')),
  SceneMarker(id: 'b', title: 'B', seconds: 50, endSeconds: 55, tag: Tag(id: 't', name: 't')),
];

void main() {
  late FakePlayer player;
  late FakeCast cast;
  late FakeActivity activity;
  late ProviderContainer container;

  MarkerReel? reel() => container.read(markerReelProvider);
  MarkerReelNotifier notifier() => container.read(markerReelProvider.notifier);
  List<int> seeks() => [for (final s in player.seeks) s.inSeconds];

  Future<void> pump(
    WidgetTester tester, {
    bool casting = false,
    SkipSettings skip = const SkipSettings(),
    double? at,
    Stream<CastPlayback>? tv,
  }) async {
    player = FakePlayer(playing: true);
    cast = FakeCast();
    activity = FakeActivity();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        ...testServer,
        sharedPreferencesProvider.overrideWithValue(prefs),
        playerProvider.overrideWithValue(player),
        playbackTrackerProvider.overrideWithValue(PlaybackTracker(api: activity)),
        authHeadersProvider.overrideWithValue(AuthHeaders.none),
        sceneDetailsProvider('1').overrideWith((ref) async => const SceneDetails(markers: _markers)),
        skipSettingsProvider.overrideWith(() => FixedSkip(skip)),
        castServiceProvider.overrideWithValue(cast),
        castConnectionProvider.overrideWithValue(
          AsyncValue.data(casting ? const CastConnection(deviceName: 'TV') : null),
        ),
        castPlaybackProvider.overrideWith((ref) => tv ?? Stream.value(const CastPlayback())),
      ],
      child: const MaterialApp(home: SizedBox()),
    ));
    container = ProviderScope.containerOf(tester.element(find.byType(SizedBox)));
    container.read(nowPlayingProvider.notifier).play(_scene, at: at);
    await tester.pump();
    player.seeks.clear();
  }

  /// The player reports [seconds].
  Future<void> at(WidgetTester tester, double seconds) async {
    player.position.add(Duration(milliseconds: (seconds * 1000).round()));
    await tester.pump();
  }

  /// Plays from [from] to [to] in half-second ticks.
  Future<void> play(WidgetTester tester, double from, double to) async {
    for (var s = from; s <= to + 1e-9; s += 0.5) {
      await at(tester, s);
    }
  }

  testWidgets('plays one marked part after another and stops after the last', (tester) async {
    await pump(tester);
    expect(notifier().start(_scene, _markers), isTrue);
    await tester.pump();
    expect(seeks(), [2]);

    await play(tester, 2.5, 8);
    expect(reel()!.index, 1);
    expect(seeks(), [2, 20]);

    await play(tester, 20, 30);
    expect(seeks(), [2, 20, 50]);

    await play(tester, 50, 55);
    expect(reel(), isNull);
    expect(player.pauseCalls, 1);
  });

  testWidgets('a lagging player does not skip a part', (tester) async {
    await pump(tester);
    player.lagging = true;
    notifier().start(_scene, _markers);
    await tester.pump();

    await at(tester, 8);
    // Still the positions from before the seek to 2.
    await at(tester, 60);
    expect(reel()!.index, 0);

    await play(tester, 2.5, 8);
    expect(reel()!.index, 1);
    // mpv reports the old position a few more times.
    await at(tester, 8.5);
    await at(tester, 9);
    expect(reel()!.index, 1);
    expect(seeks(), [2, 20]);
    await play(tester, 20, 21);
    expect(reel()!.index, 1);
    await tester.pump(MarkerReelNotifier.seekTimeout);
  });

  testWidgets('previous restarts the part, then goes back; next moves on', (tester) async {
    await pump(tester);
    notifier().start(_scene, _markers);
    await tester.pump();
    notifier().next();
    await play(tester, 20, 26);

    notifier().previous();
    await tester.pump();
    expect(reel()!.index, 1);
    expect(seeks().last, 20);

    notifier().previous();
    await tester.pump();
    expect(reel()!.index, 0);
    expect(seeks().last, 2);

    notifier().next();
    notifier().next();
    notifier().next();
    await tester.pump();
    expect(reel(), isNull, reason: 'next after the last part ends the reel');
  });

  testWidgets('a seek into another part makes it current, one outside leaves', (tester) async {
    await pump(tester);
    notifier().start(_scene, _markers);
    await tester.pump();
    await play(tester, 2, 3);

    await at(tester, 51);
    expect(reel()!.index, 2);

    await at(tester, 70);
    expect(reel(), isNull);
    expect(player.pauseCalls, 0, reason: 'the full video plays on');
  });

  testWidgets('a reload is not a seek of the user', (tester) async {
    await pump(tester);
    notifier().start(_scene, _markers);
    await tester.pump();
    notifier().next();
    await play(tester, 20, 24);

    container.read(nowPlayingProvider.notifier).reopen(const Duration(seconds: 24));
    await at(tester, 0);
    await at(tester, 24);
    await at(tester, 24.5);
    expect(reel()!.index, 1);
    await tester.pump(MarkerReelNotifier.seekTimeout);
  });

  testWidgets('another scene and closing end the reel', (tester) async {
    await pump(tester);
    notifier().start(_scene, _markers);
    container.read(nowPlayingProvider.notifier).play(const Scene(id: '2', title: 'B', streamUrl: 'http://stash/2'));
    expect(reel(), isNull);

    container.read(nowPlayingProvider.notifier).play(_scene);
    await tester.pump();
    notifier().start(_scene, _markers);
    container.read(nowPlayingProvider.notifier).close();
    expect(reel(), isNull);
    await tester.pump(MarkerReelNotifier.seekTimeout);
  });

  testWidgets('keeps the resume position, also for going back', (tester) async {
    await pump(tester);
    final tracker = container.read(playbackTrackerProvider);
    tracker.onPosition(const Duration(seconds: 40));
    notifier().start(_scene, _markers);
    await tester.pump();
    tracker.onPosition(const Duration(seconds: 2));
    await tracker.stop();
    expect(activity.saves.last, 40);
    await tester.pump(MarkerReelNotifier.seekTimeout);
  });

  testWidgets('while casting it follows and seeks the TV', (tester) async {
    await pump(tester, casting: true);
    notifier().start(_scene, _markers);
    await tester.pump();
    expect(cast.seeks, [const Duration(seconds: 2)]);
    expect(player.seeks, isEmpty);

    for (var s = 2; s <= 8; s++) {
      notifier().onPosition(Duration(seconds: s));
    }
    expect(cast.seeks.last, const Duration(seconds: 20));
    for (var s = 20; s <= 30; s++) {
      notifier().onPosition(Duration(seconds: s));
    }
    for (var s = 50; s <= 55; s++) {
      notifier().onPosition(Duration(seconds: s));
    }
    expect(reel(), isNull);
    expect(cast.pauses, 1);
    await tester.pump(MarkerReelNotifier.seekTimeout);
  });

  testWidgets("the TV's positions drive the reel without any controls", (tester) async {
    final tv = StreamController<CastPlayback>();
    // Not awaited: a paused subscription would never let it complete.
    addTearDown(() => unawaited(tv.close()));
    await pump(tester, casting: true, tv: tv.stream);
    // As the shell does: the player's state has a listener.
    container.listen(nowPlayingProvider, (_, _) {});
    notifier().start(_scene, _markers);
    for (var s = 2; s <= 8; s++) {
      tv.add(CastPlayback(playing: true, position: Duration(seconds: s)));
      await tester.pump();
    }
    expect(cast.seeks.last, const Duration(seconds: 20));
    await tester.pump(MarkerReelNotifier.seekTimeout);
  });

  testWidgets("a reel cancels the queue's countdown", (tester) async {
    await pump(tester);
    container.read(autoplayCountdownProvider.notifier).start(_scene);
    notifier().start(_scene, _markers);
    expect(container.read(autoplayCountdownProvider), isNull);
    await tester.pump(MarkerReelNotifier.seekTimeout);
  });

  group('skip', () {
    const tags = [Tag(id: 'intro', name: 'Intro')];
    SkipNotifier skip() => container.read(skipSegmentProvider.notifier);

    testWidgets('offers the button inside a marked part and jumps to its end', (tester) async {
      await pump(tester, skip: const SkipSettings(tags: tags));
      await play(tester, 0.5, 3);
      expect(container.read(skipSegmentProvider)?.end, 8);
      expect(player.seeks, isEmpty, reason: 'nothing is skipped unasked');

      skip().skip();
      await tester.pump();
      expect(seeks(), [8]);
      expect(container.read(skipSegmentProvider), isNull);
    });

    testWidgets('automatically when playback runs into it, once', (tester) async {
      await pump(tester, skip: const SkipSettings(tags: tags, automatic: true));
      await play(tester, 0.5, 2);
      expect(seeks(), [8]);
      await play(tester, 8, 9);

      // Seeking back to watch it.
      await at(tester, 3);
      expect(seeks(), [8]);
      expect(container.read(skipSegmentProvider)?.end, 8);
    });

    testWidgets('not after seeking to the marker', (tester) async {
      await pump(tester, skip: const SkipSettings(tags: tags, automatic: true), at: 40);
      await play(tester, 40, 41);
      await at(tester, 2);
      await play(tester, 2.5, 4);
      expect(player.seeks, isEmpty);
      expect(container.read(skipSegmentProvider)?.end, 8);
    });

    testWidgets('not when the scene is started at the marker', (tester) async {
      await pump(tester, skip: const SkipSettings(tags: tags, automatic: true), at: 2);
      await play(tester, 2, 4);
      expect(player.seeks, isEmpty);
    });

    testWidgets('a scene resumed inside it is skipped', (tester) async {
      await pump(tester, skip: const SkipSettings(tags: tags, automatic: true));
      await play(tester, 5, 5.5);
      expect(seeks(), [8]);
      await tester.pump(SkipNotifier.seekTimeout);
    });

    testWidgets('a switch from a later position still skips an intro at the start', (tester) async {
      await pump(tester, skip: const SkipSettings(tags: tags, automatic: true));
      skip().start('1', chosen: false);
      // The previous file plays on while the new one is prepared.
      await at(tester, 70);
      await at(tester, 70.5);
      skip().opened();
      // The new one, from its start (the details load meanwhile).
      await play(tester, 0.5, 2);
      expect(seeks(), [8]);
      await tester.pump(SkipNotifier.seekTimeout);
    });

    testWidgets('not during a reel', (tester) async {
      await pump(tester, skip: const SkipSettings(tags: tags, automatic: true));
      notifier().start(_scene, _markers);
      await play(tester, 2, 4);
      expect(seeks(), [2]);
      expect(container.read(skipSegmentProvider), isNull);
    });
  });
}
