import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_mobile/data/models/saved_filter.dart';
import 'package:stash_app_mobile/data/models/studio.dart';
import 'package:stash_app_mobile/data/models/performer.dart';
import 'package:stash_app_mobile/data/models/scene_filter.dart';
import 'package:stash_app_mobile/data/models/tag.dart';
import '../fixtures.dart';

void main() {
  test('converts the web UI criterion format to SceneFilterType', () {
    final result = convertSavedSceneFilter({
      'tags': {
        'modifier': 'INCLUDES_ALL',
        'value': {
          'items': [
            {'id': '1', 'label': 'Outdoor'},
            {'id': '2', 'label': 'Beach'},
          ],
          'excluded': [
            {'id': '3', 'label': 'Rain'},
          ],
          'depth': 0,
        },
      },
      'rating100': {
        'modifier': 'GREATER_THAN',
        'value': {'value': 60, 'value2': null},
      },
      'duration': {
        'modifier': 'BETWEEN',
        'value': {'value': 600, 'value2': 1800},
      },
      'performers': {
        'modifier': 'INCLUDES',
        'value': [
          {'id': '9', 'label': 'Alice'},
        ],
      },
      'organized': {'modifier': 'EQUALS', 'value': 'true'},
      'resolution': {'modifier': 'GREATER_THAN', 'value': '1080p'},
      'title': {'modifier': 'INCLUDES', 'value': 'sunset'},
      'studios': {'modifier': 'IS_NULL', 'value': null},
    });

    expect(result.unsupported, isEmpty);
    expect(result.filter, {
      'tags': {
        'value': ['1', '2'],
        'excludes': ['3'],
        'modifier': 'INCLUDES_ALL',
        'depth': 0,
      },
      'rating100': {'value': 60, 'modifier': 'GREATER_THAN'},
      'duration': {'value': 600, 'value2': 1800, 'modifier': 'BETWEEN'},
      'performers': {
        'value': ['9'],
        'modifier': 'INCLUDES',
      },
      'organized': true,
      'resolution': {'value': 'FULL_HD', 'modifier': 'GREATER_THAN'},
      'title': {'value': 'sunset', 'modifier': 'INCLUDES'},
      'studios': {'value': <String>[], 'modifier': 'IS_NULL'},
    });
  });

  test('reports criteria it cannot convert instead of sending them', () {
    final result = convertSavedSceneFilter({
      'phash_distance': {'modifier': 'EQUALS', 'value': {'unknown': true}},
      'broken': 'not a criterion',
    });
    expect(result.filter, isEmpty);
    expect(result.unsupported, ['phash_distance', 'broken']);
  });

  test('IS_NULL gets a value of the criterion\'s type; criteria the schema rejects are reported', () {
    final result = convertSavedSceneFilter({
      'rating100': {'modifier': 'IS_NULL', 'value': null},
      'title': {'modifier': 'NOT_NULL', 'value': null},
      'organized': {'modifier': 'EQUALS', 'value': 'maybe'},
      'not_in_schema': {'modifier': 'EQUALS', 'value': 'x'},
    });
    expect(result.filter, {
      'rating100': {'value': 0, 'modifier': 'IS_NULL'},
      'title': {'value': '', 'modifier': 'NOT_NULL'},
    });
    expect(result.unsupported, ['organized', 'not_in_schema']);
  });

  test('SavedFilter reads name, search and sort', () {
    final filter = savedFilterFrom({
      'id': '4',
      'name': 'Best of',
      'find_filter': {'q': 'beach', 'sort': 'rating', 'direction': 'DESC'},
      'object_filter': {
        'rating100': {
          'modifier': 'GREATER_THAN',
          'value': {'value': 80},
        },
      },
    });
    expect(filter.name, 'Best of');
    expect(filter.search, 'beach');
    expect(filter.sort, 'rating');
    expect(filter.direction, 'DESC');
    expect(filter.sceneFilter.keys, ['rating100']);
  });

  test('a filter saved by the app is in the web UI format and reads back the same', () {
    const filter = SceneFilter(
      tags: [Tag(id: '1', name: 'Outdoor'), Tag(id: '2', name: 'Morning')],
      minStars: 4,
      duration: DurationFilter.medium,
      resolution: ResolutionFilter.hd,
    );
    final saved = toSavedSceneFilter(filter.toCriteria(), labels: {
      'tags': {for (final t in filter.tags) t.id: t.name},
    });
    expect(saved['tags'], {
      'modifier': 'INCLUDES_ALL',
      'value': {
        'items': [
          {'id': '1', 'label': 'Outdoor'},
          {'id': '2', 'label': 'Morning'},
        ],
        'excluded': <Object>[],
        'depth': 0,
      },
    });
    expect(saved['rating100'], {
      'modifier': 'GREATER_THAN',
      'value': {'value': 79},
    });
    expect(saved['duration'], {
      'modifier': 'BETWEEN',
      'value': {'value': 600, 'value2': 1800},
    });
    expect(saved['resolution'], {'modifier': 'GREATER_THAN', 'value': '540p'});

    final back = convertSavedSceneFilter(saved);
    expect(back.unsupported, isEmpty);
    expect(back.filter, filter.toCriteria());
  });

  test('unwatched, performers and studios are saved in the web UI format and read back', () {
    // The same id in all three: labels must not mix them up.
    const filter = SceneFilter(
      unwatched: true,
      tags: [Tag(id: '3', name: 'Outdoor')],
      performers: [Performer(id: '3', name: 'Ada')],
      studios: [Studio(id: '3', name: 'Blender')],
    );
    final saved = toSavedSceneFilter(filter.toCriteria(), labels: {
      'tags': {'3': 'Outdoor'},
      'performers': {'3': 'Ada'},
      'studios': {'3': 'Blender'},
    });
    String label(String key) => ((saved[key] as Map)['value'] as Map)['items'][0]['label'] as String;
    expect([label('tags'), label('performers'), label('studios')], ['Outdoor', 'Ada', 'Blender']);
    expect(saved['play_count'], {
      'modifier': 'EQUALS',
      'value': {'value': 0},
    });

    final back = convertSavedSceneFilter(saved);
    expect(back.unsupported, isEmpty);
    expect(back.filter, filter.toCriteria());
  });

  group('extending a saved filter', () {
    Map<String, dynamic> all(List<String> ids, {String modifier = 'INCLUDES_ALL', List<String> excluded = const []}) => {
      'modifier': modifier,
      'value': {
        'items': [for (final id in ids) {'id': id, 'label': 'Label $id'}],
        'excluded': [for (final id in excluded) {'id': id, 'label': 'Label $id'}],
        'depth': 0,
      },
    };

    test('keeps what the app does not know, and the names', () {
      final base = {
        'something_new': {'modifier': 'EQUALS', 'value': {'weird': 1}},
        'tags': all(['1'], excluded: ['8']),
      };
      final result = extendSavedFilter(base, {
        'tags': all(['1', '2']),
        'rating100': {'modifier': 'GREATER_THAN', 'value': {'value': 79}},
      });
      expect(result['something_new'], base['something_new']);
      expect(result['tags'], all(['1', '2'], excluded: ['8']));
      expect(result['rating100'], isNotNull);
    });

    test('the same criterion twice is no conflict', () {
      final rating = {'modifier': 'GREATER_THAN', 'value': {'value': 79}};
      expect(extendSavedFilter({'rating100': rating}, {'rating100': rating}), {'rating100': rating});
    });

    test('refuses what one criterion cannot say', () {
      void refused(String key, Object base, Object added) => expect(
        () => extendSavedFilter({key: base}, {key: added}),
        throwsA(isA<SavedFilterConflict>().having((e) => e.criteria, 'criteria', [key])),
      );
      refused('tags', all(['1', '2'], modifier: 'INCLUDES'), all(['3']));
      refused('tags', all(['1'], modifier: 'EXCLUDES'), all(['3']));
      refused('studios', all(['1'], modifier: 'INCLUDES'), all(['3'], modifier: 'INCLUDES'));
      refused(
        'rating100',
        {'modifier': 'LESS_THAN', 'value': {'value': 40}},
        {'modifier': 'GREATER_THAN', 'value': {'value': 79}},
      );
    });
  });
}
