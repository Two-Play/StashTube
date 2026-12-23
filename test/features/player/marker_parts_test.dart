import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_mobile/data/models/scene_details.dart';
import 'package:stash_app_mobile/data/models/tag.dart';
import 'package:stash_app_mobile/features/player/marker_parts.dart';

SceneMarker m(String id, double at, {double? end, String tag = 't', List<String> others = const []}) => SceneMarker(
      id: id,
      title: id,
      seconds: at,
      endSeconds: end,
      tag: Tag(id: tag, name: tag),
      otherTagIds: others,
    );

List<(double, double)> parts(List<SceneMarker> markers, {double duration = 0}) =>
    [for (final p in reelParts(markers, duration: duration)) (p.start, p.end)];

List<(double, double)> skips(List<SceneMarker> markers, {Set<String> ids = const {'intro'}, double duration = 0}) =>
    [for (final s in skipSegments(markers, ids, duration: duration)) (s.start, s.end)];

void main() {
  group('reel parts', () {
    test('a range plays to its end, a moment 20 s', () {
      expect(parts([m('b', 100), m('a', 10, end: 15)]), [(10, 15), (100, 120)]);
    });

    test('a moment stops at the next marker and at the end of the scene', () {
      expect(parts([m('a', 10), m('b', 18), m('c', 95)], duration: 100), [(10, 18), (18, 38), (95, 100)]);
    });

    test('markers at the same second make one part', () {
      expect(parts([m('a', 10), m('b', 10)]), [(10, 30)]);
    });

    test('overlapping ranges play nothing twice', () {
      expect(parts([m('a', 10, end: 40), m('b', 20, end: 30), m('c', 35, end: 50)]), [(10, 40), (40, 50)]);
    });

    test('a marker at the very end is no part', () {
      expect(parts([m('a', 99.5)], duration: 100), isEmpty);
    });
  });

  group('skip segments', () {
    test('to the end of a range', () {
      expect(skips([m('a', 0, end: 30, tag: 'intro'), m('b', 10)]), [(0, 30)]);
    });

    test('without an end to the next marker, and none without either', () {
      expect(skips([m('a', 5, tag: 'intro'), m('b', 40)]), [(5, 40)]);
      expect(skips([m('a', 5, tag: 'intro')], duration: 100), isEmpty);
    });

    test('a further tag counts, other tags and no chosen tags do not', () {
      expect(skips([m('a', 5, end: 9, others: ['intro'])]), [(5, 9)]);
      expect(skips([m('a', 5, end: 9)]), isEmpty);
      expect(skips([m('a', 5, end: 9, tag: 'intro')], ids: const {}), isEmpty);
    });

    test('overlapping and adjoining ones are one segment', () {
      expect(
        skips([m('a', 0, end: 10, tag: 'intro'), m('b', 10, end: 20, tag: 'intro'), m('c', 15, end: 18, tag: 'intro')]),
        [(0, 20)],
      );
    });

    test('the last second offers no button', () {
      const segment = SkipSegment(id: 'a', start: 5, end: 20);
      expect(segment.contains(5), isTrue);
      expect(segment.contains(18.9), isTrue);
      expect(segment.contains(19), isFalse);
      expect(segment.contains(4), isFalse);
    });
  });
}
