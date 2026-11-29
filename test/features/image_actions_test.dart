import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_mobile/data/models/image_details.dart';
import 'package:stash_app_mobile/data/models/image_item.dart';
import 'package:stash_app_mobile/data/models/list_queries.dart';
import 'package:stash_app_mobile/data/models/page_result.dart';
import 'package:stash_app_mobile/data/providers.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/library/image_actions.dart';

import '../helpers.dart';

/// Two images in gallery g1; records every change.
class _Repository implements StashRepository {
  final updates = <(String, Map<String, dynamic>)>[];
  final deleted = <String>[];
  final covers = <String>[];
  final chapters = <(String, int)>[];
  int o = 2;

  @override
  Future<PageResult<ImageItem>> findImages(ImageQuery query, {int page = 1, int perPage = 24}) async => PageResult(
    items: [
      for (final id in ['1', '2'])
        if (!deleted.contains(id)) ImageItem(id: id, title: 'Image $id'),
    ],
    totalCount: 2 - deleted.length,
  );

  @override
  Future<ImageDetails> findImageDetails(String id) async =>
      ImageDetails(id: id, title: 'Image $id', oCounter: o, photographer: 'Ann');

  @override
  Future<void> updateImage(String id, Map<String, dynamic> changes) async => updates.add((id, changes));

  @override
  Future<int> addImageO(String id) async => ++o;

  @override
  Future<int> removeImageO(String id) async => --o;

  @override
  Future<void> deleteImages(List<String> ids, {required bool deleteFiles}) async => deleted.addAll(ids);

  @override
  Future<void> setGalleryCover(String galleryId, String imageId) async => covers.add(imageId);

  @override
  Future<void> createGalleryChapter({required String galleryId, required String title, required int imageIndex}) async =>
      chapters.add((title, imageIndex));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _rateFour = 'Rate 4 stars';

void main() {
  late _Repository repo;
  late ProviderContainer container;
  final query = ImageQuery(sort: ImageSort.path, galleryId: 'g1');
  const image = ImageItem(id: '1', title: 'Image 1');
  var deletedCalls = 0;

  Future<void> pump(WidgetTester tester) async {
    repo = _Repository();
    deletedCalls = 0;
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [stashRepositoryProvider.overrideWithValue(repo), ...testServer],
    );
    addTearDown(container.dispose);
    container.listen(imageListProvider(query), (_, _) {});
    await container.read(imageListProvider(query).future);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => showImageMenu(
                context,
                ref,
                image: image,
                query: query,
                index: 0,
                onDeleted: () => deletedCalls++,
              ),
              child: const Text('menu'),
            ),
          ),
        ),
      ),
    ));
  }

  /// Lets the image details' 2-minute cache run out, so no timer is left.
  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 3));
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.text('menu'));
    await tester.pumpAndSettle();
  }

  testWidgets('rates the image at once and saves the rating', (tester) async {
    await pump(tester);
    await openMenu(tester);
    await tester.tap(find.text('Rate this image'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(_rateFour));
    await tester.pumpAndSettle();
    expect(repo.updates.single, isA<(String, Map<String, dynamic>)>());
    expect(repo.updates.single.$2, {'rating100': 80});
    expect(container.read(imageEditsProvider)['1']?.stars, 4);
    expect(container.read(imageListProvider(query)).value!.items.first.rating100, 80);
    await finish(tester);
  });

  testWidgets('counts O\'s up and down', (tester) async {
    await pump(tester);
    await openMenu(tester);
    await tester.tap(find.text('O-counter'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byTooltip('Add O'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove one O'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('in a gallery: cover and a chapter at the image', (tester) async {
    await pump(tester);
    await openMenu(tester);
    await tester.tap(find.text('Use as gallery cover'));
    await tester.pumpAndSettle();
    expect(repo.covers, ['1']);
    expect(find.text('Gallery cover changed'), findsOneWidget);

    await openMenu(tester);
    await tester.tap(find.text('Start a chapter here'));
    await tester.pumpAndSettle();
    expect(find.text('New chapter at image 1'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Sunrise');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(repo.chapters, [('Sunrise', 1)]);
    await finish(tester);
  });

  testWidgets('edits the details and saves only the changes', (tester) async {
    await pump(tester);
    await openMenu(tester);
    await tester.tap(find.text('Edit image'));
    await tester.pumpAndSettle();
    expect(find.text('Edit image'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Image 1'), 'Morning');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(repo.updates.single.$2, {'title': 'Morning'});
    await finish(tester);
  });

  testWidgets('deletes after asking and drops the image from the list', (tester) async {
    await pump(tester);
    await openMenu(tester);
    await tester.ensureVisible(find.text('Delete image'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete image'));
    await tester.pumpAndSettle();
    expect(find.text('Delete image?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(repo.deleted, ['1']);
    expect(deletedCalls, 1);
    expect(container.read(imageListProvider(query)).value!.items.map((i) => i.id), ['2']);
    expect(find.text('Image deleted'), findsOneWidget);
    await finish(tester);
  });
}
