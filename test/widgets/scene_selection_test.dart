import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/models/list_queries.dart';
import 'package:stash_app_mobile/data/models/page_result.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/widgets/scene_feed.dart';

import '../helpers.dart';

/// Three scenes; records bulk changes and deletions.
class _Repository implements StashRepository {
  final bulk = <(List<String>, Map<String, dynamic>)>[];
  final deleted = <(List<String>, bool)>[];

  @override
  Future<PageResult<Scene>> findScenes(SceneQuery query, {int page = 1, int perPage = 24}) async => PageResult(
    items: [for (var i = 0; i < 3; i++) Scene(id: '$i', title: 'Scene $i')],
    totalCount: 3,
  );

  @override
  Future<void> bulkUpdateScenes(List<String> ids, Map<String, dynamic> changes) async => bulk.add((ids, changes));

  @override
  Future<void> deleteScenes(List<String> ids, {required bool deleteFiles}) async => deleted.add((ids, deleteFiles));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repository repo;

  Future<void> pump(WidgetTester tester) async {
    repo = _Repository();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        stashRepositoryProvider.overrideWithValue(repo),
        sharedPreferencesProvider.overrideWithValue(prefs),
        ...testServer,
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Scaffold(
          body: SceneFeedView(initialQuery: SceneQuery(), sorts: const [], layout: SceneFeedLayout.list),
        ),
      ),
    ));
    await _settle(tester);
  }

  testWidgets('a long press selects, taps add and remove, back ends it', (tester) async {
    await pump(tester);
    expect(find.text('Scene 0'), findsOneWidget);

    await tester.longPress(find.text('Scene 0'));
    await _settle(tester);
    expect(find.text('1 selected'), findsOneWidget);

    // While selecting, a tap picks instead of playing.
    await tester.tap(find.text('Scene 1'));
    await _settle(tester);
    expect(find.text('2 selected'), findsOneWidget);
    await tester.tap(find.text('Scene 1'));
    await _settle(tester);
    expect(find.text('1 selected'), findsOneWidget);

    await tester.tap(find.byTooltip('Select all loaded'));
    await _settle(tester);
    expect(find.text('3 selected'), findsOneWidget);

    // Back clears the selection instead of leaving the page.
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.textContaining('selected'), findsNothing);
  });

  testWidgets('marks the selected scenes as organized at once', (tester) async {
    await pump(tester);
    await tester.longPress(find.text('Scene 0'));
    await _settle(tester);
    await tester.tap(find.text('Scene 2'));
    await _settle(tester);

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Mark as organized'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as organized'));
    await _settle(tester);
    expect(repo.bulk.single.$1, ['0', '2']);
    expect(repo.bulk.single.$2, {'organized': true});
    // Done: the selection ends.
    expect(find.textContaining('selected'), findsNothing);
  });

  testWidgets('deleting asks first, with the files off unless ticked', (tester) async {
    await pump(tester);
    await tester.longPress(find.text('Scene 1'));
    await _settle(tester);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Delete scene'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete scene'));
    await tester.pumpAndSettle();
    expect(find.text('Delete scene?'), findsOneWidget);

    await tester.tap(find.text('Also delete the video file from disk'));
    await tester.pumpAndSettle();
    expect(find.text('The files are gone for good, not only from Stash.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await _settle(tester);
    expect(repo.deleted.single.$1, ['1']);
    expect(repo.deleted.single.$2, isTrue);
  });
}

/// A few frames: loading placeholders never settle, so no pumpAndSettle.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
