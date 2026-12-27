import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/core/pagination/paging_mode.dart';
import 'package:stash_app_mobile/data/models/image_item.dart';
import 'package:stash_app_mobile/data/models/list_queries.dart';
import 'package:stash_app_mobile/data/models/page_result.dart';
import 'package:stash_app_mobile/data/providers.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/library/image_actions.dart';
import 'package:stash_app_mobile/features/library/image_viewer_page.dart';

import '../../helpers.dart';

/// A gallery of 60 images: i0, i1, ...
class _Repository implements StashRepository {
  @override
  Future<PageResult<ImageItem>> findImages(ImageQuery query, {int page = 1, int perPage = 24}) async => PageResult(
    items: [for (var i = (page - 1) * perPage; i < page * perPage && i < 60; i++) ImageItem(id: 'i$i', title: 'Image $i')],
    totalCount: 60,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Chapters count a gallery's images in file order, whatever the list
/// shows and however it is paged.
void main() {
  final query = ImageQuery(sort: ImageSort.path, galleryId: 'g1');
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester, PagingMode mode, void Function(BuildContext, WidgetRef) onTap) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        ...testServer,
        sharedPreferencesProvider.overrideWithValue(prefs),
        stashRepositoryProvider.overrideWithValue(_Repository()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(pagingModeProvider.notifier).set(mode);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(onPressed: () => onTap(context, ref), child: const Text('go')),
          ),
        ),
      ),
    ));
  }

  for (final mode in PagingMode.values) {
    // No list is on screen (the grid shows a filtered one): it must not be
    // thrown away while its pages load.
    testWidgets('a chapter opens its image ($mode)', (tester) async {
      await pump(tester, mode, (context, ref) => openImageViewerAt(context, ref, query, 50));
      await tester.tap(find.text('go'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final viewer = tester.widget<ImageViewerPage>(find.byType(ImageViewerPage));
      final items = container.read(imageListProvider(query)).value!.items;
      expect(items[viewer.initialIndex].id, 'i50');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 3));
    });
  }

  testWidgets('a new chapter counts the pages before the shown one', (tester) async {
    await pump(
      tester,
      PagingMode.pages,
      (context, ref) => showImageMenu(
        context,
        ref,
        image: const ImageItem(id: 'i26', title: 'Image 26'),
        query: query,
        index: 2,
        onDeleted: () {},
      ),
    );
    container.listen(imageListProvider(query), (_, _) {});
    await container.read(imageListProvider(query).future);
    await container.read(imageListProvider(query).notifier).goToPage(2);
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start a chapter here'));
    await tester.pumpAndSettle();
    expect(find.text('New chapter at image 27'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 3));
  });

  testWidgets('no chapter from a searched list', (tester) async {
    await pump(
      tester,
      PagingMode.infinite,
      (context, ref) => showImageMenu(
        context,
        ref,
        image: const ImageItem(id: 'i1', title: 'Image 1'),
        query: query.copyWith(search: 'x'),
        index: 0,
        onDeleted: () {},
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('Use as gallery cover'), findsOneWidget);
    expect(find.text('Start a chapter here'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 3));
  });
}
