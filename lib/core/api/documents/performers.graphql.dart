import '../stash_schema.graphql.dart';

import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;

class Fragment$PerformerFields {
  Fragment$PerformerFields({
    required this.id,
    required this.name,
    this.disambiguation,
    this.image_path,
    this.country,
    this.birthdate,
    this.gender,
    required this.favorite,
    this.rating100,
    required this.scene_count,
    this.$__typename = 'Performer',
  });

  factory Fragment$PerformerFields.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$disambiguation = json['disambiguation'];
    final l$image_path = json['image_path'];
    final l$country = json['country'];
    final l$birthdate = json['birthdate'];
    final l$gender = json['gender'];
    final l$favorite = json['favorite'];
    final l$rating100 = json['rating100'];
    final l$scene_count = json['scene_count'];
    final l$$__typename = json['__typename'];
    return Fragment$PerformerFields(
      id: (l$id as String),
      name: (l$name as String),
      disambiguation: (l$disambiguation as String?),
      image_path: (l$image_path as String?),
      country: (l$country as String?),
      birthdate: (l$birthdate as String?),
      gender: l$gender == null
          ? null
          : fromJson$Enum$GenderEnum((l$gender as String)),
      favorite: (l$favorite as bool),
      rating100: (l$rating100 as int?),
      scene_count: (l$scene_count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final String? disambiguation;

  final String? image_path;

  final String? country;

  final String? birthdate;

  final Enum$GenderEnum? gender;

  final bool favorite;

  final int? rating100;

  final int scene_count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$disambiguation = disambiguation;
    _resultData['disambiguation'] = l$disambiguation;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    final l$country = country;
    _resultData['country'] = l$country;
    final l$birthdate = birthdate;
    _resultData['birthdate'] = l$birthdate;
    final l$gender = gender;
    _resultData['gender'] = l$gender == null
        ? null
        : toJson$Enum$GenderEnum(l$gender);
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$disambiguation = disambiguation;
    final l$image_path = image_path;
    final l$country = country;
    final l$birthdate = birthdate;
    final l$gender = gender;
    final l$favorite = favorite;
    final l$rating100 = rating100;
    final l$scene_count = scene_count;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$disambiguation,
      l$image_path,
      l$country,
      l$birthdate,
      l$gender,
      l$favorite,
      l$rating100,
      l$scene_count,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$PerformerFields ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    final l$disambiguation = disambiguation;
    final lOther$disambiguation = other.disambiguation;
    if (l$disambiguation != lOther$disambiguation) {
      return false;
    }
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
      return false;
    }
    final l$country = country;
    final lOther$country = other.country;
    if (l$country != lOther$country) {
      return false;
    }
    final l$birthdate = birthdate;
    final lOther$birthdate = other.birthdate;
    if (l$birthdate != lOther$birthdate) {
      return false;
    }
    final l$gender = gender;
    final lOther$gender = other.gender;
    if (l$gender != lOther$gender) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    final l$scene_count = scene_count;
    final lOther$scene_count = other.scene_count;
    if (l$scene_count != lOther$scene_count) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

const fragmentDefinitionPerformerFields = FragmentDefinitionNode(
  name: NameNode(value: 'PerformerFields'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Performer'), isNonNull: false),
  ),
  directives: [],
  selectionSet: SelectionSetNode(
    selections: [
      FieldNode(
        name: NameNode(value: 'id'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'name'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'disambiguation'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'image_path'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'country'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'birthdate'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'gender'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'favorite'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'rating100'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'scene_count'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: '__typename'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
    ],
  ),
);
const documentNodeFragmentPerformerFields = DocumentNode(
  definitions: [fragmentDefinitionPerformerFields],
);

extension ClientExtension$Fragment$PerformerFields on graphql.GraphQLClient {
  void writeFragment$PerformerFields({
    required Fragment$PerformerFields data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'PerformerFields',
        document: documentNodeFragmentPerformerFields,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$PerformerFields? readFragment$PerformerFields({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'PerformerFields',
          document: documentNodeFragmentPerformerFields,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$PerformerFields.fromJson(result);
  }
}

class Variables$Query$FindPerformers {
  factory Variables$Query$FindPerformers({
    Input$FindFilterType? filter,
    Input$PerformerFilterType? performer_filter,
  }) => Variables$Query$FindPerformers._({
    if (filter != null) r'filter': filter,
    if (performer_filter != null) r'performer_filter': performer_filter,
  });

  Variables$Query$FindPerformers._(this._$data);

  factory Variables$Query$FindPerformers.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('performer_filter')) {
      final l$performer_filter = data['performer_filter'];
      result$data['performer_filter'] = l$performer_filter == null
          ? null
          : Input$PerformerFilterType.fromJson(
              (l$performer_filter as Map<String, dynamic>),
            );
    }
    return Variables$Query$FindPerformers._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$PerformerFilterType? get performer_filter =>
      (_$data['performer_filter'] as Input$PerformerFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('performer_filter')) {
      final l$performer_filter = performer_filter;
      result$data['performer_filter'] = l$performer_filter?.toJson();
    }
    return result$data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindPerformers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$filter = filter;
    final lOther$filter = other.filter;
    if (_$data.containsKey('filter') != other._$data.containsKey('filter')) {
      return false;
    }
    if (l$filter != lOther$filter) {
      return false;
    }
    final l$performer_filter = performer_filter;
    final lOther$performer_filter = other.performer_filter;
    if (_$data.containsKey('performer_filter') !=
        other._$data.containsKey('performer_filter')) {
      return false;
    }
    if (l$performer_filter != lOther$performer_filter) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$performer_filter = performer_filter;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('performer_filter') ? l$performer_filter : const {},
    ]);
  }
}

class Query$FindPerformers {
  Query$FindPerformers({
    required this.findPerformers,
    this.$__typename = 'Query',
  });

  factory Query$FindPerformers.fromJson(Map<String, dynamic> json) {
    final l$findPerformers = json['findPerformers'];
    final l$$__typename = json['__typename'];
    return Query$FindPerformers(
      findPerformers: Query$FindPerformers$findPerformers.fromJson(
        (l$findPerformers as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindPerformers$findPerformers findPerformers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findPerformers = findPerformers;
    _resultData['findPerformers'] = l$findPerformers.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findPerformers = findPerformers;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findPerformers, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindPerformers || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findPerformers = findPerformers;
    final lOther$findPerformers = other.findPerformers;
    if (l$findPerformers != lOther$findPerformers) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

const documentNodeQueryFindPerformers = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindPerformers'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'FindFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'performer_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'PerformerFilterType'),
            isNonNull: false,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findPerformers'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'performer_filter'),
                value: VariableNode(name: NameNode(value: 'performer_filter')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'performers'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'PerformerFields'),
                        directives: [],
                      ),
                      FieldNode(
                        name: NameNode(value: '__typename'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                    ],
                  ),
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
    fragmentDefinitionPerformerFields,
  ],
);
Query$FindPerformers _parserFn$Query$FindPerformers(
  Map<String, dynamic> data,
) => Query$FindPerformers.fromJson(data);
typedef OnQueryComplete$Query$FindPerformers = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindPerformers?,
);

class Options$Query$FindPerformers
    extends graphql.QueryOptions<Query$FindPerformers> {
  Options$Query$FindPerformers({
    String? operationName,
    Variables$Query$FindPerformers? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindPerformers? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindPerformers? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables?.toJson() ?? {},
         operationName: operationName ?? 'FindPerformers',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$FindPerformers(data),
               ),
         onError: onError,
         document: documentNodeQueryFindPerformers,
         parserFn: _parserFn$Query$FindPerformers,
       );

  final OnQueryComplete$Query$FindPerformers? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindPerformers
    extends graphql.WatchQueryOptions<Query$FindPerformers> {
  WatchOptions$Query$FindPerformers({
    String? operationName,
    Variables$Query$FindPerformers? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindPerformers? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables?.toJson() ?? {},
         operationName: operationName ?? 'FindPerformers',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryFindPerformers,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindPerformers,
       );
}

class FetchMoreOptions$Query$FindPerformers extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindPerformers({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindPerformers? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindPerformers,
       );
}

extension ClientExtension$Query$FindPerformers on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindPerformers>> query$FindPerformers([
    Options$Query$FindPerformers? options,
  ]) async => await this.query(options ?? Options$Query$FindPerformers());

  graphql.ObservableQuery<Query$FindPerformers> watchQuery$FindPerformers([
    WatchOptions$Query$FindPerformers? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindPerformers());

  void writeQuery$FindPerformers({
    required Query$FindPerformers data,
    Variables$Query$FindPerformers? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindPerformers),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindPerformers? readQuery$FindPerformers({
    Variables$Query$FindPerformers? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFindPerformers),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindPerformers.fromJson(result);
  }
}

class Query$FindPerformers$findPerformers {
  Query$FindPerformers$findPerformers({
    required this.count,
    required this.performers,
    this.$__typename = 'FindPerformersResultType',
  });

  factory Query$FindPerformers$findPerformers.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$performers = json['performers'];
    final l$$__typename = json['__typename'];
    return Query$FindPerformers$findPerformers(
      count: (l$count as int),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) =>
                Fragment$PerformerFields.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Fragment$PerformerFields> performers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$performers = performers;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$performers.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindPerformers$findPerformers ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
      return false;
    }
    final l$performers = performers;
    final lOther$performers = other.performers;
    if (l$performers.length != lOther$performers.length) {
      return false;
    }
    for (int i = 0; i < l$performers.length; i++) {
      final l$performers$entry = l$performers[i];
      final lOther$performers$entry = lOther$performers[i];
      if (l$performers$entry != lOther$performers$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

class Variables$Query$FindPerformer {
  factory Variables$Query$FindPerformer({required String id}) =>
      Variables$Query$FindPerformer._({r'id': id});

  Variables$Query$FindPerformer._(this._$data);

  factory Variables$Query$FindPerformer.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$FindPerformer._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindPerformer ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    return Object.hashAll([l$id]);
  }
}

class Query$FindPerformer {
  Query$FindPerformer({this.findPerformer, this.$__typename = 'Query'});

  factory Query$FindPerformer.fromJson(Map<String, dynamic> json) {
    final l$findPerformer = json['findPerformer'];
    final l$$__typename = json['__typename'];
    return Query$FindPerformer(
      findPerformer: l$findPerformer == null
          ? null
          : Query$FindPerformer$findPerformer.fromJson(
              (l$findPerformer as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindPerformer$findPerformer? findPerformer;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findPerformer = findPerformer;
    _resultData['findPerformer'] = l$findPerformer?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findPerformer = findPerformer;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findPerformer, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindPerformer || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findPerformer = findPerformer;
    final lOther$findPerformer = other.findPerformer;
    if (l$findPerformer != lOther$findPerformer) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

const documentNodeQueryFindPerformer = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindPerformer'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findPerformer'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'id'),
                value: VariableNode(name: NameNode(value: 'id')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'PerformerFields'),
                  directives: [],
                ),
                FieldNode(
                  name: NameNode(value: 'details'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
    fragmentDefinitionPerformerFields,
  ],
);
Query$FindPerformer _parserFn$Query$FindPerformer(Map<String, dynamic> data) =>
    Query$FindPerformer.fromJson(data);
typedef OnQueryComplete$Query$FindPerformer = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindPerformer?,
);

class Options$Query$FindPerformer
    extends graphql.QueryOptions<Query$FindPerformer> {
  Options$Query$FindPerformer({
    String? operationName,
    required Variables$Query$FindPerformer variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindPerformer? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindPerformer? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'FindPerformer',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$FindPerformer(data),
               ),
         onError: onError,
         document: documentNodeQueryFindPerformer,
         parserFn: _parserFn$Query$FindPerformer,
       );

  final OnQueryComplete$Query$FindPerformer? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindPerformer
    extends graphql.WatchQueryOptions<Query$FindPerformer> {
  WatchOptions$Query$FindPerformer({
    String? operationName,
    required Variables$Query$FindPerformer variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindPerformer? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'FindPerformer',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryFindPerformer,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindPerformer,
       );
}

class FetchMoreOptions$Query$FindPerformer extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindPerformer({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindPerformer variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindPerformer,
       );
}

extension ClientExtension$Query$FindPerformer on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindPerformer>> query$FindPerformer(
    Options$Query$FindPerformer options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$FindPerformer> watchQuery$FindPerformer(
    WatchOptions$Query$FindPerformer options,
  ) => this.watchQuery(options);

  void writeQuery$FindPerformer({
    required Query$FindPerformer data,
    required Variables$Query$FindPerformer variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindPerformer),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindPerformer? readQuery$FindPerformer({
    required Variables$Query$FindPerformer variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFindPerformer),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindPerformer.fromJson(result);
  }
}

class Query$FindPerformer$findPerformer implements Fragment$PerformerFields {
  Query$FindPerformer$findPerformer({
    required this.id,
    required this.name,
    this.disambiguation,
    this.image_path,
    this.country,
    this.birthdate,
    this.gender,
    required this.favorite,
    this.rating100,
    required this.scene_count,
    this.$__typename = 'Performer',
    this.details,
  });

  factory Query$FindPerformer$findPerformer.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$disambiguation = json['disambiguation'];
    final l$image_path = json['image_path'];
    final l$country = json['country'];
    final l$birthdate = json['birthdate'];
    final l$gender = json['gender'];
    final l$favorite = json['favorite'];
    final l$rating100 = json['rating100'];
    final l$scene_count = json['scene_count'];
    final l$$__typename = json['__typename'];
    final l$details = json['details'];
    return Query$FindPerformer$findPerformer(
      id: (l$id as String),
      name: (l$name as String),
      disambiguation: (l$disambiguation as String?),
      image_path: (l$image_path as String?),
      country: (l$country as String?),
      birthdate: (l$birthdate as String?),
      gender: l$gender == null
          ? null
          : fromJson$Enum$GenderEnum((l$gender as String)),
      favorite: (l$favorite as bool),
      rating100: (l$rating100 as int?),
      scene_count: (l$scene_count as int),
      $__typename: (l$$__typename as String),
      details: (l$details as String?),
    );
  }

  final String id;

  final String name;

  final String? disambiguation;

  final String? image_path;

  final String? country;

  final String? birthdate;

  final Enum$GenderEnum? gender;

  final bool favorite;

  final int? rating100;

  final int scene_count;

  final String $__typename;

  final String? details;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$disambiguation = disambiguation;
    _resultData['disambiguation'] = l$disambiguation;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    final l$country = country;
    _resultData['country'] = l$country;
    final l$birthdate = birthdate;
    _resultData['birthdate'] = l$birthdate;
    final l$gender = gender;
    _resultData['gender'] = l$gender == null
        ? null
        : toJson$Enum$GenderEnum(l$gender);
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$details = details;
    _resultData['details'] = l$details;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$disambiguation = disambiguation;
    final l$image_path = image_path;
    final l$country = country;
    final l$birthdate = birthdate;
    final l$gender = gender;
    final l$favorite = favorite;
    final l$rating100 = rating100;
    final l$scene_count = scene_count;
    final l$$__typename = $__typename;
    final l$details = details;
    return Object.hashAll([
      l$id,
      l$name,
      l$disambiguation,
      l$image_path,
      l$country,
      l$birthdate,
      l$gender,
      l$favorite,
      l$rating100,
      l$scene_count,
      l$$__typename,
      l$details,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindPerformer$findPerformer ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    final l$disambiguation = disambiguation;
    final lOther$disambiguation = other.disambiguation;
    if (l$disambiguation != lOther$disambiguation) {
      return false;
    }
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
      return false;
    }
    final l$country = country;
    final lOther$country = other.country;
    if (l$country != lOther$country) {
      return false;
    }
    final l$birthdate = birthdate;
    final lOther$birthdate = other.birthdate;
    if (l$birthdate != lOther$birthdate) {
      return false;
    }
    final l$gender = gender;
    final lOther$gender = other.gender;
    if (l$gender != lOther$gender) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    final l$scene_count = scene_count;
    final lOther$scene_count = other.scene_count;
    if (l$scene_count != lOther$scene_count) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$details = details;
    final lOther$details = other.details;
    if (l$details != lOther$details) {
      return false;
    }
    return true;
  }
}

class Variables$Query$PerformerProfile {
  factory Variables$Query$PerformerProfile({required String id}) =>
      Variables$Query$PerformerProfile._({r'id': id});

  Variables$Query$PerformerProfile._(this._$data);

  factory Variables$Query$PerformerProfile.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$PerformerProfile._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$PerformerProfile ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    return Object.hashAll([l$id]);
  }
}

class Query$PerformerProfile {
  Query$PerformerProfile({this.findPerformer, this.$__typename = 'Query'});

  factory Query$PerformerProfile.fromJson(Map<String, dynamic> json) {
    final l$findPerformer = json['findPerformer'];
    final l$$__typename = json['__typename'];
    return Query$PerformerProfile(
      findPerformer: l$findPerformer == null
          ? null
          : Query$PerformerProfile$findPerformer.fromJson(
              (l$findPerformer as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$PerformerProfile$findPerformer? findPerformer;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findPerformer = findPerformer;
    _resultData['findPerformer'] = l$findPerformer?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findPerformer = findPerformer;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findPerformer, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PerformerProfile || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findPerformer = findPerformer;
    final lOther$findPerformer = other.findPerformer;
    if (l$findPerformer != lOther$findPerformer) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

const documentNodeQueryPerformerProfile = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'PerformerProfile'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findPerformer'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'id'),
                value: VariableNode(name: NameNode(value: 'id')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'id'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'alias_list'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'death_date'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'ethnicity'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'hair_color'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'eye_color'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'height_cm'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'weight'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'measurements'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'career_length'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'tattoos'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'piercings'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'image_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'gallery_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$PerformerProfile _parserFn$Query$PerformerProfile(
  Map<String, dynamic> data,
) => Query$PerformerProfile.fromJson(data);
typedef OnQueryComplete$Query$PerformerProfile = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$PerformerProfile?,
);

class Options$Query$PerformerProfile
    extends graphql.QueryOptions<Query$PerformerProfile> {
  Options$Query$PerformerProfile({
    String? operationName,
    required Variables$Query$PerformerProfile variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PerformerProfile? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$PerformerProfile? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerProfile',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$PerformerProfile(data),
               ),
         onError: onError,
         document: documentNodeQueryPerformerProfile,
         parserFn: _parserFn$Query$PerformerProfile,
       );

  final OnQueryComplete$Query$PerformerProfile? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$PerformerProfile
    extends graphql.WatchQueryOptions<Query$PerformerProfile> {
  WatchOptions$Query$PerformerProfile({
    String? operationName,
    required Variables$Query$PerformerProfile variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PerformerProfile? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerProfile',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryPerformerProfile,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$PerformerProfile,
       );
}

class FetchMoreOptions$Query$PerformerProfile extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$PerformerProfile({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$PerformerProfile variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryPerformerProfile,
       );
}

extension ClientExtension$Query$PerformerProfile on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$PerformerProfile>> query$PerformerProfile(
    Options$Query$PerformerProfile options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$PerformerProfile> watchQuery$PerformerProfile(
    WatchOptions$Query$PerformerProfile options,
  ) => this.watchQuery(options);

  void writeQuery$PerformerProfile({
    required Query$PerformerProfile data,
    required Variables$Query$PerformerProfile variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryPerformerProfile),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$PerformerProfile? readQuery$PerformerProfile({
    required Variables$Query$PerformerProfile variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryPerformerProfile,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$PerformerProfile.fromJson(result);
  }
}

class Query$PerformerProfile$findPerformer {
  Query$PerformerProfile$findPerformer({
    required this.id,
    required this.alias_list,
    this.death_date,
    this.ethnicity,
    this.hair_color,
    this.eye_color,
    this.height_cm,
    this.weight,
    this.measurements,
    this.career_length,
    this.tattoos,
    this.piercings,
    required this.image_count,
    required this.gallery_count,
    this.$__typename = 'Performer',
  });

  factory Query$PerformerProfile$findPerformer.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$alias_list = json['alias_list'];
    final l$death_date = json['death_date'];
    final l$ethnicity = json['ethnicity'];
    final l$hair_color = json['hair_color'];
    final l$eye_color = json['eye_color'];
    final l$height_cm = json['height_cm'];
    final l$weight = json['weight'];
    final l$measurements = json['measurements'];
    final l$career_length = json['career_length'];
    final l$tattoos = json['tattoos'];
    final l$piercings = json['piercings'];
    final l$image_count = json['image_count'];
    final l$gallery_count = json['gallery_count'];
    final l$$__typename = json['__typename'];
    return Query$PerformerProfile$findPerformer(
      id: (l$id as String),
      alias_list: (l$alias_list as List<dynamic>)
          .map((e) => (e as String))
          .toList(),
      death_date: (l$death_date as String?),
      ethnicity: (l$ethnicity as String?),
      hair_color: (l$hair_color as String?),
      eye_color: (l$eye_color as String?),
      height_cm: (l$height_cm as int?),
      weight: (l$weight as int?),
      measurements: (l$measurements as String?),
      career_length: (l$career_length as String?),
      tattoos: (l$tattoos as String?),
      piercings: (l$piercings as String?),
      image_count: (l$image_count as int),
      gallery_count: (l$gallery_count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final List<String> alias_list;

  final String? death_date;

  final String? ethnicity;

  final String? hair_color;

  final String? eye_color;

  final int? height_cm;

  final int? weight;

  final String? measurements;

  @Deprecated('Use career_start and career_end')
  final String? career_length;

  final String? tattoos;

  final String? piercings;

  final int image_count;

  final int gallery_count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$alias_list = alias_list;
    _resultData['alias_list'] = l$alias_list.map((e) => e).toList();
    final l$death_date = death_date;
    _resultData['death_date'] = l$death_date;
    final l$ethnicity = ethnicity;
    _resultData['ethnicity'] = l$ethnicity;
    final l$hair_color = hair_color;
    _resultData['hair_color'] = l$hair_color;
    final l$eye_color = eye_color;
    _resultData['eye_color'] = l$eye_color;
    final l$height_cm = height_cm;
    _resultData['height_cm'] = l$height_cm;
    final l$weight = weight;
    _resultData['weight'] = l$weight;
    final l$measurements = measurements;
    _resultData['measurements'] = l$measurements;
    final l$career_length = career_length;
    _resultData['career_length'] = l$career_length;
    final l$tattoos = tattoos;
    _resultData['tattoos'] = l$tattoos;
    final l$piercings = piercings;
    _resultData['piercings'] = l$piercings;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$gallery_count = gallery_count;
    _resultData['gallery_count'] = l$gallery_count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$alias_list = alias_list;
    final l$death_date = death_date;
    final l$ethnicity = ethnicity;
    final l$hair_color = hair_color;
    final l$eye_color = eye_color;
    final l$height_cm = height_cm;
    final l$weight = weight;
    final l$measurements = measurements;
    final l$career_length = career_length;
    final l$tattoos = tattoos;
    final l$piercings = piercings;
    final l$image_count = image_count;
    final l$gallery_count = gallery_count;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      Object.hashAll(l$alias_list.map((v) => v)),
      l$death_date,
      l$ethnicity,
      l$hair_color,
      l$eye_color,
      l$height_cm,
      l$weight,
      l$measurements,
      l$career_length,
      l$tattoos,
      l$piercings,
      l$image_count,
      l$gallery_count,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PerformerProfile$findPerformer ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$alias_list = alias_list;
    final lOther$alias_list = other.alias_list;
    if (l$alias_list.length != lOther$alias_list.length) {
      return false;
    }
    for (int i = 0; i < l$alias_list.length; i++) {
      final l$alias_list$entry = l$alias_list[i];
      final lOther$alias_list$entry = lOther$alias_list[i];
      if (l$alias_list$entry != lOther$alias_list$entry) {
        return false;
      }
    }
    final l$death_date = death_date;
    final lOther$death_date = other.death_date;
    if (l$death_date != lOther$death_date) {
      return false;
    }
    final l$ethnicity = ethnicity;
    final lOther$ethnicity = other.ethnicity;
    if (l$ethnicity != lOther$ethnicity) {
      return false;
    }
    final l$hair_color = hair_color;
    final lOther$hair_color = other.hair_color;
    if (l$hair_color != lOther$hair_color) {
      return false;
    }
    final l$eye_color = eye_color;
    final lOther$eye_color = other.eye_color;
    if (l$eye_color != lOther$eye_color) {
      return false;
    }
    final l$height_cm = height_cm;
    final lOther$height_cm = other.height_cm;
    if (l$height_cm != lOther$height_cm) {
      return false;
    }
    final l$weight = weight;
    final lOther$weight = other.weight;
    if (l$weight != lOther$weight) {
      return false;
    }
    final l$measurements = measurements;
    final lOther$measurements = other.measurements;
    if (l$measurements != lOther$measurements) {
      return false;
    }
    final l$career_length = career_length;
    final lOther$career_length = other.career_length;
    if (l$career_length != lOther$career_length) {
      return false;
    }
    final l$tattoos = tattoos;
    final lOther$tattoos = other.tattoos;
    if (l$tattoos != lOther$tattoos) {
      return false;
    }
    final l$piercings = piercings;
    final lOther$piercings = other.piercings;
    if (l$piercings != lOther$piercings) {
      return false;
    }
    final l$image_count = image_count;
    final lOther$image_count = other.image_count;
    if (l$image_count != lOther$image_count) {
      return false;
    }
    final l$gallery_count = gallery_count;
    final lOther$gallery_count = other.gallery_count;
    if (l$gallery_count != lOther$gallery_count) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

class Variables$Query$PerformerUrls {
  factory Variables$Query$PerformerUrls({required String id}) =>
      Variables$Query$PerformerUrls._({r'id': id});

  Variables$Query$PerformerUrls._(this._$data);

  factory Variables$Query$PerformerUrls.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$PerformerUrls._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$PerformerUrls ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    return Object.hashAll([l$id]);
  }
}

class Query$PerformerUrls {
  Query$PerformerUrls({this.findPerformer, this.$__typename = 'Query'});

  factory Query$PerformerUrls.fromJson(Map<String, dynamic> json) {
    final l$findPerformer = json['findPerformer'];
    final l$$__typename = json['__typename'];
    return Query$PerformerUrls(
      findPerformer: l$findPerformer == null
          ? null
          : Query$PerformerUrls$findPerformer.fromJson(
              (l$findPerformer as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$PerformerUrls$findPerformer? findPerformer;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findPerformer = findPerformer;
    _resultData['findPerformer'] = l$findPerformer?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findPerformer = findPerformer;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findPerformer, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PerformerUrls || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findPerformer = findPerformer;
    final lOther$findPerformer = other.findPerformer;
    if (l$findPerformer != lOther$findPerformer) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

const documentNodeQueryPerformerUrls = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'PerformerUrls'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findPerformer'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'id'),
                value: VariableNode(name: NameNode(value: 'id')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'id'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'urls'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Query$PerformerUrls _parserFn$Query$PerformerUrls(Map<String, dynamic> data) =>
    Query$PerformerUrls.fromJson(data);
typedef OnQueryComplete$Query$PerformerUrls = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$PerformerUrls?,
);

class Options$Query$PerformerUrls
    extends graphql.QueryOptions<Query$PerformerUrls> {
  Options$Query$PerformerUrls({
    String? operationName,
    required Variables$Query$PerformerUrls variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PerformerUrls? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$PerformerUrls? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerUrls',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$PerformerUrls(data),
               ),
         onError: onError,
         document: documentNodeQueryPerformerUrls,
         parserFn: _parserFn$Query$PerformerUrls,
       );

  final OnQueryComplete$Query$PerformerUrls? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$PerformerUrls
    extends graphql.WatchQueryOptions<Query$PerformerUrls> {
  WatchOptions$Query$PerformerUrls({
    String? operationName,
    required Variables$Query$PerformerUrls variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PerformerUrls? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerUrls',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryPerformerUrls,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$PerformerUrls,
       );
}

class FetchMoreOptions$Query$PerformerUrls extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$PerformerUrls({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$PerformerUrls variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryPerformerUrls,
       );
}

extension ClientExtension$Query$PerformerUrls on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$PerformerUrls>> query$PerformerUrls(
    Options$Query$PerformerUrls options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$PerformerUrls> watchQuery$PerformerUrls(
    WatchOptions$Query$PerformerUrls options,
  ) => this.watchQuery(options);

  void writeQuery$PerformerUrls({
    required Query$PerformerUrls data,
    required Variables$Query$PerformerUrls variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryPerformerUrls),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$PerformerUrls? readQuery$PerformerUrls({
    required Variables$Query$PerformerUrls variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryPerformerUrls),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$PerformerUrls.fromJson(result);
  }
}

class Query$PerformerUrls$findPerformer {
  Query$PerformerUrls$findPerformer({
    required this.id,
    this.urls,
    this.$__typename = 'Performer',
  });

  factory Query$PerformerUrls$findPerformer.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$urls = json['urls'];
    final l$$__typename = json['__typename'];
    return Query$PerformerUrls$findPerformer(
      id: (l$id as String),
      urls: (l$urls as List<dynamic>?)?.map((e) => (e as String)).toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final List<String>? urls;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$urls = urls;
    _resultData['urls'] = l$urls?.map((e) => e).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$urls = urls;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$urls == null ? null : Object.hashAll(l$urls.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PerformerUrls$findPerformer ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$urls = urls;
    final lOther$urls = other.urls;
    if (l$urls != null && lOther$urls != null) {
      if (l$urls.length != lOther$urls.length) {
        return false;
      }
      for (int i = 0; i < l$urls.length; i++) {
        final l$urls$entry = l$urls[i];
        final lOther$urls$entry = lOther$urls[i];
        if (l$urls$entry != lOther$urls$entry) {
          return false;
        }
      }
    } else if (l$urls != lOther$urls) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

class Variables$Mutation$PerformerEdit {
  factory Variables$Mutation$PerformerEdit({
    required Input$PerformerUpdateInput input,
  }) => Variables$Mutation$PerformerEdit._({r'input': input});

  Variables$Mutation$PerformerEdit._(this._$data);

  factory Variables$Mutation$PerformerEdit.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$PerformerUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$PerformerEdit._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$PerformerUpdateInput get input =>
      (_$data['input'] as Input$PerformerUpdateInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PerformerEdit ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

class Mutation$PerformerEdit {
  Mutation$PerformerEdit({this.performerUpdate, this.$__typename = 'Mutation'});

  factory Mutation$PerformerEdit.fromJson(Map<String, dynamic> json) {
    final l$performerUpdate = json['performerUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerEdit(
      performerUpdate: l$performerUpdate == null
          ? null
          : Mutation$PerformerEdit$performerUpdate.fromJson(
              (l$performerUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$PerformerEdit$performerUpdate? performerUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performerUpdate = performerUpdate;
    _resultData['performerUpdate'] = l$performerUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performerUpdate = performerUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$performerUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PerformerEdit || runtimeType != other.runtimeType) {
      return false;
    }
    final l$performerUpdate = performerUpdate;
    final lOther$performerUpdate = other.performerUpdate;
    if (l$performerUpdate != lOther$performerUpdate) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

const documentNodeMutationPerformerEdit = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PerformerEdit'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'PerformerUpdateInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'performerUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'PerformerFields'),
                  directives: [],
                ),
                FieldNode(
                  name: NameNode(value: 'details'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
    fragmentDefinitionPerformerFields,
  ],
);
Mutation$PerformerEdit _parserFn$Mutation$PerformerEdit(
  Map<String, dynamic> data,
) => Mutation$PerformerEdit.fromJson(data);
typedef OnMutationCompleted$Mutation$PerformerEdit = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$PerformerEdit?,
);

class Options$Mutation$PerformerEdit
    extends graphql.MutationOptions<Mutation$PerformerEdit> {
  Options$Mutation$PerformerEdit({
    String? operationName,
    required Variables$Mutation$PerformerEdit variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerEdit? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PerformerEdit? onCompleted,
    graphql.OnMutationUpdate<Mutation$PerformerEdit>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerEdit',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$PerformerEdit(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPerformerEdit,
         parserFn: _parserFn$Mutation$PerformerEdit,
       );

  final OnMutationCompleted$Mutation$PerformerEdit? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PerformerEdit
    extends graphql.WatchQueryOptions<Mutation$PerformerEdit> {
  WatchOptions$Mutation$PerformerEdit({
    String? operationName,
    required Variables$Mutation$PerformerEdit variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerEdit? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerEdit',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationPerformerEdit,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PerformerEdit,
       );
}

extension ClientExtension$Mutation$PerformerEdit on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PerformerEdit>> mutate$PerformerEdit(
    Options$Mutation$PerformerEdit options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$PerformerEdit> watchMutation$PerformerEdit(
    WatchOptions$Mutation$PerformerEdit options,
  ) => this.watchMutation(options);
}

class Mutation$PerformerEdit$performerUpdate
    implements Fragment$PerformerFields {
  Mutation$PerformerEdit$performerUpdate({
    required this.id,
    required this.name,
    this.disambiguation,
    this.image_path,
    this.country,
    this.birthdate,
    this.gender,
    required this.favorite,
    this.rating100,
    required this.scene_count,
    this.$__typename = 'Performer',
    this.details,
  });

  factory Mutation$PerformerEdit$performerUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$disambiguation = json['disambiguation'];
    final l$image_path = json['image_path'];
    final l$country = json['country'];
    final l$birthdate = json['birthdate'];
    final l$gender = json['gender'];
    final l$favorite = json['favorite'];
    final l$rating100 = json['rating100'];
    final l$scene_count = json['scene_count'];
    final l$$__typename = json['__typename'];
    final l$details = json['details'];
    return Mutation$PerformerEdit$performerUpdate(
      id: (l$id as String),
      name: (l$name as String),
      disambiguation: (l$disambiguation as String?),
      image_path: (l$image_path as String?),
      country: (l$country as String?),
      birthdate: (l$birthdate as String?),
      gender: l$gender == null
          ? null
          : fromJson$Enum$GenderEnum((l$gender as String)),
      favorite: (l$favorite as bool),
      rating100: (l$rating100 as int?),
      scene_count: (l$scene_count as int),
      $__typename: (l$$__typename as String),
      details: (l$details as String?),
    );
  }

  final String id;

  final String name;

  final String? disambiguation;

  final String? image_path;

  final String? country;

  final String? birthdate;

  final Enum$GenderEnum? gender;

  final bool favorite;

  final int? rating100;

  final int scene_count;

  final String $__typename;

  final String? details;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$disambiguation = disambiguation;
    _resultData['disambiguation'] = l$disambiguation;
    final l$image_path = image_path;
    _resultData['image_path'] = l$image_path;
    final l$country = country;
    _resultData['country'] = l$country;
    final l$birthdate = birthdate;
    _resultData['birthdate'] = l$birthdate;
    final l$gender = gender;
    _resultData['gender'] = l$gender == null
        ? null
        : toJson$Enum$GenderEnum(l$gender);
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    final l$details = details;
    _resultData['details'] = l$details;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$disambiguation = disambiguation;
    final l$image_path = image_path;
    final l$country = country;
    final l$birthdate = birthdate;
    final l$gender = gender;
    final l$favorite = favorite;
    final l$rating100 = rating100;
    final l$scene_count = scene_count;
    final l$$__typename = $__typename;
    final l$details = details;
    return Object.hashAll([
      l$id,
      l$name,
      l$disambiguation,
      l$image_path,
      l$country,
      l$birthdate,
      l$gender,
      l$favorite,
      l$rating100,
      l$scene_count,
      l$$__typename,
      l$details,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PerformerEdit$performerUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    final l$disambiguation = disambiguation;
    final lOther$disambiguation = other.disambiguation;
    if (l$disambiguation != lOther$disambiguation) {
      return false;
    }
    final l$image_path = image_path;
    final lOther$image_path = other.image_path;
    if (l$image_path != lOther$image_path) {
      return false;
    }
    final l$country = country;
    final lOther$country = other.country;
    if (l$country != lOther$country) {
      return false;
    }
    final l$birthdate = birthdate;
    final lOther$birthdate = other.birthdate;
    if (l$birthdate != lOther$birthdate) {
      return false;
    }
    final l$gender = gender;
    final lOther$gender = other.gender;
    if (l$gender != lOther$gender) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    final l$scene_count = scene_count;
    final lOther$scene_count = other.scene_count;
    if (l$scene_count != lOther$scene_count) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    final l$details = details;
    final lOther$details = other.details;
    if (l$details != lOther$details) {
      return false;
    }
    return true;
  }
}

class Variables$Mutation$PerformerSetFavorite {
  factory Variables$Mutation$PerformerSetFavorite({
    required String id,
    required bool favorite,
  }) => Variables$Mutation$PerformerSetFavorite._({
    r'id': id,
    r'favorite': favorite,
  });

  Variables$Mutation$PerformerSetFavorite._(this._$data);

  factory Variables$Mutation$PerformerSetFavorite.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    final l$favorite = data['favorite'];
    result$data['favorite'] = (l$favorite as bool);
    return Variables$Mutation$PerformerSetFavorite._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  bool get favorite => (_$data['favorite'] as bool);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    final l$favorite = favorite;
    result$data['favorite'] = l$favorite;
    return result$data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PerformerSetFavorite ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$favorite = favorite;
    return Object.hashAll([l$id, l$favorite]);
  }
}

class Mutation$PerformerSetFavorite {
  Mutation$PerformerSetFavorite({
    this.performerUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$PerformerSetFavorite.fromJson(Map<String, dynamic> json) {
    final l$performerUpdate = json['performerUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerSetFavorite(
      performerUpdate: l$performerUpdate == null
          ? null
          : Mutation$PerformerSetFavorite$performerUpdate.fromJson(
              (l$performerUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$PerformerSetFavorite$performerUpdate? performerUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performerUpdate = performerUpdate;
    _resultData['performerUpdate'] = l$performerUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performerUpdate = performerUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$performerUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PerformerSetFavorite ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performerUpdate = performerUpdate;
    final lOther$performerUpdate = other.performerUpdate;
    if (l$performerUpdate != lOther$performerUpdate) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

const documentNodeMutationPerformerSetFavorite = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PerformerSetFavorite'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'favorite')),
          type: NamedTypeNode(
            name: NameNode(value: 'Boolean'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'performerUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'id'),
                      value: VariableNode(name: NameNode(value: 'id')),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'favorite'),
                      value: VariableNode(name: NameNode(value: 'favorite')),
                    ),
                  ],
                ),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'id'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'favorite'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Mutation$PerformerSetFavorite _parserFn$Mutation$PerformerSetFavorite(
  Map<String, dynamic> data,
) => Mutation$PerformerSetFavorite.fromJson(data);
typedef OnMutationCompleted$Mutation$PerformerSetFavorite =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$PerformerSetFavorite?,
    );

class Options$Mutation$PerformerSetFavorite
    extends graphql.MutationOptions<Mutation$PerformerSetFavorite> {
  Options$Mutation$PerformerSetFavorite({
    String? operationName,
    required Variables$Mutation$PerformerSetFavorite variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerSetFavorite? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PerformerSetFavorite? onCompleted,
    graphql.OnMutationUpdate<Mutation$PerformerSetFavorite>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerSetFavorite',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$PerformerSetFavorite(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPerformerSetFavorite,
         parserFn: _parserFn$Mutation$PerformerSetFavorite,
       );

  final OnMutationCompleted$Mutation$PerformerSetFavorite?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PerformerSetFavorite
    extends graphql.WatchQueryOptions<Mutation$PerformerSetFavorite> {
  WatchOptions$Mutation$PerformerSetFavorite({
    String? operationName,
    required Variables$Mutation$PerformerSetFavorite variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerSetFavorite? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerSetFavorite',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationPerformerSetFavorite,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PerformerSetFavorite,
       );
}

extension ClientExtension$Mutation$PerformerSetFavorite
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PerformerSetFavorite>>
  mutate$PerformerSetFavorite(
    Options$Mutation$PerformerSetFavorite options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$PerformerSetFavorite>
  watchMutation$PerformerSetFavorite(
    WatchOptions$Mutation$PerformerSetFavorite options,
  ) => this.watchMutation(options);
}

class Mutation$PerformerSetFavorite$performerUpdate {
  Mutation$PerformerSetFavorite$performerUpdate({
    required this.id,
    required this.favorite,
    this.$__typename = 'Performer',
  });

  factory Mutation$PerformerSetFavorite$performerUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$favorite = json['favorite'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerSetFavorite$performerUpdate(
      id: (l$id as String),
      favorite: (l$favorite as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final bool favorite;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$favorite = favorite;
    _resultData['favorite'] = l$favorite;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$favorite = favorite;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$favorite, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PerformerSetFavorite$performerUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$favorite = favorite;
    final lOther$favorite = other.favorite;
    if (l$favorite != lOther$favorite) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

class Variables$Mutation$PerformerSetRating {
  factory Variables$Mutation$PerformerSetRating({
    required String id,
    int? rating100,
  }) => Variables$Mutation$PerformerSetRating._({
    r'id': id,
    if (rating100 != null) r'rating100': rating100,
  });

  Variables$Mutation$PerformerSetRating._(this._$data);

  factory Variables$Mutation$PerformerSetRating.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    if (data.containsKey('rating100')) {
      final l$rating100 = data['rating100'];
      result$data['rating100'] = (l$rating100 as int?);
    }
    return Variables$Mutation$PerformerSetRating._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  int? get rating100 => (_$data['rating100'] as int?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    if (_$data.containsKey('rating100')) {
      final l$rating100 = rating100;
      result$data['rating100'] = l$rating100;
    }
    return result$data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PerformerSetRating ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (_$data.containsKey('rating100') !=
        other._$data.containsKey('rating100')) {
      return false;
    }
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$rating100 = rating100;
    return Object.hashAll([
      l$id,
      _$data.containsKey('rating100') ? l$rating100 : const {},
    ]);
  }
}

class Mutation$PerformerSetRating {
  Mutation$PerformerSetRating({
    this.performerUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$PerformerSetRating.fromJson(Map<String, dynamic> json) {
    final l$performerUpdate = json['performerUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerSetRating(
      performerUpdate: l$performerUpdate == null
          ? null
          : Mutation$PerformerSetRating$performerUpdate.fromJson(
              (l$performerUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$PerformerSetRating$performerUpdate? performerUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performerUpdate = performerUpdate;
    _resultData['performerUpdate'] = l$performerUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performerUpdate = performerUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$performerUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PerformerSetRating ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performerUpdate = performerUpdate;
    final lOther$performerUpdate = other.performerUpdate;
    if (l$performerUpdate != lOther$performerUpdate) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

const documentNodeMutationPerformerSetRating = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PerformerSetRating'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'rating100')),
          type: NamedTypeNode(name: NameNode(value: 'Int'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'performerUpdate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'id'),
                      value: VariableNode(name: NameNode(value: 'id')),
                    ),
                    ObjectFieldNode(
                      name: NameNode(value: 'rating100'),
                      value: VariableNode(name: NameNode(value: 'rating100')),
                    ),
                  ],
                ),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'id'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'rating100'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Mutation$PerformerSetRating _parserFn$Mutation$PerformerSetRating(
  Map<String, dynamic> data,
) => Mutation$PerformerSetRating.fromJson(data);
typedef OnMutationCompleted$Mutation$PerformerSetRating =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$PerformerSetRating?,
    );

class Options$Mutation$PerformerSetRating
    extends graphql.MutationOptions<Mutation$PerformerSetRating> {
  Options$Mutation$PerformerSetRating({
    String? operationName,
    required Variables$Mutation$PerformerSetRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerSetRating? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PerformerSetRating? onCompleted,
    graphql.OnMutationUpdate<Mutation$PerformerSetRating>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerSetRating',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$PerformerSetRating(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPerformerSetRating,
         parserFn: _parserFn$Mutation$PerformerSetRating,
       );

  final OnMutationCompleted$Mutation$PerformerSetRating? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PerformerSetRating
    extends graphql.WatchQueryOptions<Mutation$PerformerSetRating> {
  WatchOptions$Mutation$PerformerSetRating({
    String? operationName,
    required Variables$Mutation$PerformerSetRating variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerSetRating? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerSetRating',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationPerformerSetRating,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PerformerSetRating,
       );
}

extension ClientExtension$Mutation$PerformerSetRating on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PerformerSetRating>>
  mutate$PerformerSetRating(
    Options$Mutation$PerformerSetRating options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$PerformerSetRating>
  watchMutation$PerformerSetRating(
    WatchOptions$Mutation$PerformerSetRating options,
  ) => this.watchMutation(options);
}

class Mutation$PerformerSetRating$performerUpdate {
  Mutation$PerformerSetRating$performerUpdate({
    required this.id,
    this.rating100,
    this.$__typename = 'Performer',
  });

  factory Mutation$PerformerSetRating$performerUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$rating100 = json['rating100'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerSetRating$performerUpdate(
      id: (l$id as String),
      rating100: (l$rating100 as int?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final int? rating100;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$rating100 = rating100;
    _resultData['rating100'] = l$rating100;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$rating100 = rating100;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$rating100, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PerformerSetRating$performerUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$rating100 = rating100;
    final lOther$rating100 = other.rating100;
    if (l$rating100 != lOther$rating100) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

class Variables$Mutation$PerformerCreate {
  factory Variables$Mutation$PerformerCreate({required String name}) =>
      Variables$Mutation$PerformerCreate._({r'name': name});

  Variables$Mutation$PerformerCreate._(this._$data);

  factory Variables$Mutation$PerformerCreate.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$name = data['name'];
    result$data['name'] = (l$name as String);
    return Variables$Mutation$PerformerCreate._(result$data);
  }

  Map<String, dynamic> _$data;

  String get name => (_$data['name'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$name = name;
    result$data['name'] = l$name;
    return result$data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PerformerCreate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$name = name;
    final lOther$name = other.name;
    if (l$name != lOther$name) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$name = name;
    return Object.hashAll([l$name]);
  }
}

class Mutation$PerformerCreate {
  Mutation$PerformerCreate({
    this.performerCreate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$PerformerCreate.fromJson(Map<String, dynamic> json) {
    final l$performerCreate = json['performerCreate'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerCreate(
      performerCreate: l$performerCreate == null
          ? null
          : Fragment$PerformerFields.fromJson(
              (l$performerCreate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$PerformerFields? performerCreate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performerCreate = performerCreate;
    _resultData['performerCreate'] = l$performerCreate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performerCreate = performerCreate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$performerCreate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PerformerCreate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performerCreate = performerCreate;
    final lOther$performerCreate = other.performerCreate;
    if (l$performerCreate != lOther$performerCreate) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

const documentNodeMutationPerformerCreate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PerformerCreate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'name')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'performerCreate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'name'),
                      value: VariableNode(name: NameNode(value: 'name')),
                    ),
                  ],
                ),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FragmentSpreadNode(
                  name: NameNode(value: 'PerformerFields'),
                  directives: [],
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
    fragmentDefinitionPerformerFields,
  ],
);
Mutation$PerformerCreate _parserFn$Mutation$PerformerCreate(
  Map<String, dynamic> data,
) => Mutation$PerformerCreate.fromJson(data);
typedef OnMutationCompleted$Mutation$PerformerCreate = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$PerformerCreate?,
);

class Options$Mutation$PerformerCreate
    extends graphql.MutationOptions<Mutation$PerformerCreate> {
  Options$Mutation$PerformerCreate({
    String? operationName,
    required Variables$Mutation$PerformerCreate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerCreate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PerformerCreate? onCompleted,
    graphql.OnMutationUpdate<Mutation$PerformerCreate>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerCreate',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$PerformerCreate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPerformerCreate,
         parserFn: _parserFn$Mutation$PerformerCreate,
       );

  final OnMutationCompleted$Mutation$PerformerCreate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PerformerCreate
    extends graphql.WatchQueryOptions<Mutation$PerformerCreate> {
  WatchOptions$Mutation$PerformerCreate({
    String? operationName,
    required Variables$Mutation$PerformerCreate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerCreate? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerCreate',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationPerformerCreate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PerformerCreate,
       );
}

extension ClientExtension$Mutation$PerformerCreate on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PerformerCreate>> mutate$PerformerCreate(
    Options$Mutation$PerformerCreate options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$PerformerCreate>
  watchMutation$PerformerCreate(
    WatchOptions$Mutation$PerformerCreate options,
  ) => this.watchMutation(options);
}

class Variables$Mutation$PerformerDestroy {
  factory Variables$Mutation$PerformerDestroy({required String id}) =>
      Variables$Mutation$PerformerDestroy._({r'id': id});

  Variables$Mutation$PerformerDestroy._(this._$data);

  factory Variables$Mutation$PerformerDestroy.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$PerformerDestroy._(result$data);
  }

  Map<String, dynamic> _$data;

  String get id => (_$data['id'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$id = id;
    result$data['id'] = l$id;
    return result$data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PerformerDestroy ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$id = id;
    return Object.hashAll([l$id]);
  }
}

class Mutation$PerformerDestroy {
  Mutation$PerformerDestroy({
    required this.performerDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$PerformerDestroy.fromJson(Map<String, dynamic> json) {
    final l$performerDestroy = json['performerDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerDestroy(
      performerDestroy: (l$performerDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool performerDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performerDestroy = performerDestroy;
    _resultData['performerDestroy'] = l$performerDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performerDestroy = performerDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$performerDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PerformerDestroy ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$performerDestroy = performerDestroy;
    final lOther$performerDestroy = other.performerDestroy;
    if (l$performerDestroy != lOther$performerDestroy) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

const documentNodeMutationPerformerDestroy = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PerformerDestroy'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'id')),
          type: NamedTypeNode(name: NameNode(value: 'ID'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'performerDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'id'),
                      value: VariableNode(name: NameNode(value: 'id')),
                    ),
                  ],
                ),
              ),
            ],
            directives: [],
            selectionSet: null,
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Mutation$PerformerDestroy _parserFn$Mutation$PerformerDestroy(
  Map<String, dynamic> data,
) => Mutation$PerformerDestroy.fromJson(data);
typedef OnMutationCompleted$Mutation$PerformerDestroy = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$PerformerDestroy?,
);

class Options$Mutation$PerformerDestroy
    extends graphql.MutationOptions<Mutation$PerformerDestroy> {
  Options$Mutation$PerformerDestroy({
    String? operationName,
    required Variables$Mutation$PerformerDestroy variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerDestroy? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PerformerDestroy? onCompleted,
    graphql.OnMutationUpdate<Mutation$PerformerDestroy>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerDestroy',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null
                     ? null
                     : _parserFn$Mutation$PerformerDestroy(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPerformerDestroy,
         parserFn: _parserFn$Mutation$PerformerDestroy,
       );

  final OnMutationCompleted$Mutation$PerformerDestroy? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PerformerDestroy
    extends graphql.WatchQueryOptions<Mutation$PerformerDestroy> {
  WatchOptions$Mutation$PerformerDestroy({
    String? operationName,
    required Variables$Mutation$PerformerDestroy variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerDestroy? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerDestroy',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationPerformerDestroy,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PerformerDestroy,
       );
}

extension ClientExtension$Mutation$PerformerDestroy on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PerformerDestroy>>
  mutate$PerformerDestroy(Options$Mutation$PerformerDestroy options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$PerformerDestroy>
  watchMutation$PerformerDestroy(
    WatchOptions$Mutation$PerformerDestroy options,
  ) => this.watchMutation(options);
}

class Variables$Mutation$PerformerMerge {
  factory Variables$Mutation$PerformerMerge({
    required Input$PerformerMergeInput input,
  }) => Variables$Mutation$PerformerMerge._({r'input': input});

  Variables$Mutation$PerformerMerge._(this._$data);

  factory Variables$Mutation$PerformerMerge.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$PerformerMergeInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$PerformerMerge._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$PerformerMergeInput get input =>
      (_$data['input'] as Input$PerformerMergeInput);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$input = input;
    result$data['input'] = l$input.toJson();
    return result$data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$PerformerMerge ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$input = input;
    final lOther$input = other.input;
    if (l$input != lOther$input) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$input = input;
    return Object.hashAll([l$input]);
  }
}

class Mutation$PerformerMerge {
  Mutation$PerformerMerge({
    required this.performerMerge,
    this.$__typename = 'Mutation',
  });

  factory Mutation$PerformerMerge.fromJson(Map<String, dynamic> json) {
    final l$performerMerge = json['performerMerge'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerMerge(
      performerMerge: Mutation$PerformerMerge$performerMerge.fromJson(
        (l$performerMerge as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$PerformerMerge$performerMerge performerMerge;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$performerMerge = performerMerge;
    _resultData['performerMerge'] = l$performerMerge.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$performerMerge = performerMerge;
    final l$$__typename = $__typename;
    return Object.hashAll([l$performerMerge, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PerformerMerge || runtimeType != other.runtimeType) {
      return false;
    }
    final l$performerMerge = performerMerge;
    final lOther$performerMerge = other.performerMerge;
    if (l$performerMerge != lOther$performerMerge) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

const documentNodeMutationPerformerMerge = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'PerformerMerge'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'PerformerMergeInput'),
            isNonNull: true,
          ),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'performerMerge'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'id'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
          FieldNode(
            name: NameNode(value: '__typename'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: null,
          ),
        ],
      ),
    ),
  ],
);
Mutation$PerformerMerge _parserFn$Mutation$PerformerMerge(
  Map<String, dynamic> data,
) => Mutation$PerformerMerge.fromJson(data);
typedef OnMutationCompleted$Mutation$PerformerMerge = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$PerformerMerge?,
);

class Options$Mutation$PerformerMerge
    extends graphql.MutationOptions<Mutation$PerformerMerge> {
  Options$Mutation$PerformerMerge({
    String? operationName,
    required Variables$Mutation$PerformerMerge variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerMerge? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$PerformerMerge? onCompleted,
    graphql.OnMutationUpdate<Mutation$PerformerMerge>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerMerge',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$PerformerMerge(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationPerformerMerge,
         parserFn: _parserFn$Mutation$PerformerMerge,
       );

  final OnMutationCompleted$Mutation$PerformerMerge? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$PerformerMerge
    extends graphql.WatchQueryOptions<Mutation$PerformerMerge> {
  WatchOptions$Mutation$PerformerMerge({
    String? operationName,
    required Variables$Mutation$PerformerMerge variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$PerformerMerge? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'PerformerMerge',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationPerformerMerge,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$PerformerMerge,
       );
}

extension ClientExtension$Mutation$PerformerMerge on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$PerformerMerge>> mutate$PerformerMerge(
    Options$Mutation$PerformerMerge options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$PerformerMerge> watchMutation$PerformerMerge(
    WatchOptions$Mutation$PerformerMerge options,
  ) => this.watchMutation(options);
}

class Mutation$PerformerMerge$performerMerge {
  Mutation$PerformerMerge$performerMerge({
    required this.id,
    this.$__typename = 'Performer',
  });

  factory Mutation$PerformerMerge$performerMerge.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$PerformerMerge$performerMerge(
      id: (l$id as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$PerformerMerge$performerMerge ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}
