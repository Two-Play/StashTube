import 'dart:convert';

import '../../core/api/documents/system.graphql.dart';
import '../../core/api/stash_schema.graphql.dart';
import 'json.dart';

/// A filter saved in Stash's web UI (5.5).
class SavedFilter {
  const SavedFilter({
    required this.id,
    required this.name,
    required this.sceneFilter,
    this.search,
    this.sort,
    this.direction,
    this.unsupportedCriteria = const [],
    this.objectFilter = const {},
    this.uiOptions,
  });

  final String id;
  final String name;

  /// Converted to `SceneFilterType` form (see [convertSavedSceneFilter]).
  final Map<String, dynamic> sceneFilter;
  final String? search;
  final String? sort;
  final String? direction;

  /// Criteria that couldn't be converted and are ignored.
  final List<String> unsupportedCriteria;

  /// The criteria as saved (the web UI's format), sent back unchanged when
  /// the filter is renamed and extended by [extendSavedFilter] when it is
  /// replaced.
  final Map<String, dynamic> objectFilter;

  /// How the web UI shows the filter's results (list or grid, zoom); only
  /// sent back, since Stash drops what an update leaves out.
  final Map<String, dynamic>? uiOptions;

  factory SavedFilter.fromGraphql(Query$SavedSceneFilters$findSavedFilters f) {
    final find = f.find_filter;
    final direction = find?.direction;
    final converted = convertSavedSceneFilter(f.object_filter ?? const {});
    return SavedFilter(
      id: f.id,
      name: nonEmpty(f.name) ?? 'Saved filter',
      sceneFilter: converted.filter,
      search: nonEmpty(find?.q),
      sort: nonEmpty(find?.sort),
      direction: direction == null ? null : toJson$Enum$SortDirectionEnum(direction),
      unsupportedCriteria: converted.unsupported,
      objectFilter: f.object_filter ?? const {},
      uiOptions: f.ui_options,
    );
  }
}

/// Criteria that are plain booleans in `SceneFilterType` (the web UI stores
/// them as the strings "true"/"false").
const _booleanCriteria = {'organized', 'performer_favorite', 'interactive'};

/// Resolution labels the web UI stores, mapped to `ResolutionEnum`.
const _resolutions = {
  '144p': 'VERY_LOW',
  '240p': 'LOW',
  '360p': 'R360P',
  '480p': 'STANDARD',
  '540p': 'WEB_HD',
  '720p': 'STANDARD_HD',
  '1080p': 'FULL_HD',
  '1440p': 'QUAD_HD',
  '4k': 'FOUR_K',
  '5k': 'FIVE_K',
  '6k': 'SIX_K',
  '7k': 'SEVEN_K',
  '8k': 'EIGHT_K',
};

/// Converts a saved filter's `object_filter`, which uses the web UI's
/// criterion format, into `SceneFilterType`, best effort:
///
/// * `{"modifier": m, "value": {"items": [{id,label}], "excluded": [...], "depth": d}}`
///   → `{"value": [ids], "excludes": [ids], "modifier": m, "depth": d}`
/// * `{"modifier": m, "value": {"value": v, "value2": v2}}` → `{"value": v, "value2": v2, "modifier": m}`
/// * `{"modifier": m, "value": [{id,label}]}` → `{"value": [ids], "modifier": m}`
/// * `{"modifier": m, "value": "true"}` for boolean criteria → `true`
/// * other scalars → `{"value": v, "modifier": m}` (resolution labels mapped)
/// * `IS_NULL` / `NOT_NULL` without a value → a value of the criterion's
///   type, which Stash ignores but the schema requires
///
/// Every criterion is checked against the generated `SceneFilterType`;
/// anything that doesn't fit is reported in `unsupported` and left out.
({Map<String, dynamic> filter, List<String> unsupported}) convertSavedSceneFilter(Map<String, dynamic> objectFilter) {
  final filter = <String, dynamic>{};
  final unsupported = <String>[];

  List<String> ids(Object? items) =>
      items is List ? [for (final i in items) if (i is Map) i['id'].toString() else i.toString()] : const [];

  for (final MapEntry(:key, value: criterion) in objectFilter.entries) {
    if (criterion is! Map) {
      unsupported.add(key);
      continue;
    }
    final modifier = criterion['modifier'];
    final value = criterion['value'];

    if (value is Map && value.containsKey('items')) {
      filter[key] = {
        'value': ids(value['items']),
        if (ids(value['excluded']).isNotEmpty) 'excludes': ids(value['excluded']),
        'modifier': ?modifier,
        if (value['depth'] != null) 'depth': value['depth'],
      };
    } else if (value is Map && value.containsKey('value')) {
      filter[key] = {
        'value': value['value'],
        if (value['value2'] != null) 'value2': value['value2'],
        'modifier': ?modifier,
      };
    } else if (value is List) {
      filter[key] = {'value': ids(value), 'modifier': ?modifier};
    } else if (_booleanCriteria.contains(key) && (value == 'true' || value == 'false' || value is bool)) {
      filter[key] = value == true || value == 'true';
    } else if (value is String || value is num) {
      final mapped = key == 'resolution' ? _resolutions[value.toString().toLowerCase()] ?? value : value;
      filter[key] = {'value': mapped, 'modifier': ?modifier};
    } else if (value == null && (modifier == 'IS_NULL' || modifier == 'NOT_NULL')) {
      filter[key] = [
        for (final empty in const [<String>[], 0, ''])
          if (_fits(key, {'value': empty, 'modifier': modifier})) {'value': empty, 'modifier': modifier},
      ].firstOrNull;
    }
    if (!filter.containsKey(key) || filter[key] == null || !_fits(key, filter[key])) {
      filter.remove(key);
      unsupported.add(key);
    }
  }
  return (filter: filter, unsupported: unsupported);
}

