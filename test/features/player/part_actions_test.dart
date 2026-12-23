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
import 'package:stash_app_mobile/features/player/reel_ui.dart';
import 'package:stash_app_mobile/features/player/skip_segments.dart';
import 'package:stash_app_mobile/features/player/video_controls.dart';
import 'package:stash_app_mobile/features/settings/skip_settings.dart';
import 'package:stash_app_mobile/l10n/l10n.dart';

import '../../helpers.dart';
import '../fake_player.dart';
import 'part_fakes.dart';

const _scene = Scene(id: '1', title: 'A', duration: 100, streamUrl: 'http://stash/scene/1');
const _markers = [
  SceneMarker(id: 'i', title: 'Intro', seconds: 2, endSeconds: 8, tag: Tag(id: 'intro', name: 'Intro')),
  SceneMarker(id: 'a', title: 'Kitchen', seconds: 20, endSeconds: 30, tag: Tag(id: 't', name: 't')),
];

void main() {
  late FakePlayer player;
  late FakeCast cast;
  late ProviderContainer container;

  Future<void> pump(
    WidgetTester tester, {
    bool fullscreen = false,
    bool casting = false,
    double textScale = 1,
    double topInset = 0,
    Widget? child,
  }) async {
    player = FakePlayer(playing: true);
    cast = FakeCast();
    SharedPreferences.setMockInitialValues({'gesture_tips_seen': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        ...testServer,
        sharedPreferencesProvider.overrideWithValue(prefs),
        playerProvider.overrideWithValue(player),
        playbackTrackerProvider.overrideWithValue(PlaybackTracker(api: FakeActivity())),
        authHeadersProvider.overrideWithValue(AuthHeaders.none),
        scrubThumbnailsProvider('1').overrideWith((ref) async => null),
        sceneDetailsProvider('1').overrideWith((ref) async => const SceneDetails(markers: _markers)),
        skipSettingsProvider.overrideWith(
          () => FixedSkip(const SkipSettings(tags: [Tag(id: 'intro', name: 'Intro')])),
        ),
        castServiceProvider.overrideWithValue(cast),
        castConnectionProvider.overrideWithValue(
          AsyncValue.data(casting ? const CastConnection(deviceName: 'TV') : null),
        ),
        castPlaybackProvider.overrideWithValue(const AsyncValue.data(CastPlayback())),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale), padding: EdgeInsets.only(top: topInset)),
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 360,
                  height: 203,
                  child: child ??
                      StashVideoControls(
                        fullscreen: fullscreen,
                        onToggleFullscreen: () {},
                        scene: _scene,
                        onQuality: () {},
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    ));
    container = ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
    container.read(nowPlayingProvider.notifier).play(_scene);
    await tester.pump();
    player.seeks.clear();
  }

  /// Ends the reel and lets the seek timers run out.
  Future<void> finish(WidgetTester tester) async {
    container.read(nowPlayingProvider.notifier).close();
    await tester.pump(const Duration(seconds: 10));
  }

  Future<void> at(WidgetTester tester, double seconds) async {
    if (container.read(castConnectionProvider).value != null) {
      container.read(markerReelProvider.notifier).onPosition(Duration(milliseconds: (seconds * 1000).round()));
    } else {
      player.position.add(Duration(milliseconds: (seconds * 1000).round()));
    }
    await tester.pump();
    await tester.pump();
  }

  testWidgets('Skip shows without the controls and jumps', (tester) async {
    await pump(tester);
    expect(find.text('Skip'), findsNothing);
    await at(tester, 3);
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(player.seeks, [const Duration(seconds: 8)]);
    expect(find.text('Skip'), findsNothing);
    await finish(tester);
  });

  testWidgets('Skip is in the bottom row with the controls', (tester) async {
    await pump(tester, textScale: 2);
    await at(tester, 3);
    await tester.tap(find.byType(StashVideoControls), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    expect(player.seeks, [const Duration(seconds: 8)]);
    expect(tester.takeException(), isNull);
    await finish(tester);
  });

  testWidgets('casting offers Skip', (tester) async {
    await pump(tester, casting: true);
    container.read(skipSegmentProvider.notifier).onPosition(const Duration(seconds: 3));
    await tester.pump();
    await tester.pump();
    container.read(skipSegmentProvider.notifier).onPosition(const Duration(milliseconds: 3500));
    await tester.pump();
    await tester.tap(find.text('Skip'));
    expect(cast.seeks, [const Duration(seconds: 8)]);
    expect(player.seeks, isEmpty);
    await finish(tester);
  });

  testWidgets('the locked screen hides Skip', (tester) async {
    await pump(tester, fullscreen: true);
    await at(tester, 3);
    await tester.tapAt(tester.getCenter(find.byType(StashVideoControls)) - const Offset(0, 40));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('Lock screen'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Skip'), findsNothing);
    await finish(tester);
  });

  testWidgets('the reel shows its part, steps through them and can be left', (tester) async {
    await pump(tester);
    container.read(markerReelProvider.notifier).start(_scene, _markers);
    await at(tester, 2);
    expect(find.text('Reel 1/2'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);

    await tester.tap(find.text('Full video'));
    await tester.pump();
    expect(container.read(markerReelProvider), isNull);
    expect(find.text('Reel 1/2'), findsNothing);
    await finish(tester);
  });

  testWidgets('with the controls, previous and next step through the reel', (tester) async {
    await pump(tester);
    container.read(markerReelProvider.notifier).start(_scene, _markers);
    await at(tester, 2);
    await tester.tapAt(tester.getCenter(find.byType(StashVideoControls)) - const Offset(120, 30));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byTooltip('Next part'));
    await tester.pump();
    expect(container.read(markerReelProvider)!.index, 1);
    expect(find.text('Reel 2/2'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('casting offers the reel and seeks the TV', (tester) async {
    // CastingControls itself overflows a 203 dp video at large text. The
    // inset is a phone's notch.
    await pump(tester, casting: true, topInset: 59);
    container.read(markerReelProvider.notifier).start(_scene, _markers);
    await at(tester, 2);
    expect(find.text('Reel 1/2'), findsOneWidget);
    await tester.tap(find.byTooltip('Next part'));
    await tester.pump();
    expect(cast.seeks.last, const Duration(seconds: 20));
    await tester.tap(find.text('Full video'));
    await tester.pump();
    expect(container.read(markerReelProvider), isNull);
    expect(tester.takeException(), isNull);
    await finish(tester);
  });

  testWidgets('the markers heading starts the reel', (tester) async {
    await pump(tester, textScale: 2, child: const ChapterHeader(sceneId: '1', markers: _markers));
    await tester.tap(find.text('Play marker reel'));
    await tester.pump();
    expect(player.seeks, [const Duration(seconds: 2)]);
    expect(find.text('Reel 1/2'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await finish(tester);
  });
}
