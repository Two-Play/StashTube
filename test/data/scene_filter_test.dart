import 'package:stash_app_mobile/core/api/stash_schema.graphql.dart';
import 'package:stash_app_mobile/data/models/json.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_mobile/data/models/list_queries.dart';
import 'package:stash_app_mobile/data/models/scene_filter.dart';
import 'package:stash_app_mobile/data/models/studio.dart';
import 'package:stash_app_mobile/data/models/performer.dart';
import 'package:stash_app_mobile/data/models/tag.dart';
import '../fixtures.dart';

void main() {
  const a = Tag(id: '1', name: 'Outdoor');
  const b = Tag(id: '2', name: 'Beach');

  test('Tag reads image and scene count', () {
    final tag = tagFrom({'id': '5', 'name': 'Sunset', 'image_path': 'http://s/t', 'scene_count': 12});
    expect(tag.imageUrl, 'http://s/t');
    expect(tag.sceneCount, 12);
  });

  test('empty filter adds no criteria', () {
    expect(SceneFilter.none.toCriteria(), isEmpty);
    expect(SceneFilter.none.isEmpty, isTrue);
    expect(SceneQuery().toSceneFilter(), isNull);
  });

  test('maps every option to SceneFilterType', () {
    const filter = SceneFilter(
      tags: [a, b],
      minStars: 4,
      duration: DurationFilter.medium,
      resolution: ResolutionFilter.fullHd,
    );
    expect(filter.activeCount, 4);
    expect(filter.toCriteria(), {
      'tags': {
        'value': ['1', '2'],
        'modifier': 'INCLUDES_ALL',
        'depth': 0,
      },
      'rating100': {'value': 79, 'modifier': 'GREATER_THAN'},
      'duration': {'value': 600, 'value2': 1800, 'modifier': 'BETWEEN'},
      'resolution': {'value': 'STANDARD_HD', 'modifier': 'GREATER_THAN'},
    });
  });

  test('combines with channel filters and a saved filter', () {
    final query = SceneQuery(
      performerId: '9',
      filter: const SceneFilter(tags: [a], savedFilter: {'organized': true}),
    );
    final criteria = query.toSceneFilter()!;
    expect(criteria.keys, containsAll(['performers', 'tags', 'organized']));
  });

  test('value equality (tags compared by id), used for provider keys', () {
    expect(const SceneFilter(tags: [a]), const SceneFilter(tags: [Tag(id: '1', name: '')]));
    expect(const SceneFilter(tags: [a]).hashCode, const SceneFilter(tags: [Tag(id: '1', name: '')]).hashCode);
    expect(const SceneFilter(minStars: 3), isNot(const SceneFilter(minStars: 4)));
    expect(SceneQuery(filter: const SceneFilter(minStars: 3)), SceneQuery(filter: const SceneFilter(minStars: 3)));
  });

  test('copyWith keeps or clears the saved filter', () {
    const saved = SceneFilter(savedFilter: {'organized': true}, minStars: 2);
    expect(saved.copyWith(minStars: 5).savedFilter, isNotNull);
    expect(saved.copyWith(clearSavedFilter: true).savedFilter, isNull);
  });

  const ada = Performer(id: '7', name: 'Ada');
  const studio = Studio(id: '2', name: 'Blender');

  test('maps unwatched, performers and studios', () {
    const filter = SceneFilter(unwatched: true, performers: [ada], studios: [studio]);
    expect(filter.activeCount, 3);
    expect(filter.isEmpty, isFalse);
    expect(filter.toCriteria(), {
      'play_count': {'value': 0, 'modifier': 'EQUALS'},
      'performers': {
        'value': ['7'],
        'modifier': 'INCLUDES_ALL',
      },
      'studios': {
        'value': ['2'],
        'modifier': 'INCLUDES',
        'depth': -1,
      },
    });
    expect(filter, const SceneFilter(unwatched: true, performers: [Performer(id: '7', name: '')], studios: [studio]));
    expect(filter, isNot(const SceneFilter(unwatched: true, studios: [studio])));
    expect(filter.copyWith(unwatched: false, performers: const [], studios: const []), SceneFilter.none);
  });

  test("a page's own criteria don't replace the filter's", () {
    const filter = SceneFilter(unwatched: true, performers: [ada], studios: [studio]);
    final criteria = SceneQuery(performerId: '9', studioId: '4', playedOnly: true, filter: filter).toSceneFilter()!;
    expect((criteria['performers'] as Map)['value'], ['7']);
    expect((criteria['studios'] as Map)['value'], ['2']);
    expect((criteria['play_count'] as Map)['modifier'], 'EQUALS');
    final and = criteria['AND'] as Map;
    expect((and['performers'] as Map)['value'], ['9']);
    expect((and['studios'] as Map)['value'], ['4']);
    expect((and['play_count'] as Map)['modifier'], 'GREATER_THAN');
  });

  test("picked criteria don't replace the saved filter's", () {
    const saved = {
      'tags': {'value': ['5'], 'modifier': 'INCLUDES'},
      'organized': true,
    };
    const filter = SceneFilter(tags: [Tag(id: '3', name: 'x')], minStars: 4, savedFilter: saved);
    final criteria = filter.toCriteria();
    expect(criteria['tags'], saved['tags']);
    expect(criteria['organized'], true);
    expect(criteria['rating100'], isNotNull);
    expect(((criteria['AND'] as Map)['tags'] as Map)['value'], ['3']);
    expect(saved, hasLength(2), reason: 'the saved filter itself is unchanged');
    // With a page's own tag on top, all three count.
    final page = SceneQuery(tagId: '9', filter: filter).toSceneFilter()!;
    expect(fitsInput(page, Input$SceneFilterType.fromJson, (i) => i.toJson()), isTrue);
    expect('$page', allOf(contains('[5]'), contains('[3]'), contains('[9]')));
  });

  test('unorganized only', () {
    expect(SceneQuery(unorganizedOnly: true).toSceneFilter(), {'organized': false});
    expect(SceneQuery(unorganizedOnly: true), isNot(SceneQuery()));
  });
}
