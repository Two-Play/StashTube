import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;

import 'scene_filter.dart';

/// Sort orders offered for scene lists, mapped to Stash `FindFilterType.sort`.
enum SceneSort {
  recentlyAdded('created_at'),
  newest('date'),
  random('random'),
  topRated('rating'),
  longest('duration'),
  shortest('duration', direction: 'ASC'),
  mostPlayed('play_count'),
  lastPlayed('last_played_at'),
  title('title', direction: 'ASC'),

  /// Order within a group (playlist); only meaningful with a group filter.
  groupOrder('group_scene_number', direction: 'ASC');

  const SceneSort(this.field, {this.direction = 'DESC'});

  final String field;
  final String direction;

  /// Sorts offered in general scene feeds.
  static const feed = [recentlyAdded, newest, random, topRated, longest, shortest, mostPlayed, lastPlayed, title];

  /// Sorts offered on performer, studio and tag pages.
  static const channel = [newest, recentlyAdded, topRated, random, longest, shortest];

  /// A saved sort may omit the direction or use one the feed doesn't offer.
  static SceneSort? fromSavedFilter(String? field, String? direction) {
    if (field == null) return null;
    if (field.startsWith('random')) return random;
    final matches = values.where((s) => s.field == field);
    return matches.where((s) => s.direction == direction).firstOrNull ?? matches.firstOrNull;
  }
}

enum PerformerSort {
  name('name'),
  mostScenes('scenes_count'),
  favorites('name'),
  random('random');

  const PerformerSort(this.field);

  final String field;
}

enum ImageSort {
  recentlyAdded('created_at'),
  newest('date'),
  random('random'),
  topRated('rating'),
  title('title'),

  /// File order, used inside galleries.
  path('path');

  const ImageSort(this.field);

  final String field;

  /// Sorts offered for all images (not within a gallery).
  static const browse = [recentlyAdded, newest, random, topRated, title];
}

enum MarkerSort {
  recentlyAdded('created_at'),
  random('random'),
  title('title');

  const MarkerSort(this.field);

  final String field;
}

enum GallerySort {
  recentlyAdded('created_at'),
  newest('date'),
  random('random'),
  mostImages('images_count'),
  title('title');

  const GallerySort(this.field);

  final String field;
}

int newRandomSeed() => Random().nextInt(1 << 30);

/// [time] as Stash's timestamp criteria take it: RFC 3339 in UTC, whole
/// seconds.
String stashTimestamp(DateTime time) => '${time.toUtc().toIso8601String().split('.').first.replaceAll('Z', '')}Z';

/// Arguments for a paginated scene list. Used as a provider family key, so it
/// implements value equality.
class SceneQuery {
  SceneQuery({
    this.sort = SceneSort.recentlyAdded,
    this.search,
    this.performerId,
    this.studioId,
    this.excludeSceneId,
    this.inProgressOnly = false,
    this.favoritePerformersOnly = false,
    this.includeSubStudios = false,
    this.filter = SceneFilter.none,
    this.groupId,
    this.playedOnly = false,
    this.createdAfter,
    this.tagId,
    this.unorganizedOnly = false,
    int? seed,
  }) : seed = seed ?? (sort == SceneSort.random ? newRandomSeed() : 0);

  /// Home shelf "New from favorites"; shared so it can be invalidated after
  /// favorites change.
  factory SceneQuery.newFromFavorites() =>
      SceneQuery(sort: SceneSort.recentlyAdded, favoritePerformersOnly: true);

  final SceneSort sort;
  final String? search;
  final String? performerId;
  final String? studioId;

  /// Filtered out client-side, e.g. the scene currently playing in "Up next".
  final String? excludeSceneId;

  /// Only scenes with a saved resume position ("Continue watching").
  final bool inProgressOnly;

  /// Only scenes with at least one favorite performer.
  final bool favoritePerformersOnly;

  /// With [studioId]: also scenes of its sub-studios (at any depth).
  final bool includeSubStudios;

  /// Tags, rating, duration, resolution and saved filters.
  final SceneFilter filter;

  /// Only scenes of this group (playlist).
  final String? groupId;

  /// Only scenes that were played at least once (history).
  final bool playedOnly;

  /// Only scenes added to Stash after this time ("new since your last
  /// visit", NOTIF-1).
  final DateTime? createdAfter;

  /// Only scenes with this tag (the tag page), on top of [filter]'s tags,
  /// so the filter sheet can't remove it.
  final String? tagId;

  /// Only scenes not marked organized (the clean-up stack).
  final bool unorganizedOnly;

  /// Seed for [SceneSort.random] so that pages are stable while scrolling.
  /// Always 0 for other sorts, so equal queries map to the same provider.
  final int seed;

