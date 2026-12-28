import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_mobile/data/models/tag.dart';
import 'package:stash_app_mobile/features/tags/tags_page.dart';

import '../helpers.dart';

void main() {
  testWidgets('a screen reader can open a tag', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(ProviderScope(
      overrides: [...testServer],
      child: const MaterialApp(
        home: Center(
          child: SizedBox(width: 200, height: 120, child: TagTile(tag: Tag(id: 't', name: 'Beach', sceneCount: 2))),
        ),
      ),
    ));
    expect(
      tester.getSemantics(find.byType(TagTile)),
      isSemantics(label: 'Beach, 2 scenes', isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });
}