bool _fits(String key, Object? criterion) =>
    fitsInput<Input$SceneFilterType>({key: criterion}, Input$SceneFilterType.fromJson, (i) => i.toJson());

/// The other way round from [convertSavedSceneFilter]: a scene filter in
/// `SceneFilterType` form (as `SceneFilter.toCriteria` builds it) in the web
/// UI's criterion format, for saving it as a filter both can use. [labels]
/// names the ids of list criteria (tags, performers, studios), which the web
/// UI shows: by criterion, then by id, since a tag and a performer can have
/// the same id. Ids without a label show as themselves.
Map<String, dynamic> toSavedSceneFilter(
  Map<String, dynamic> criteria, {
  Map<String, Map<String, String>> labels = const {},
}) {
  final resolutionLabels = {for (final MapEntry(:key, :value) in _resolutions.entries) value: key};
  List<Map<String, String>> items(String key, Object? ids) => [
    if (ids is List)
      for (final id in ids) {'id': '$id', 'label': labels[key]?['$id'] ?? '$id'},
  ];

  return {
    for (final MapEntry(:key, value: criterion) in criteria.entries)
      key: switch (criterion) {
        bool value => {'modifier': 'EQUALS', 'value': '$value'},
        {'value': List<Object?> ids} => {
          'modifier': ?criterion['modifier'],
          'value': {
            'items': items(key, ids),
            'excluded': items(key, criterion['excludes']),
            if (criterion['depth'] != null) 'depth': criterion['depth'],
          },
        },
        {'value': num value} => {
          'modifier': ?criterion['modifier'],
          'value': {'value': value, if (criterion['value2'] != null) 'value2': criterion['value2']},
        },
        {'value': String value} => {
          'modifier': ?criterion['modifier'],
          'value': key == 'resolution' ? resolutionLabels[value] ?? value : value,
        },
        _ => criterion,
      },
  };
}

/// A picked criterion that can't be saved together with the one a saved
/// filter already has for the same thing: its format holds only one each.
class SavedFilterConflict implements Exception {
  const SavedFilterConflict(this.criteria);

  final List<String> criteria;

  @override
  String toString() => 'Criteria already in the saved filter: ${criteria.join(', ')}';
}

/// The saved filter [base] with the criteria [added] on top, both in the
/// web UI's format. Everything in [base] stays, also what the app doesn't
/// know. A criterion in both is combined when one can say exactly what both
/// say, else this throws a [SavedFilterConflict].
Map<String, dynamic> extendSavedFilter(Map<String, dynamic> base, Map<String, dynamic> added) {
  final conflicts = <String>[];
  final result = {...base};
  for (final MapEntry(:key, :value) in added.entries) {
    if (!base.containsKey(key)) {
      result[key] = value;
      continue;
    }
    final both = _both(key, base[key], value);
    if (both == null) {
      conflicts.add(key);
    } else {
      result[key] = both;
    }
  }
  if (conflicts.isNotEmpty) throw SavedFilterConflict(conflicts);
  return result;
}

/// One criterion for [saved] and [added], or null when there is none.
Object? _both(String key, Object? saved, Object? added) {
  Object? converted(Object? criterion) => convertSavedSceneFilter({key: criterion}).filter[key];
  final a = converted(saved), b = converted(added);
  if (a != null && jsonEncode(a) == jsonEncode(b)) return saved;

  // Tags and performers: "all of" these and "all of" those is all of them.
  if (key != 'tags' && key != 'performers') return null;
  if (saved is! Map || added is! Map) return null;
  final savedValue = saved['value'], addedValue = added['value'];
  if (savedValue is! Map || addedValue is! Map) return null;
  final savedItems = savedValue['items'], addedItems = addedValue['items'];
  if (savedItems is! List || addedItems is! List) return null;
  bool wantsAll(Map<Object?, Object?> criterion, List<Object?> items) =>
      criterion['modifier'] == 'INCLUDES_ALL' || (criterion['modifier'] == 'INCLUDES' && items.length == 1);
  if (!wantsAll(saved, savedItems) || !wantsAll(added, addedItems)) return null;
  if ((savedValue['depth'] ?? 0) != (addedValue['depth'] ?? 0)) return null;
  String? id(Object? item) => item is Map ? '${item['id']}' : null;
  final known = {for (final i in savedItems) id(i)};
  return {
    ...saved,
    'modifier': 'INCLUDES_ALL',
    'value': {
      ...savedValue,
      'items': [
        ...savedItems,
        for (final i in addedItems)
          if (!known.contains(id(i))) i,
      ],
    },
  };
}