  String get sortField => sort == SceneSort.random ? 'random_$seed' : sort.field;

  String get direction => sort.direction;

  Map<String, dynamic>? toSceneFilter() {
    final criteria = filter.toCriteria();
    // The page's own criteria come on top of the filter's: the filter sheet
    // or a saved filter may use the same one (e.g. performers on a channel).
    void require(String key, Object criterion) {
      var target = criteria;
      while (target.containsKey(key)) {
        target = target.putIfAbsent('AND', () => <String, dynamic>{}) as Map<String, dynamic>;
      }
      target[key] = criterion;
    }

    if (performerId != null) require('performers', {'value': [performerId], 'modifier': 'INCLUDES'});
    if (studioId != null) {
      require('studios', {
        'value': [studioId],
        'modifier': 'INCLUDES',
        'depth': includeSubStudios ? -1 : 0,
      });
    }
    if (inProgressOnly) require('resume_time', {'value': 0, 'modifier': 'GREATER_THAN'});
    if (favoritePerformersOnly) require('performer_favorite', true);
    if (groupId != null) require('groups', {'value': [groupId], 'modifier': 'INCLUDES'});
    if (playedOnly) require('play_count', {'value': 0, 'modifier': 'GREATER_THAN'});
    if (createdAfter case final after?) {
      require('created_at', {'value': stashTimestamp(after), 'modifier': 'GREATER_THAN'});
    }
    if (unorganizedOnly) require('organized', false);
    if (tagId case final tag?) _addTag(criteria, tag);
    return criteria.isEmpty ? null : criteria;
  }

  /// Adds [tag] as a required tag: into the filter's "all of" tags, or, if
  /// the tags criterion means something else (any of, a saved filter's
  /// excludes), as a criterion of its own under `AND`.
  static void _addTag(Map<String, dynamic> criteria, String tag) {
    final existing = criteria['tags'];
    if (existing == null) {
      criteria['tags'] = {'value': [tag], 'modifier': 'INCLUDES_ALL', 'depth': 0};
      return;
    }
    if (existing is Map && existing['modifier'] == 'INCLUDES_ALL' && existing['value'] is List) {
      criteria['tags'] = {
        ...existing,
        'value': {...(existing['value'] as List), tag}.toList(),
      };
      return;
    }
    var target = criteria;
    while (target.containsKey('tags')) {
      target = target.putIfAbsent('AND', () => <String, dynamic>{}) as Map<String, dynamic>;
    }
    target['tags'] = {'value': [tag], 'modifier': 'INCLUDES_ALL', 'depth': 0};
  }

  SceneQuery copyWith({SceneSort? sort, SceneFilter? filter, String? search, bool clearSearch = false}) => SceneQuery(
        sort: sort ?? this.sort,
        search: clearSearch ? null : (search ?? this.search),
        performerId: performerId,
        studioId: studioId,
        excludeSceneId: excludeSceneId,
        inProgressOnly: inProgressOnly,
        favoritePerformersOnly: favoritePerformersOnly,
        includeSubStudios: includeSubStudios,
        filter: filter ?? this.filter,
        groupId: groupId,
        playedOnly: playedOnly,
        createdAfter: createdAfter,
        tagId: tagId,
        unorganizedOnly: unorganizedOnly,
        // Picking a sort again (e.g. "Shuffle") starts a fresh shuffle.
        seed: sort == null ? seed : null,
      );

  @override
  bool operator ==(Object other) =>
      other is SceneQuery &&
      other.sort == sort &&
      other.search == search &&
      other.performerId == performerId &&
      other.studioId == studioId &&
      other.excludeSceneId == excludeSceneId &&
      other.inProgressOnly == inProgressOnly &&
      other.favoritePerformersOnly == favoritePerformersOnly &&
      other.includeSubStudios == includeSubStudios &&
      other.filter == filter &&
      other.groupId == groupId &&
      other.playedOnly == playedOnly &&
      other.createdAfter == createdAfter &&
      other.tagId == tagId &&
      other.unorganizedOnly == unorganizedOnly &&
      other.seed == seed;

  @override
  int get hashCode => Object.hash(
        sort,
        search,
        performerId,
        studioId,
        excludeSceneId,
        inProgressOnly,
        favoritePerformersOnly,
        includeSubStudios,
        filter,
        groupId,
        playedOnly,
        createdAfter,
        tagId,
        unorganizedOnly,
        seed,
      );
}

class PerformerQuery {
  PerformerQuery({this.sort = PerformerSort.name, this.search, int? seed})
      : seed = seed ?? (sort == PerformerSort.random ? newRandomSeed() : 0);

