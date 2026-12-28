import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoSheetRoute;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_mobile/data/models/performer.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/data/models/studio.dart';
import 'package:stash_app_mobile/data/models/tag.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/edit/edit_common.dart';
import 'package:stash_app_mobile/features/edit/edit_pages.dart';
import 'package:stash_app_mobile/features/player/player_providers.dart';

import '../helpers.dart';

class FakeRepository implements StashRepository {
  final calls = <String, Map<String, dynamic>>{};

  @override
  Future<Scene> updateScene(String id, Map<String, dynamic> changes) async {
    calls['scene'] = changes;
    return Scene(id: id, title: changes['title'] as String? ?? 'unchanged', organized: changes['organized'] == true);
  }

  @override
  Future<List<String>?> sceneUrls(String id) async => null;

  /// Null: a server without a studio URL list.
  List<String>? studioUrlList;
  Object? studioUrlError;

  @override
  Future<List<String>?> studioUrls(String id) async =>
      studioUrlError == null ? studioUrlList : throw studioUrlError!;

  @override
  Future<Studio> updateStudio(String id, Map<String, dynamic> changes) async {
    calls['studio'] = changes;
    return Studio(id: id, name: 'x');
  }

  /// Saving a tag waits for this, if set.
  Completer<void>? tagGate;

  @override
  Future<List<String>?> performerUrls(String id) async => null;

  @override
  Future<Performer> updatePerformer(String id, Map<String, dynamic> changes) async {
    calls['performer'] = changes;
    return Performer(id: id, name: 'x');
  }

  @override
  Future<Tag> updateTag(String id, Map<String, dynamic> changes) async {
    calls['tag'] = changes;
    await tagGate?.future;
    return Tag(id: id, name: 'x');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = FakeRepository();
    container = ProviderContainer(overrides: [stashRepositoryProvider.overrideWithValue(repo), ...testServer]);
    addTearDown(container.dispose);
  });

  /// Opens [page] on top of a home route so saving can pop back.
  Future<void> open(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  const scene = Scene(
    id: 's1',
    title: 'Old title',
    studio: Studio(id: '7', name: 'Studio'),
    performers: [Performer(id: '1', name: 'Alice'), Performer(id: '2', name: 'Bob')],
  );

  testWidgets('scene: sends only changed fields and updates the player', (tester) async {
    container.read(nowPlayingProvider.notifier).state = scene;
    await open(tester, const SceneEditPage(scene: scene));

    await tester.enterText(find.widgetWithText(TextField, 'Old title'), 'New title');
    await tester.tap(find.byTooltip('Clear')); // studio
    await tester.scrollUntilVisible(find.text('Organized'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Organized'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repo.calls['scene'], {'title': 'New title', 'studio_id': null, 'organized': true});
    expect(container.read(nowPlayingProvider)?.title, 'New title');
    expect(find.text('open'), findsOneWidget, reason: 'back on the previous page');
    expect(find.text('Saved'), findsOneWidget);
  });

  group('as a sheet', () {
    Future<void> openSheet(WidgetTester tester, Widget page) async {
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => openEditor(context, ref, page),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('saving closes the sheet', (tester) async {
      await openSheet(tester, const SceneEditPage(scene: scene));
      expect(find.byTooltip('Close'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'Old title'), 'New title');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.calls['scene'], {'title': 'New title'});
      expect(find.text('Save'), findsNothing, reason: 'the sheet is closed');
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets('closing it while it saves leaves the page below open', (tester) async {
      repo.tagGate = Completer();
      await open(
        tester,
        Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => openEditor(context, ref, const TagEditPage(tag: Tag(id: 't', name: 'Old'))),
              child: const Text('edit'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('edit'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Old'), 'New');
      await tester.tap(find.text('Save'));
      await tester.pump();
      final x = find.ancestor(of: find.byIcon(Icons.close), matching: find.byType(IconButton));
      expect(tester.widget<IconButton>(x).onPressed, isNull);

      // Swiped down; the save ends while the sheet still slides out.
      CupertinoSheetRoute.popSheet(tester.element(find.byType(TagEditPage)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      repo.tagGate!.complete();
      await tester.pumpAndSettle();
      expect(repo.calls['tag'], {'name': 'New'});
      expect(find.byType(TagEditPage), findsNothing);
      expect(find.text('edit'), findsOneWidget, reason: 'the page below stays');
    });

    testWidgets('the X closes it without saving', (tester) async {
      await openSheet(tester, const SceneEditPage(scene: scene));
      await tester.enterText(find.widgetWithText(TextField, 'Old title'), 'New title');
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(repo.calls, isEmpty);
      expect(find.text('Save'), findsNothing);
    });
  });

  group('studio URLs', () {
    const studio = Studio(id: '7', name: 'Studio', url: 'http://one');

    testWidgets('the whole list is edited, so the further ones stay', (tester) async {
      repo.studioUrlList = ['http://one', 'http://two'];
      await open(tester, const StudioEditPage(studio: studio));
      expect(find.text('http://two'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Website'), findsNothing);
      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'New name');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.calls['studio'], {'name': 'New name'});
    });

    testWidgets('an older server gets the single one', (tester) async {
      await open(tester, const StudioEditPage(studio: studio));
      await tester.enterText(find.widgetWithText(TextField, 'Website'), 'http://new');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.calls['studio'], {'url': 'http://new'});
    });

    testWidgets('a failed load offers no field that would replace the list', (tester) async {
      repo.studioUrlError = const StashApiException('gone', isNetworkError: true);
      await open(tester, const StudioEditPage(studio: studio));
      expect(find.widgetWithText(TextField, 'Website'), findsNothing);
    });
  });

  testWidgets('saving without changes sends nothing', (tester) async {
    await open(tester, const SceneEditPage(scene: scene));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('performer: country is upper-cased, cleared fields become null', (tester) async {
    await open(
      tester,
      const PerformerEditPage(performer: Performer(id: 'p', name: 'Alice', disambiguation: 'old')),
    );
    await tester.enterText(find.widgetWithText(TextField, 'old'), '');
    await tester.scrollUntilVisible(
      find.widgetWithText(TextField, 'Country code'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.widgetWithText(TextField, 'Country code'), 'de');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.calls['performer'], {'disambiguation': null, 'country': 'DE'});
  });

  testWidgets('tag: an empty name is rejected with a message', (tester) async {
    await open(tester, const TagEditPage(tag: Tag(id: 't', name: 'Beach')));
    await tester.enterText(find.widgetWithText(TextField, 'Beach'), ' ');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.calls, isEmpty);
    expect(find.textContaining('A name is required'), findsOneWidget);
    expect(find.text('Edit tag'), findsOneWidget, reason: 'stays on the form');
  });
}
