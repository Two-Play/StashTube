import 'package:flutter/foundation.dart';

import 'performer.dart';
import 'studio.dart';
import 'tag.dart';

enum DurationFilter {
  any,
  short,
  medium,
  long;

  Map<String, dynamic>? toCriterion() => switch (this) {
        DurationFilter.any => null,
        DurationFilter.short => {'value': 600, 'modifier': 'LESS_THAN'},
        DurationFilter.medium => {'value': 600, 'value2': 1800, 'modifier': 'BETWEEN'},
        DurationFilter.long => {'value': 1800, 'modifier': 'GREATER_THAN'},
      };
}

/// Minimum resolution. Stash compares resolutions by category, so "at least
/// 720p" is "greater than" the category just below it.
enum ResolutionFilter {
  any(null),
  hd('WEB_HD'),
  fullHd('STANDARD_HD'),
  uhd('QUAD_HD');

  const ResolutionFilter(this._above);

  final String? _above;

  Map<String, dynamic>? toCriterion() => _above == null ? null : {'value': _above, 'modifier': 'GREATER_THAN'};
}

/// Adds [criterion] to [criteria] (`SceneFilterType` form) without replacing
/// one with the same [key]: it then goes under `AND`.
void requireCriterion(Map<String, dynamic> criteria, String key, Object criterion) {
  var target = criteria;
  while (target.containsKey(key)) {
    target = target.putIfAbsent('AND', () => <String, dynamic>{}) as Map<String, dynamic>;
  }
  target[key] = criterion;
}

/// User-chosen scene filters (5.4) and tag pages (8.1), mapped to Stash's
/// `SceneFilterType`. Value equality, as it is part of provider keys.
@immutable
class SceneFilter {
  const SceneFilter({
    this.tags = const [],
    this.minStars = 0,
    this.duration = DurationFilter.any,
    this.resolution = ResolutionFilter.any,
    this.savedFilter,
    this.unwatched = false,
    this.performers = const [],
    this.studios = const [],
    this.anyTag = false,
    this.portraitOnly = false,
    this.maxSeconds,
  });

  static const none = SceneFilter();

  /// Scenes must have all of these tags, or with [anyTag] at least one.
  final List<Tag> tags;
  final bool anyTag;

  /// Only scenes never played (Stash's play count is 0).
  final bool unwatched;

  /// Scenes must have all of these performers.
  final List<Performer> performers;

  /// Scenes of any of these studios or their sub-studios (a scene has only
  /// one studio).
  final List<Studio> studios;

  /// Only videos taller than wide (Stash's `orientation` criterion).
  final bool portraitOnly;

  /// At most this long, in seconds; replaces [duration] when set (shorts).
  final int? maxSeconds;

  /// 0 = any rating; 1–5 = at least this many stars.
  final int minStars;
  final DurationFilter duration;
  final ResolutionFilter resolution;

  /// A Stash saved filter's scene filter (5.5), already converted to
  /// `SceneFilterType` form. Combined with the other fields. Compared
  /// shallowly: the map instance comes from the loaded saved filter.
  final Map<String, dynamic>? savedFilter;

  bool get isEmpty =>
      tags.isEmpty &&
      minStars == 0 &&
      duration == DurationFilter.any &&
      resolution == ResolutionFilter.any &&
      savedFilter == null &&
      !unwatched &&
      performers.isEmpty &&
      studios.isEmpty &&
      !portraitOnly &&
      maxSeconds == null;

  /// Number of active criteria, for the filter button badge (saved filters
  /// are shown as their own chip).
  int get activeCount =>
      (unwatched ? 1 : 0) +
      (performers.isEmpty ? 0 : 1) +
      (studios.isEmpty ? 0 : 1) +
      (tags.isEmpty ? 0 : 1) +
      (minStars == 0 ? 0 : 1) +
      (duration == DurationFilter.any ? 0 : 1) +
      (resolution == ResolutionFilter.any ? 0 : 1);

  /// The [savedFilter] and the picked criteria together. A criterion in both
  /// must hold twice: the picked one then goes under `AND`.
  Map<String, dynamic> toCriteria() {
    final criteria = <String, dynamic>{...?savedFilter};
    for (final MapEntry(:key, :value) in toOwnCriteria().entries) {
      requireCriterion(criteria, key, value as Object);
    }
    return criteria;
  }

  /// The criteria picked in the app, without the [savedFilter]'s.
  Map<String, dynamic> toOwnCriteria() => {
        if (tags.isNotEmpty)
          'tags': {
            'value': [for (final t in tags) t.id],
            'modifier': anyTag ? 'INCLUDES' : 'INCLUDES_ALL',
            'depth': 0,
          },
        if (unwatched) 'play_count': {'value': 0, 'modifier': 'EQUALS'},
        // `MultiCriterionInput`: performers have no depth.
        if (performers.isNotEmpty)
          'performers': {'value': [for (final p in performers) p.id], 'modifier': 'INCLUDES_ALL'},
        if (studios.isNotEmpty)
          'studios': {'value': [for (final s in studios) s.id], 'modifier': 'INCLUDES', 'depth': -1},
        if (minStars > 0) 'rating100': {'value': minStars * 20 - 1, 'modifier': 'GREATER_THAN'},
        'duration': ?(maxSeconds == null
            ? duration.toCriterion()
            : {'value': maxSeconds! + 1, 'modifier': 'LESS_THAN'}),
        'resolution': ?resolution.toCriterion(),
        if (portraitOnly) 'orientation': {'value': ['PORTRAIT']},
      };

  SceneFilter copyWith({
    List<Tag>? tags,
    int? minStars,
    DurationFilter? duration,
    ResolutionFilter? resolution,
    Map<String, dynamic>? savedFilter,
    bool clearSavedFilter = false,
    bool? unwatched,
    List<Performer>? performers,
    List<Studio>? studios,
    bool? anyTag,
    bool? portraitOnly,
    int? maxSeconds,
  }) =>
      SceneFilter(
        tags: tags ?? this.tags,
        minStars: minStars ?? this.minStars,
        duration: duration ?? this.duration,
        resolution: resolution ?? this.resolution,
        savedFilter: clearSavedFilter ? null : (savedFilter ?? this.savedFilter),
        unwatched: unwatched ?? this.unwatched,
        performers: performers ?? this.performers,
        studios: studios ?? this.studios,
        anyTag: anyTag ?? this.anyTag,
        portraitOnly: portraitOnly ?? this.portraitOnly,
        maxSeconds: maxSeconds ?? this.maxSeconds,
      );

  @override
  bool operator ==(Object other) =>
      other is SceneFilter &&
      listEquals([for (final t in tags) t.id], [for (final t in other.tags) t.id]) &&
      other.minStars == minStars &&
      other.duration == duration &&
      other.resolution == resolution &&
      mapEquals(other.savedFilter, savedFilter) &&
      other.unwatched == unwatched &&
      listEquals([for (final p in performers) p.id], [for (final p in other.performers) p.id]) &&
      listEquals([for (final s in studios) s.id], [for (final s in other.studios) s.id]) &&
      other.anyTag == anyTag &&
      other.portraitOnly == portraitOnly &&
      other.maxSeconds == maxSeconds;

  @override
  int get hashCode => Object.hash(
        Object.hashAll([for (final t in tags) t.id]),
        minStars,
        duration,
        resolution,
        savedFilter == null ? null : Object.hashAllUnordered(savedFilter!.keys),
        unwatched,
        Object.hashAll([for (final p in performers) p.id]),
        Object.hashAll([for (final s in studios) s.id]),
        anyTag,
        portraitOnly,
        maxSeconds,
      );
}