  final PerformerSort sort;
  final String? search;
  final int seed;

  String get sortField => sort == PerformerSort.random ? 'random_$seed' : sort.field;
  String get direction => sort == PerformerSort.mostScenes ? 'DESC' : 'ASC';

  Map<String, dynamic>? toPerformerFilter() =>
      sort == PerformerSort.favorites ? {'filter_favorites': true} : null;

  @override
  bool operator ==(Object other) =>
      other is PerformerQuery && other.sort == sort && other.search == search && other.seed == seed;

  @override
  int get hashCode => Object.hash(sort, search, seed);
}

enum TagSort {
  mostScenes('scenes_count'),
  name('name'),
  recentlyAdded('created_at');

  const TagSort(this.field);

  final String field;
}

class TagQuery {
  const TagQuery({this.sort = TagSort.mostScenes, this.search});

  final TagSort sort;
  final String? search;

  String get direction => sort == TagSort.name ? 'ASC' : 'DESC';

  @override
  bool operator ==(Object other) => other is TagQuery && other.sort == sort && other.search == search;

  @override
  int get hashCode => Object.hash(sort, search);
}

class GroupQuery {
  const GroupQuery({this.search});

  final String? search;

  @override
  bool operator ==(Object other) => other is GroupQuery && other.search == search;

  @override
  int get hashCode => search.hashCode;
}

class StudioQuery {
  const StudioQuery({this.search});

  final String? search;

  @override
  bool operator ==(Object other) => other is StudioQuery && other.search == search;

  @override
  int get hashCode => search.hashCode;
}

class ImageQuery {
  ImageQuery({
    this.sort = ImageSort.recentlyAdded,
    this.galleryId,
    this.search,
    this.filter = SceneFilter.none,
    this.performerId,
    this.studioId,
    this.includeSubStudios = false,
    int? seed,
  }) : seed = seed ?? (sort == ImageSort.random ? newRandomSeed() : 0);

  final ImageSort sort;

  /// Only images of this gallery.
  final String? galleryId;

  /// Free text (Stash's `q`: title, path, ...).
  final String? search;

  /// Tags, minimum rating and resolution (15.4); the duration doesn't apply
  /// to images and isn't offered for them.
  final SceneFilter filter;

  /// Only images of this performer (their channel's images tab).
  final String? performerId;

  /// Only images of this studio, with [includeSubStudios] also of its
  /// sub-studios (the studio channel's images tab).
  final String? studioId;
  final bool includeSubStudios;
  final int seed;

  String get sortField => sort == ImageSort.random ? 'random_$seed' : sort.field;
  String get direction => sort == ImageSort.title || sort == ImageSort.path ? 'ASC' : 'DESC';

  Map<String, dynamic>? toImageFilter() {
    final criteria = {
      ...filter.toCriteria(),
      if (galleryId != null)
        'galleries': {
          'value': [galleryId],
          'modifier': 'INCLUDES',
        },
      ..._channelCriteria(performerId, studioId, includeSubStudios),
    };
    return criteria.isEmpty ? null : criteria;
  }

  ImageQuery copyWith({ImageSort? sort, String? search, bool clearSearch = false, SceneFilter? filter}) => ImageQuery(
        sort: sort ?? this.sort,
        galleryId: galleryId,
        search: clearSearch ? null : (search ?? this.search),
        filter: filter ?? this.filter,
        performerId: performerId,
        studioId: studioId,
        includeSubStudios: includeSubStudios,
        // Picking a sort again (e.g. "Shuffle") starts a fresh shuffle.
        seed: sort == null ? seed : null,
      );

  @override
  bool operator ==(Object other) =>
      other is ImageQuery &&
      other.sort == sort &&
      other.galleryId == galleryId &&
      other.search == search &&
      other.filter == filter &&
      other.performerId == performerId &&
      other.studioId == studioId &&
      other.includeSubStudios == includeSubStudios &&
      other.seed == seed;

  @override
  int get hashCode => Object.hash(sort, galleryId, search, filter, performerId, studioId, includeSubStudios, seed);
}

/// The `performers`/`studios` criteria of a channel's images or galleries.
Map<String, dynamic> _channelCriteria(String? performerId, String? studioId, bool includeSubStudios) => {
      if (performerId != null) 'performers': {'value': [performerId], 'modifier': 'INCLUDES'},
      if (studioId != null)
        'studios': {
          'value': [studioId],
          'modifier': 'INCLUDES',
          'depth': includeSubStudios ? -1 : 0,
        },
    };

