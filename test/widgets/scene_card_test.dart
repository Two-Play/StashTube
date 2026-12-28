import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_mobile/data/models/performer.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/studio.dart';
import 'package:stash_app_mobile/features/settings/scene_card_config.dart';
import 'package:stash_app_mobile/l10n/l10n.dart';
import 'package:stash_app_mobile/core/utils/picture_fit.dart';
import 'package:stash_app_mobile/widgets/scene_card.dart';
import 'package:stash_app_mobile/widgets/stash_image.dart';

import '../helpers.dart';

void main() {
  testWidgets('SceneCard shows title, channel, duration and resolution', (tester) async {
    const scene = Scene(
      id: '1',
      title: 'My scene',
      duration: 125,
      height: 1080,
      performers: [Performer(id: '9', name: 'Alice')],
    );

    await tester.pumpWidget(ProviderScope(
      overrides: [...testServer],
      child: const MaterialApp(home: Scaffold(body: SingleChildScrollView(child: SceneCard(scene: scene)))),
    ));

    expect(find.text('My scene'), findsOneWidget);
    expect(find.text('Alice \u2022 No plays'), findsOneWidget);
    expect(find.text('2:05'), findsOneWidget);
    expect(find.text('1080p'), findsOneWidget);
  });

  testWidgets('shows a progress bar only for partially watched scenes', (tester) async {
    Future<void> pump(Scene scene) => tester.pumpWidget(ProviderScope(
          overrides: [...testServer],
          child: MaterialApp(home: Scaffold(body: SceneThumbnail(scene: scene))),
        ));

    await pump(const Scene(id: '1', title: 'A', duration: 100));
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await pump(const Scene(id: '2', title: 'B', duration: 100, resumeTime: 25));
    final bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
    expect(bar.value, 0.25);
  });

  testWidgets('a portrait scene shows whole in the 16:9 thumbnail, a wide one fills it', (tester) async {
    BoxFit fit() => tester.widget<StashImage>(find.byType(StashImage)).fit;
    Future<void> pump(Scene scene) => tester.pumpWidget(ProviderScope(
          overrides: [...testServer],
          child: MaterialApp(home: Scaffold(body: SceneThumbnail(scene: scene))),
        ));
    await pump(const Scene(id: '1', title: 'Tall', width: 1080, height: 1920, screenshotUrl: 'http://s/1.jpg'));
    expect(fit(), BoxFit.contain);
    await pump(const Scene(id: '2', title: 'Wide', width: 1920, height: 1080, screenshotUrl: 'http://s/2.jpg'));
    expect(fit(), BoxFit.cover);
    await pump(const Scene(id: '3', title: '4:3', width: 1440, height: 1080, screenshotUrl: 'http://s/3.jpg'));
    expect(fit(), BoxFit.cover, reason: 'crops a quarter at most');
  });

  testWidgets('with "fill" in the settings every thumbnail is filled', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [...testServerOnly, sceneCardConfigProvider.overrideWith(_FillCards.new)],
      child: const MaterialApp(
        home: Scaffold(
          body: SceneThumbnail(
            scene: Scene(id: '1', title: 'Tall', width: 1080, height: 1920, screenshotUrl: 'http://s/1.jpg'),
          ),
        ),
      ),
    ));
    expect(tester.widget<StashImage>(find.byType(StashImage)).fit, BoxFit.cover);
  });

  test('pictureFit covers only when it crops little', () {
    expect(pictureFit(16 / 9, 16 / 9), BoxFit.cover);
    expect(pictureFit(9 / 16, 16 / 9), BoxFit.contain);
    expect(pictureFit(1, 16 / 9), BoxFit.contain, reason: 'a square would lose 44 %');
    expect(pictureFit(null, 16 / 9), BoxFit.contain);
  });

  group('card settings', () {
    const scene = Scene(
      id: '1',
      title: 'My scene',
      playCount: 12,
      rating100: 80,
      studio: Studio(id: '3', name: 'Studio X'),
      performers: [Performer(id: '9', name: 'Alice'), Performer(id: '10', name: 'Bea')],
    );

    Future<void> pump(WidgetTester tester, SceneCardConfig config) => tester.pumpWidget(ProviderScope(
          overrides: [...testServerOnly, sceneCardConfigProvider.overrideWith(() => _Fixed(config))],
          child: const MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(child: Column(children: [SceneCard(scene: scene), SceneListTile(scene: scene)])),
            ),
          ),
        ));

    testWidgets('show the studio, plays and stars by default', (tester) async {
      await pump(tester, const SceneCardConfig());
      expect(find.text('Studio X \u2022 12 plays \u2022 \u2605 4'), findsOneWidget);
      expect(find.text('12 plays \u2022 \u2605 4'), findsOneWidget, reason: 'list tile meta line');
    });

    testWidgets('can name the performers instead', (tester) async {
      await pump(tester, const SceneCardConfig(channel: CardChannel.performers));
      expect(find.text('Alice, Bea \u2022 12 plays \u2022 \u2605 4'), findsOneWidget);
    });

    testWidgets('fall back to the studio without performers', (tester) async {
      expect(
        SceneChannel(lookupAppLocalizations(const Locale('en')), const Scene(id: '2', title: 'x', studio: Studio(id: '3', name: 'S')),
                CardChannel.performers)
            .name,
        'S',
      );
    });

    testWidgets('can hide plays and rating', (tester) async {
      await pump(tester, const SceneCardConfig(showPlays: false, showRating: false));
      expect(find.text('Studio X'), findsNWidgets(2));
      expect(find.textContaining('plays'), findsNothing);
      expect(find.textContaining('\u2605'), findsNothing);
    });
  });
}

class _Fixed extends SceneCardConfigNotifier {
  _Fixed(this.config);

  final SceneCardConfig config;

  @override
  SceneCardConfig build() => config;
}

class _FillCards extends SceneCardConfigNotifier {
  @override
  SceneCardConfig build() => const SceneCardConfig(thumbnailFit: ThumbnailFit.fill);
}
