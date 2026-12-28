import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/models/duplicates.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/scene_details.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/duplicates/duplicates_page.dart';

import '../helpers.dart';

/// One group of two copies: a 720p and a 1080p file.
class _Repository implements StashRepository {
  final searches = <(int, double?)>[];
  final merges = <(List<String>, String)>[];
  final deleted = <String>[];
  bool empty = false;

  /// Merging waits for this, if set.
  Completer<void>? mergeGate;

  @override
  Future<List<List<DuplicateScene>>> findDuplicateScenes({required int distance, double? durationDiff}) async {
    searches.add((distance, durationDiff));
    if (empty) return const [];
    return [
      [
        DuplicateScene(
          scene: const Scene(id: '1', title: 'Copy small', duration: 60),
          files: [SceneFile(path: '/a.mp4', width: 1280, height: 720, size: 1e8)],
        ),
        DuplicateScene(
          scene: const Scene(id: '2', title: 'Copy large', duration: 60),
          files: [SceneFile(path: '/b.mp4', width: 1920, height: 1080, size: 2e8)],
        ),
      ],
    ];
  }

  @override
  Future<void> mergeScenes(List<String> sources, String destination) async {
    merges.add((sources, destination));
    await mergeGate?.future;
  }

  @override
  Future<void> deleteScenes(List<String> ids, {required bool deleteFiles}) async => deleted.addAll(ids);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repository repo;

  Future<void> pump(WidgetTester tester, {bool empty = false}) async {
    repo = _Repository()..empty = empty;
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
      child: const MaterialApp(home: DuplicatesPage()),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the groups with the best copy marked; the chips search again', (tester) async {
    await pump(tester);
    expect(repo.searches.single, (0, 1.0));
    expect(find.text('1 group of look-alike scenes'), findsOneWidget);
    expect(find.text('Copy small'), findsOneWidget);
    expect(find.text('Copy large'), findsOneWidget);
    expect(find.text('Best quality'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Best quality')).dy,
      greaterThan(tester.getTopLeft(find.text('Copy large')).dy),
      reason: 'under the 1080p copy',
    );

    await tester.tap(find.text('Medium'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Same length'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(repo.searches, hasLength(1), reason: 'waits for further taps');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(repo.searches.last, (8, null));
    expect(repo.searches, hasLength(2), reason: 'one search for both taps');
  });

  testWidgets('merges the group into the copy picked to keep', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Merge into one scene'));
    await tester.pumpAndSettle();
    expect(find.text('Merge scenes'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Copy large')));
    await tester.pumpAndSettle();
    expect(repo.merges.single.$1, ['1']);
    expect(repo.merges.single.$2, '2');
    expect(find.text('Merged 1 into Copy large'), findsOneWidget);
  });

  testWidgets('a merge that ends after the page closed is reported as done', (tester) async {
    await pump(tester);
    repo.mergeGate = Completer();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await tester.tap(find.text('Merge into one scene'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Copy large')));
    await tester.pumpAndSettle();
    expect(repo.merges, hasLength(1));
    navigator.pushReplacement(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('elsewhere'))));
    await tester.pumpAndSettle();
    expect(find.byType(DuplicatesPage), findsNothing);

    repo.mergeGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Merged 1 into Copy large'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deletes one copy after asking', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Delete scene').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(repo.deleted, ['1']);
  });

  testWidgets('without duplicates it points to the phashes', (tester) async {
    await pump(tester, empty: true);
    expect(find.text('No duplicates found'), findsOneWidget);
    expect(find.textContaining('phashes'), findsOneWidget);
  });
}