class GalleryQuery {
  GalleryQuery({
    this.sort = GallerySort.recentlyAdded,
    this.search,
    this.performerId,
    this.studioId,
    this.includeSubStudios = false,
    int? seed,
  }) : seed = seed ?? (sort == GallerySort.random ? newRandomSeed() : 0);

  final GallerySort sort;

  /// Free text (Stash's `q`: title, path, ...).
  final String? search;

  /// Only galleries of this performer (their channel's galleries tab).
  final String? performerId;

  /// Only galleries of this studio, with [includeSubStudios] also of its
  /// sub-studios.
  final String? studioId;
  final bool includeSubStudios;
  final int seed;

  String get sortField => sort == GallerySort.random ? 'random_$seed' : sort.field;
  String get direction => sort == GallerySort.title ? 'ASC' : 'DESC';

  Map<String, dynamic>? toGalleryFilter() {
    final criteria = _channelCriteria(performerId, studioId, includeSubStudios);
    return criteria.isEmpty ? null : criteria;
  }

  /// The same galleries in another order (a fresh shuffle for random).
  GalleryQuery withSort(GallerySort sort) => GalleryQuery(
        sort: sort,
        search: search,
        performerId: performerId,
        studioId: studioId,
        includeSubStudios: includeSubStudios,
      );

  @override
  bool operator ==(Object other) =>
      other is GalleryQuery &&
      other.sort == sort &&
      other.search == search &&
      other.performerId == performerId &&
      other.studioId == studioId &&
      other.includeSubStudios == includeSubStudios &&
      other.seed == seed;

  @override
  int get hashCode => Object.hash(sort, search, performerId, studioId, includeSubStudios, seed);
}

/// Arguments for the markers page (scene markers of all scenes), a
/// channel's markers tab (those of a performer's or studio's scenes), and
/// the markers in the shorts ([tagIds]).
class MarkerQuery {
  MarkerQuery({
    this.sort = MarkerSort.recentlyAdded,
    this.search,
    this.performerId,
    this.studioId,
    this.includeSubStudios = false,
    this.tagIds = const [],
    this.portraitOnly = false,
    int? seed,
  }) : seed = seed ?? (sort == MarkerSort.random ? newRandomSeed() : 0);

  final MarkerSort sort;

  /// Free text (Stash's `q`: the marker's title, its scene's title, ...).
  final String? search;

  /// Only markers in scenes of this performer.
  final String? performerId;

  /// Only markers in scenes of this studio, with [includeSubStudios] also
  /// of its sub-studios.
  final String? studioId;
  final bool includeSubStudios;

  /// Markers with at least one of these tags (as primary tag or one of
  /// their other tags); all markers when empty.
  final List<String> tagIds;

  /// Only markers in portrait videos (the scene's `orientation`), like the
  /// shorts' videos.
  final bool portraitOnly;
  final int seed;

  String get sortField => sort == MarkerSort.random ? 'random_$seed' : sort.field;
  String get direction => sort == MarkerSort.title ? 'ASC' : 'DESC';

  /// Stash's `SceneMarkerFilterType`, or null without criteria: markers
  /// have their scene's performers; the studio goes through the scene
  /// (`scene_filter`), as does the orientation, in one scene filter.
  Map<String, dynamic>? toMarkerFilter() {
    final sceneFilter = {
      ..._channelCriteria(null, studioId, includeSubStudios),
      if (portraitOnly) 'orientation': {'value': ['PORTRAIT']},
    };
    final criteria = {
      ..._channelCriteria(performerId, null, false),
      if (sceneFilter.isNotEmpty) 'scene_filter': sceneFilter,
      if (tagIds.isNotEmpty) 'tags': {'value': tagIds, 'modifier': 'INCLUDES', 'depth': 0},
    };
    return criteria.isEmpty ? null : criteria;
  }

  /// The same markers in another order (a fresh shuffle for random).
  MarkerQuery withSort(MarkerSort sort) => MarkerQuery(
        sort: sort,
        search: search,
        performerId: performerId,
        studioId: studioId,
        includeSubStudios: includeSubStudios,
        tagIds: tagIds,
        portraitOnly: portraitOnly,
      );

  @override
  bool operator ==(Object other) =>
      other is MarkerQuery &&
      other.sort == sort &&
      other.search == search &&
      other.performerId == performerId &&
      other.studioId == studioId &&
      other.includeSubStudios == includeSubStudios &&
      other.portraitOnly == portraitOnly &&
      other.seed == seed &&
      listEquals(other.tagIds, tagIds);

  @override
  int get hashCode =>
      Object.hash(sort, search, performerId, studioId, includeSubStudios, portraitOnly, seed, Object.hashAll(tagIds));
}
