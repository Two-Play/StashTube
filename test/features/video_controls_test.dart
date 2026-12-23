import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_mobile/core/network/origin_guard.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/scene_details.dart';
import 'package:stash_app_mobile/data/providers.dart';
import 'package:stash_app_mobile/data/repositories/stash_session.dart';
import 'package:stash_app_mobile/features/player/player_providers.dart';
import 'package:stash_app_mobile/features/player/preview_seek_bar.dart';
import 'package:stash_app_mobile/features/player/video_controls.dart';
import 'package:stash_app_mobile/features/player/video_zoom.dart';
import 'package:stash_app_mobile/widgets/hold_detector.dart';

import '../helpers.dart';
import 'fake_player.dart';

/// A playback error that is there from the start; [retry] only reports.
class _FakeError extends PlaybackErrorNotifier {
  _FakeError(this.initial, this.onRetry);

  final PlaybackError? initial;
  final VoidCallback onRetry;

  @override
  PlaybackError? build() => initial;

  void fail(PlaybackError error) => state = error;

  @override
  void retry() {
    onRetry();
    state = null;
  }
}

void main() {
  late FakePlayer player;
  late _FakeError errors;
  var fullscreenToggles = 0;
  var qualityTaps = 0;
  var retries = 0;

  Future<void> pump(
    WidgetTester tester, {
    bool playing = true,
    bool fullscreen = false,
    PlaybackError? error,
    List<SceneStream> streams = const [],
  }) async {
    player = FakePlayer(playing: playing, position: const Duration(seconds: 30));
    retries = 0;
    errors = _FakeError(error, () => retries++);
    fullscreenToggles = 0;
    qualityTaps = 0;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        // The queue buttons watch the (per-server) play queue.
        ...testServer,
        playerProvider.overrideWithValue(player),
        scrubThumbnailsProvider('1').overrideWith((ref) async => null),
        authHeadersProvider.overrideWithValue(AuthHeaders.none),
        playbackErrorProvider.overrideWith(() => errors),
        sceneDetailsProvider('1').overrideWith((ref) async => SceneDetails(streams: streams)),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              height: 225,
              child: StashVideoControls(
                fullscreen: fullscreen,
                onToggleFullscreen: () => fullscreenToggles++,
                scene: const Scene(id: '1', title: 'A'),
                onQuality: () => qualityTaps++,
              ),
            ),
          ),
        ),
      ),
    ));
  }

  // The controls' own fade, not the zoom feedback's.
  bool controlsVisible(WidgetTester tester) =>
      (find
                  .byType(AnimatedOpacity)
                  .evaluate()
                  .where((e) => e.findAncestorWidgetOfExactType<ZoomSnapFeedback>() == null)
                  .last
                  .widget as AnimatedOpacity)
              .opacity ==
          1;

  Future<void> tapVideo(WidgetTester tester) async {
    // Empty space: middle row, between the left edge and the play button.
    final rect = tester.getRect(find.byType(StashVideoControls));
    await tester.tapAt(Offset(rect.left + 100, rect.center.dy));
    await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 10));
  }

  testWidgets('tap shows the controls, they hide again after a while when playing', (tester) async {
    await pump(tester);
    expect(controlsVisible(tester), isFalse);
    await tapVideo(tester);
    expect(controlsVisible(tester), isTrue);
    await tester.pump(const Duration(seconds: 4));
    expect(controlsVisible(tester), isFalse);
  });

  testWidgets('controls stay visible while paused', (tester) async {
    await pump(tester, playing: false);
    await tapVideo(tester);
    await tester.pump(const Duration(seconds: 10));
    expect(controlsVisible(tester), isTrue);
  });

  testWidgets('controls stay visible during a long scrub (regression)', (tester) async {
    await pump(tester);
    await tapVideo(tester);
    final bar = tester.getRect(find.byType(PreviewSeekBar));
    final gesture = await tester.startGesture(Offset(bar.left + bar.width * 0.2, bar.center.dy));
    await tester.pump(const Duration(milliseconds: 150));
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump(const Duration(seconds: 2));
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump(const Duration(seconds: 3)); // longer than hideAfter in total
    expect(controlsVisible(tester), isTrue);
    expect(find.byType(PreviewSeekBar), findsOneWidget);

    await gesture.up();
    await tester.pump();
    expect(player.seeks, hasLength(1));
    await tester.pump(const Duration(seconds: 4));
    expect(controlsVisible(tester), isFalse, reason: 'hides again after the scrub');
  });

  testWidgets('double tap right/left seeks \u00B15 s (more in seek_sequence_test)', (tester) async {
    await pump(tester);
    final rect = tester.getRect(find.byType(StashVideoControls));
    final right = Offset(rect.right - 30, rect.center.dy);
    await tester.tapAt(right);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(right);
    await tester.pump();
    expect(player.seeks, [const Duration(seconds: 35)]);
    await tester.pump(const Duration(seconds: 1)); // the sequence ends

    final left = Offset(rect.left + 30, rect.center.dy);
    await tester.tapAt(left);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(left);
    await tester.pump(const Duration(seconds: 1));
    expect(player.seeks.last, const Duration(seconds: 30));
  });

  testWidgets('tapping empty space hides visible controls', (tester) async {
    await pump(tester, playing: false);
    await tapVideo(tester);
    expect(controlsVisible(tester), isTrue);
    await tapVideo(tester);
    expect(controlsVisible(tester), isFalse);
  });

  testWidgets('play/pause and fullscreen buttons work', (tester) async {
    await pump(tester);
    await tapVideo(tester);
    await tester.tap(find.byTooltip('Pause'));
    expect(player.playOrPauseCalls, 1, reason: 'immediately, without waiting for a double tap');
    await tester.tap(find.byTooltip('Fullscreen'));
    expect(fullscreenToggles, 1);
  });

  testWidgets('holding the video plays at double speed until released', (tester) async {
    await pump(tester);
    final rect = tester.getRect(find.byType(StashVideoControls));
    final gesture = await tester.startGesture(Offset(rect.left + 100, rect.center.dy));
    await tester.pump(kHoldDelay + const Duration(milliseconds: 50));
    expect(player.rates, [2.0]);
    expect(find.text('2\u00D7 speed'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(player.rates, [2.0, 1.0]);
    expect(find.text('2\u00D7 speed'), findsNothing);
  });

  testWidgets('the speed button picks a playback speed', (tester) async {
    await pump(tester);
    await tapVideo(tester);
    await tester.tap(find.text('1\u00D7'));
    await tester.pumpAndSettle();
    expect(find.text('Normal'), findsOneWidget);
    await tester.tap(find.text('1.5\u00D7'));
    await tester.pumpAndSettle();
    expect(player.rates, [1.5]);
  });

  testWidgets('pinching zooms into the video continuously, and the zoom stays after letting go', (tester) async {
    await pump(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(StashVideoControls)));
    final center = tester.getCenter(find.byType(StashVideoControls));
    final a = await tester.startGesture(center - const Offset(40, 0));
    final b = await tester.startGesture(center + const Offset(40, 0));
    await tester.pump();
    await a.moveTo(center - const Offset(60, 0));
    await b.moveTo(center + const Offset(60, 0));
    await tester.pump();
    expect(container.read(videoZoomProvider).scale, closeTo(1.5, 0.01), reason: 'follows the fingers');
    await a.moveTo(center - const Offset(80, 0));
    await b.moveTo(center + const Offset(80, 0));
    await tester.pump();
    expect(container.read(videoZoomProvider).scale, closeTo(2, 0.01));
    expect(player.rates, isEmpty, reason: 'two fingers held still are not "hold for 2x"');

    await a.up();
    await b.up();
    await tester.pumpAndSettle();
    expect(container.read(videoZoomProvider).scale, closeTo(2, 0.01));
  });

  testWidgets('zooming the video leaves the controls where and as big as they were', (tester) async {
    await pump(tester);
    await tapVideo(tester);
    final before = tester.getRect(find.byTooltip('Fullscreen'));
    final container = ProviderScope.containerOf(tester.element(find.byType(StashVideoControls)));
    container.read(videoZoomProvider.notifier).set(const VideoZoom(scale: 2, panX: 0.1));
    await tester.pump();
    final after = tester.getRect(find.byTooltip('Fullscreen'));
    expect(after.center.dx, closeTo(before.center.dx, 0.01));
    expect(after.center.dy, closeTo(before.center.dy, 0.01));
    expect(after.size, before.size);
  });

  group('playback error', () {
    const error = PlaybackError('Failed to open', position: Duration(seconds: 12));
    const streams = [
      SceneStream(url: 'http://s/scene/1/stream', label: 'Direct stream'),
      SceneStream(url: 'http://s/scene/1/stream.m3u8?resolution=STANDARD', label: 'HLS 480p'),
    ];

    testWidgets('shows in fullscreen with retry and other quality', (tester) async {
      await pump(tester, fullscreen: true, error: error, streams: streams);
      await tester.pump();
      expect(find.text("Couldn't play this video"), findsOneWidget);
      expect(find.text('Failed to open'), findsOneWidget);
      expect(find.byTooltip('Pause'), findsNothing, reason: 'the error takes the middle');

      await tester.tap(find.text('Other quality'));
      expect(qualityTaps, 1);
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(retries, 1);
      expect(find.text("Couldn't play this video"), findsNothing);
      expect(find.byTooltip('Pause'), findsOneWidget, reason: 'play/pause is back');
    });

    testWidgets('"Other quality" only with several streams', (tester) async {
      await pump(tester, fullscreen: true, error: error, streams: streams.take(1).toList());
      await tester.pump();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Other quality'), findsNothing);
    });

    testWidgets('an error brings the controls up and keeps them there', (tester) async {
      await pump(tester, fullscreen: true);
      expect(controlsVisible(tester), isFalse);
      expect(find.text('Retry'), findsNothing);

      errors.fail(error);
      await tester.pump();
      expect(find.text('Retry'), findsOneWidget);
      expect(controlsVisible(tester), isTrue);
      await tester.pump(const Duration(seconds: 10));
      expect(controlsVisible(tester), isTrue, reason: 'no auto-hide while the error shows');
      await tester.tap(find.byTooltip('Exit fullscreen'));
      expect(fullscreenToggles, 1, reason: 'the controls stay usable');

      await tester.tap(find.text('Retry'));
      await tester.pump(const Duration(seconds: 4));
      expect(controlsVisible(tester), isFalse, reason: 'auto-hide is back after the error');
    });
  });
}
