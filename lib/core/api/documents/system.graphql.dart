import '../stash_schema.graphql.dart';

import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;

class Query$SystemStatus {
  Query$SystemStatus({required this.systemStatus, this.$__typename = 'Query'});

  factory Query$SystemStatus.fromJson(Map<String, dynamic> json) {
    final l$systemStatus = json['systemStatus'];
    final l$$__typename = json['__typename'];
    return Query$SystemStatus(
      systemStatus: Query$SystemStatus$systemStatus.fromJson(
        (l$systemStatus as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$SystemStatus$systemStatus systemStatus;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$systemStatus = systemStatus;
    _resultData['systemStatus'] = l$systemStatus.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$systemStatus = systemStatus;
    final l$$__typename = $__typename;
    return Object.hashAll([l$systemStatus, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SystemStatus || runtimeType != other.runtimeType) {
      return false;
    }
    final l$systemStatus = systemStatus;
    final lOther$systemStatus = other.systemStatus;
    if (l$systemStatus != lOther$systemStatus) {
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

const documentNodeQuerySystemStatus = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'SystemStatus'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'systemStatus'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'status'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'databaseSchema'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'appSchema'),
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
Query$SystemStatus _parserFn$Query$SystemStatus(Map<String, dynamic> data) =>
    Query$SystemStatus.fromJson(data);
typedef OnQueryComplete$Query$SystemStatus = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$SystemStatus?,
);

class Options$Query$SystemStatus
    extends graphql.QueryOptions<Query$SystemStatus> {
  Options$Query$SystemStatus({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SystemStatus? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$SystemStatus? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         operationName: operationName ?? 'SystemStatus',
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
                 data == null ? null : _parserFn$Query$SystemStatus(data),
               ),
         onError: onError,
         document: documentNodeQuerySystemStatus,
         parserFn: _parserFn$Query$SystemStatus,
       );

  final OnQueryComplete$Query$SystemStatus? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$SystemStatus
    extends graphql.WatchQueryOptions<Query$SystemStatus> {
  WatchOptions$Query$SystemStatus({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SystemStatus? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName ?? 'SystemStatus',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQuerySystemStatus,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$SystemStatus,
       );
}

class FetchMoreOptions$Query$SystemStatus extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$SystemStatus({
    required graphql.UpdateQuery updateQuery,
  }) : super(updateQuery: updateQuery, document: documentNodeQuerySystemStatus);
}

extension ClientExtension$Query$SystemStatus on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$SystemStatus>> query$SystemStatus([
    Options$Query$SystemStatus? options,
  ]) async => await this.query(options ?? Options$Query$SystemStatus());

  graphql.ObservableQuery<Query$SystemStatus> watchQuery$SystemStatus([
    WatchOptions$Query$SystemStatus? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$SystemStatus());

  void writeQuery$SystemStatus({
    required Query$SystemStatus data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQuerySystemStatus),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$SystemStatus? readQuery$SystemStatus({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQuerySystemStatus),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$SystemStatus.fromJson(result);
  }
}

class Query$SystemStatus$systemStatus {
  Query$SystemStatus$systemStatus({
    required this.status,
    this.databaseSchema,
    required this.appSchema,
    this.$__typename = 'SystemStatus',
  });

  factory Query$SystemStatus$systemStatus.fromJson(Map<String, dynamic> json) {
    final l$status = json['status'];
    final l$databaseSchema = json['databaseSchema'];
    final l$appSchema = json['appSchema'];
    final l$$__typename = json['__typename'];
    return Query$SystemStatus$systemStatus(
      status: fromJson$Enum$SystemStatusEnum((l$status as String)),
      databaseSchema: (l$databaseSchema as int?),
      appSchema: (l$appSchema as int),
      $__typename: (l$$__typename as String),
    );
  }

  final Enum$SystemStatusEnum status;

  final int? databaseSchema;

  final int appSchema;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$status = status;
    _resultData['status'] = toJson$Enum$SystemStatusEnum(l$status);
    final l$databaseSchema = databaseSchema;
    _resultData['databaseSchema'] = l$databaseSchema;
    final l$appSchema = appSchema;
    _resultData['appSchema'] = l$appSchema;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$status = status;
    final l$databaseSchema = databaseSchema;
    final l$appSchema = appSchema;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$status,
      l$databaseSchema,
      l$appSchema,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SystemStatus$systemStatus ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$status = status;
    final lOther$status = other.status;
    if (l$status != lOther$status) {
      return false;
    }
    final l$databaseSchema = databaseSchema;
    final lOther$databaseSchema = other.databaseSchema;
    if (l$databaseSchema != lOther$databaseSchema) {
      return false;
    }
    final l$appSchema = appSchema;
    final lOther$appSchema = other.appSchema;
    if (l$appSchema != lOther$appSchema) {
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

class Query$Version {
  Query$Version({required this.version, this.$__typename = 'Query'});

  factory Query$Version.fromJson(Map<String, dynamic> json) {
    final l$version = json['version'];
    final l$$__typename = json['__typename'];
    return Query$Version(
      version: Query$Version$version.fromJson(
        (l$version as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$Version$version version;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$version = version;
    _resultData['version'] = l$version.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$version = version;
    final l$$__typename = $__typename;
    return Object.hashAll([l$version, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Version || runtimeType != other.runtimeType) {
      return false;
    }
    final l$version = version;
    final lOther$version = other.version;
    if (l$version != lOther$version) {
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

const documentNodeQueryVersion = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'Version'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'version'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'version'),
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
Query$Version _parserFn$Query$Version(Map<String, dynamic> data) =>
    Query$Version.fromJson(data);
typedef OnQueryComplete$Query$Version = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$Version?,
);

class Options$Query$Version extends graphql.QueryOptions<Query$Version> {
  Options$Query$Version({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Version? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$Version? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         operationName: operationName ?? 'Version',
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
                 data == null ? null : _parserFn$Query$Version(data),
               ),
         onError: onError,
         document: documentNodeQueryVersion,
         parserFn: _parserFn$Query$Version,
       );

  final OnQueryComplete$Query$Version? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$Version
    extends graphql.WatchQueryOptions<Query$Version> {
  WatchOptions$Query$Version({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Version? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName ?? 'Version',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryVersion,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$Version,
       );
}

class FetchMoreOptions$Query$Version extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$Version({required graphql.UpdateQuery updateQuery})
    : super(updateQuery: updateQuery, document: documentNodeQueryVersion);
}

extension ClientExtension$Query$Version on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$Version>> query$Version([
    Options$Query$Version? options,
  ]) async => await this.query(options ?? Options$Query$Version());

  graphql.ObservableQuery<Query$Version> watchQuery$Version([
    WatchOptions$Query$Version? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$Version());

  void writeQuery$Version({
    required Query$Version data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryVersion),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$Version? readQuery$Version({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryVersion),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$Version.fromJson(result);
  }
}

class Query$Version$version {
  Query$Version$version({this.version, this.$__typename = 'Version'});

  factory Query$Version$version.fromJson(Map<String, dynamic> json) {
    final l$version = json['version'];
    final l$$__typename = json['__typename'];
    return Query$Version$version(
      version: (l$version as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String? version;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$version = version;
    _resultData['version'] = l$version;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$version = version;
    final l$$__typename = $__typename;
    return Object.hashAll([l$version, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Version$version || runtimeType != other.runtimeType) {
      return false;
    }
    final l$version = version;
    final lOther$version = other.version;
    if (l$version != lOther$version) {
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

class Query$Stats {
  Query$Stats({required this.stats, this.$__typename = 'Query'});

  factory Query$Stats.fromJson(Map<String, dynamic> json) {
    final l$stats = json['stats'];
    final l$$__typename = json['__typename'];
    return Query$Stats(
      stats: Query$Stats$stats.fromJson((l$stats as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$Stats$stats stats;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stats = stats;
    _resultData['stats'] = l$stats.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stats = stats;
    final l$$__typename = $__typename;
    return Object.hashAll([l$stats, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Stats || runtimeType != other.runtimeType) {
      return false;
    }
    final l$stats = stats;
    final lOther$stats = other.stats;
    if (l$stats != lOther$stats) {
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

const documentNodeQueryStats = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'Stats'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'stats'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'scene_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'scenes_size'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'scenes_duration'),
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
                  name: NameNode(value: 'images_size'),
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
                  name: NameNode(value: 'performer_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'studio_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'tag_count'),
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
Query$Stats _parserFn$Query$Stats(Map<String, dynamic> data) =>
    Query$Stats.fromJson(data);
typedef OnQueryComplete$Query$Stats = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$Stats?,
);

class Options$Query$Stats extends graphql.QueryOptions<Query$Stats> {
  Options$Query$Stats({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Stats? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$Stats? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         operationName: operationName ?? 'Stats',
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
                 data == null ? null : _parserFn$Query$Stats(data),
               ),
         onError: onError,
         document: documentNodeQueryStats,
         parserFn: _parserFn$Query$Stats,
       );

  final OnQueryComplete$Query$Stats? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$Stats extends graphql.WatchQueryOptions<Query$Stats> {
  WatchOptions$Query$Stats({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Stats? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName ?? 'Stats',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryStats,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$Stats,
       );
}

class FetchMoreOptions$Query$Stats extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$Stats({required graphql.UpdateQuery updateQuery})
    : super(updateQuery: updateQuery, document: documentNodeQueryStats);
}

extension ClientExtension$Query$Stats on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$Stats>> query$Stats([
    Options$Query$Stats? options,
  ]) async => await this.query(options ?? Options$Query$Stats());

  graphql.ObservableQuery<Query$Stats> watchQuery$Stats([
    WatchOptions$Query$Stats? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$Stats());

  void writeQuery$Stats({required Query$Stats data, bool broadcast = true}) =>
      this.writeQuery(
        graphql.Request(
          operation: graphql.Operation(document: documentNodeQueryStats),
        ),
        data: data.toJson(),
        broadcast: broadcast,
      );

  Query$Stats? readQuery$Stats({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryStats),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$Stats.fromJson(result);
  }
}

class Query$Stats$stats {
  Query$Stats$stats({
    required this.scene_count,
    required this.scenes_size,
    required this.scenes_duration,
    required this.image_count,
    required this.images_size,
    required this.gallery_count,
    required this.performer_count,
    required this.studio_count,
    required this.tag_count,
    this.$__typename = 'StatsResultType',
  });

  factory Query$Stats$stats.fromJson(Map<String, dynamic> json) {
    final l$scene_count = json['scene_count'];
    final l$scenes_size = json['scenes_size'];
    final l$scenes_duration = json['scenes_duration'];
    final l$image_count = json['image_count'];
    final l$images_size = json['images_size'];
    final l$gallery_count = json['gallery_count'];
    final l$performer_count = json['performer_count'];
    final l$studio_count = json['studio_count'];
    final l$tag_count = json['tag_count'];
    final l$$__typename = json['__typename'];
    return Query$Stats$stats(
      scene_count: (l$scene_count as int),
      scenes_size: (l$scenes_size as num).toDouble(),
      scenes_duration: (l$scenes_duration as num).toDouble(),
      image_count: (l$image_count as int),
      images_size: (l$images_size as num).toDouble(),
      gallery_count: (l$gallery_count as int),
      performer_count: (l$performer_count as int),
      studio_count: (l$studio_count as int),
      tag_count: (l$tag_count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int scene_count;

  final double scenes_size;

  final double scenes_duration;

  final int image_count;

  final double images_size;

  final int gallery_count;

  final int performer_count;

  final int studio_count;

  final int tag_count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$scene_count = scene_count;
    _resultData['scene_count'] = l$scene_count;
    final l$scenes_size = scenes_size;
    _resultData['scenes_size'] = l$scenes_size;
    final l$scenes_duration = scenes_duration;
    _resultData['scenes_duration'] = l$scenes_duration;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$images_size = images_size;
    _resultData['images_size'] = l$images_size;
    final l$gallery_count = gallery_count;
    _resultData['gallery_count'] = l$gallery_count;
    final l$performer_count = performer_count;
    _resultData['performer_count'] = l$performer_count;
    final l$studio_count = studio_count;
    _resultData['studio_count'] = l$studio_count;
    final l$tag_count = tag_count;
    _resultData['tag_count'] = l$tag_count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$scene_count = scene_count;
    final l$scenes_size = scenes_size;
    final l$scenes_duration = scenes_duration;
    final l$image_count = image_count;
    final l$images_size = images_size;
    final l$gallery_count = gallery_count;
    final l$performer_count = performer_count;
    final l$studio_count = studio_count;
    final l$tag_count = tag_count;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$scene_count,
      l$scenes_size,
      l$scenes_duration,
      l$image_count,
      l$images_size,
      l$gallery_count,
      l$performer_count,
      l$studio_count,
      l$tag_count,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Stats$stats || runtimeType != other.runtimeType) {
      return false;
    }
    final l$scene_count = scene_count;
    final lOther$scene_count = other.scene_count;
    if (l$scene_count != lOther$scene_count) {
      return false;
    }
    final l$scenes_size = scenes_size;
    final lOther$scenes_size = other.scenes_size;
    if (l$scenes_size != lOther$scenes_size) {
      return false;
    }
    final l$scenes_duration = scenes_duration;
    final lOther$scenes_duration = other.scenes_duration;
    if (l$scenes_duration != lOther$scenes_duration) {
      return false;
    }
    final l$image_count = image_count;
    final lOther$image_count = other.image_count;
    if (l$image_count != lOther$image_count) {
      return false;
    }
    final l$images_size = images_size;
    final lOther$images_size = other.images_size;
    if (l$images_size != lOther$images_size) {
      return false;
    }
    final l$gallery_count = gallery_count;
    final lOther$gallery_count = other.gallery_count;
    if (l$gallery_count != lOther$gallery_count) {
      return false;
    }
    final l$performer_count = performer_count;
    final lOther$performer_count = other.performer_count;
    if (l$performer_count != lOther$performer_count) {
      return false;
    }
    final l$studio_count = studio_count;
    final lOther$studio_count = other.studio_count;
    if (l$studio_count != lOther$studio_count) {
      return false;
    }
    final l$tag_count = tag_count;
    final lOther$tag_count = other.tag_count;
    if (l$tag_count != lOther$tag_count) {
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

class Query$ActivityStats {
  Query$ActivityStats({required this.stats, this.$__typename = 'Query'});

  factory Query$ActivityStats.fromJson(Map<String, dynamic> json) {
    final l$stats = json['stats'];
    final l$$__typename = json['__typename'];
    return Query$ActivityStats(
      stats: Query$ActivityStats$stats.fromJson(
        (l$stats as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$ActivityStats$stats stats;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$stats = stats;
    _resultData['stats'] = l$stats.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$stats = stats;
    final l$$__typename = $__typename;
    return Object.hashAll([l$stats, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ActivityStats || runtimeType != other.runtimeType) {
      return false;
    }
    final l$stats = stats;
    final lOther$stats = other.stats;
    if (l$stats != lOther$stats) {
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

const documentNodeQueryActivityStats = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ActivityStats'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'stats'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'total_play_count'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'total_play_duration'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'scenes_played'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'total_o_count'),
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
Query$ActivityStats _parserFn$Query$ActivityStats(Map<String, dynamic> data) =>
    Query$ActivityStats.fromJson(data);
typedef OnQueryComplete$Query$ActivityStats = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ActivityStats?,
);

class Options$Query$ActivityStats
    extends graphql.QueryOptions<Query$ActivityStats> {
  Options$Query$ActivityStats({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ActivityStats? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ActivityStats? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         operationName: operationName ?? 'ActivityStats',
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
                 data == null ? null : _parserFn$Query$ActivityStats(data),
               ),
         onError: onError,
         document: documentNodeQueryActivityStats,
         parserFn: _parserFn$Query$ActivityStats,
       );

  final OnQueryComplete$Query$ActivityStats? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ActivityStats
    extends graphql.WatchQueryOptions<Query$ActivityStats> {
  WatchOptions$Query$ActivityStats({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ActivityStats? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName ?? 'ActivityStats',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryActivityStats,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ActivityStats,
       );
}

class FetchMoreOptions$Query$ActivityStats extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ActivityStats({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQueryActivityStats,
       );
}

extension ClientExtension$Query$ActivityStats on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ActivityStats>> query$ActivityStats([
    Options$Query$ActivityStats? options,
  ]) async => await this.query(options ?? Options$Query$ActivityStats());

  graphql.ObservableQuery<Query$ActivityStats> watchQuery$ActivityStats([
    WatchOptions$Query$ActivityStats? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$ActivityStats());

  void writeQuery$ActivityStats({
    required Query$ActivityStats data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryActivityStats),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ActivityStats? readQuery$ActivityStats({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryActivityStats),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ActivityStats.fromJson(result);
  }
}

class Query$ActivityStats$stats {
  Query$ActivityStats$stats({
    required this.total_play_count,
    required this.total_play_duration,
    required this.scenes_played,
    required this.total_o_count,
    this.$__typename = 'StatsResultType',
  });

  factory Query$ActivityStats$stats.fromJson(Map<String, dynamic> json) {
    final l$total_play_count = json['total_play_count'];
    final l$total_play_duration = json['total_play_duration'];
    final l$scenes_played = json['scenes_played'];
    final l$total_o_count = json['total_o_count'];
    final l$$__typename = json['__typename'];
    return Query$ActivityStats$stats(
      total_play_count: (l$total_play_count as int),
      total_play_duration: (l$total_play_duration as num).toDouble(),
      scenes_played: (l$scenes_played as int),
      total_o_count: (l$total_o_count as int),
      $__typename: (l$$__typename as String),
    );
  }

  final int total_play_count;

  final double total_play_duration;

  final int scenes_played;

  final int total_o_count;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$total_play_count = total_play_count;
    _resultData['total_play_count'] = l$total_play_count;
    final l$total_play_duration = total_play_duration;
    _resultData['total_play_duration'] = l$total_play_duration;
    final l$scenes_played = scenes_played;
    _resultData['scenes_played'] = l$scenes_played;
    final l$total_o_count = total_o_count;
    _resultData['total_o_count'] = l$total_o_count;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$total_play_count = total_play_count;
    final l$total_play_duration = total_play_duration;
    final l$scenes_played = scenes_played;
    final l$total_o_count = total_o_count;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$total_play_count,
      l$total_play_duration,
      l$scenes_played,
      l$total_o_count,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ActivityStats$stats ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$total_play_count = total_play_count;
    final lOther$total_play_count = other.total_play_count;
    if (l$total_play_count != lOther$total_play_count) {
      return false;
    }
    final l$total_play_duration = total_play_duration;
    final lOther$total_play_duration = other.total_play_duration;
    if (l$total_play_duration != lOther$total_play_duration) {
      return false;
    }
    final l$scenes_played = scenes_played;
    final lOther$scenes_played = other.scenes_played;
    if (l$scenes_played != lOther$scenes_played) {
      return false;
    }
    final l$total_o_count = total_o_count;
    final lOther$total_o_count = other.total_o_count;
    if (l$total_o_count != lOther$total_o_count) {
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

class Query$SavedSceneFilters {
  Query$SavedSceneFilters({
    required this.findSavedFilters,
    this.$__typename = 'Query',
  });

  factory Query$SavedSceneFilters.fromJson(Map<String, dynamic> json) {
    final l$findSavedFilters = json['findSavedFilters'];
    final l$$__typename = json['__typename'];
    return Query$SavedSceneFilters(
      findSavedFilters: (l$findSavedFilters as List<dynamic>)
          .map(
            (e) => Query$SavedSceneFilters$findSavedFilters.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$SavedSceneFilters$findSavedFilters> findSavedFilters;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findSavedFilters = findSavedFilters;
    _resultData['findSavedFilters'] = l$findSavedFilters
        .map((e) => e.toJson())
        .toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findSavedFilters = findSavedFilters;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$findSavedFilters.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SavedSceneFilters || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findSavedFilters = findSavedFilters;
    final lOther$findSavedFilters = other.findSavedFilters;
    if (l$findSavedFilters.length != lOther$findSavedFilters.length) {
      return false;
    }
    for (int i = 0; i < l$findSavedFilters.length; i++) {
      final l$findSavedFilters$entry = l$findSavedFilters[i];
      final lOther$findSavedFilters$entry = lOther$findSavedFilters[i];
      if (l$findSavedFilters$entry != lOther$findSavedFilters$entry) {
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

const documentNodeQuerySavedSceneFilters = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'SavedSceneFilters'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'findSavedFilters'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'mode'),
                value: EnumValueNode(name: NameNode(value: 'SCENES')),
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
                  name: NameNode(value: 'name'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'find_filter'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'q'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'sort'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'direction'),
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
                  name: NameNode(value: 'object_filter'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'ui_options'),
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
Query$SavedSceneFilters _parserFn$Query$SavedSceneFilters(
  Map<String, dynamic> data,
) => Query$SavedSceneFilters.fromJson(data);
typedef OnQueryComplete$Query$SavedSceneFilters = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$SavedSceneFilters?,
);

class Options$Query$SavedSceneFilters
    extends graphql.QueryOptions<Query$SavedSceneFilters> {
  Options$Query$SavedSceneFilters({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SavedSceneFilters? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$SavedSceneFilters? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         operationName: operationName ?? 'SavedSceneFilters',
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
                 data == null ? null : _parserFn$Query$SavedSceneFilters(data),
               ),
         onError: onError,
         document: documentNodeQuerySavedSceneFilters,
         parserFn: _parserFn$Query$SavedSceneFilters,
       );

  final OnQueryComplete$Query$SavedSceneFilters? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$SavedSceneFilters
    extends graphql.WatchQueryOptions<Query$SavedSceneFilters> {
  WatchOptions$Query$SavedSceneFilters({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$SavedSceneFilters? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName ?? 'SavedSceneFilters',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQuerySavedSceneFilters,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$SavedSceneFilters,
       );
}

class FetchMoreOptions$Query$SavedSceneFilters
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$SavedSceneFilters({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQuerySavedSceneFilters,
       );
}

extension ClientExtension$Query$SavedSceneFilters on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$SavedSceneFilters>> query$SavedSceneFilters([
    Options$Query$SavedSceneFilters? options,
  ]) async => await this.query(options ?? Options$Query$SavedSceneFilters());

  graphql.ObservableQuery<Query$SavedSceneFilters>
  watchQuery$SavedSceneFilters([
    WatchOptions$Query$SavedSceneFilters? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$SavedSceneFilters());

  void writeQuery$SavedSceneFilters({
    required Query$SavedSceneFilters data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(
        document: documentNodeQuerySavedSceneFilters,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$SavedSceneFilters? readQuery$SavedSceneFilters({
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQuerySavedSceneFilters,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$SavedSceneFilters.fromJson(result);
  }
}

class Query$SavedSceneFilters$findSavedFilters {
  Query$SavedSceneFilters$findSavedFilters({
    required this.id,
    required this.name,
    this.find_filter,
    this.object_filter,
    this.ui_options,
    this.$__typename = 'SavedFilter',
  });

  factory Query$SavedSceneFilters$findSavedFilters.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$name = json['name'];
    final l$find_filter = json['find_filter'];
    final l$object_filter = json['object_filter'];
    final l$ui_options = json['ui_options'];
    final l$$__typename = json['__typename'];
    return Query$SavedSceneFilters$findSavedFilters(
      id: (l$id as String),
      name: (l$name as String),
      find_filter: l$find_filter == null
          ? null
          : Query$SavedSceneFilters$findSavedFilters$find_filter.fromJson(
              (l$find_filter as Map<String, dynamic>),
            ),
      object_filter: (l$object_filter as Map<String, dynamic>?),
      ui_options: (l$ui_options as Map<String, dynamic>?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String name;

  final Query$SavedSceneFilters$findSavedFilters$find_filter? find_filter;

  final Map<String, dynamic>? object_filter;

  final Map<String, dynamic>? ui_options;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$name = name;
    _resultData['name'] = l$name;
    final l$find_filter = find_filter;
    _resultData['find_filter'] = l$find_filter?.toJson();
    final l$object_filter = object_filter;
    _resultData['object_filter'] = l$object_filter;
    final l$ui_options = ui_options;
    _resultData['ui_options'] = l$ui_options;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$name = name;
    final l$find_filter = find_filter;
    final l$object_filter = object_filter;
    final l$ui_options = ui_options;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$name,
      l$find_filter,
      l$object_filter,
      l$ui_options,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SavedSceneFilters$findSavedFilters ||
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
    final l$find_filter = find_filter;
    final lOther$find_filter = other.find_filter;
    if (l$find_filter != lOther$find_filter) {
      return false;
    }
    final l$object_filter = object_filter;
    final lOther$object_filter = other.object_filter;
    if (l$object_filter != lOther$object_filter) {
      return false;
    }
    final l$ui_options = ui_options;
    final lOther$ui_options = other.ui_options;
    if (l$ui_options != lOther$ui_options) {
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

class Query$SavedSceneFilters$findSavedFilters$find_filter {
  Query$SavedSceneFilters$findSavedFilters$find_filter({
    this.q,
    this.sort,
    this.direction,
    this.$__typename = 'SavedFindFilterType',
  });

  factory Query$SavedSceneFilters$findSavedFilters$find_filter.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$q = json['q'];
    final l$sort = json['sort'];
    final l$direction = json['direction'];
    final l$$__typename = json['__typename'];
    return Query$SavedSceneFilters$findSavedFilters$find_filter(
      q: (l$q as String?),
      sort: (l$sort as String?),
      direction: l$direction == null
          ? null
          : fromJson$Enum$SortDirectionEnum((l$direction as String)),
      $__typename: (l$$__typename as String),
    );
  }

  final String? q;

  final String? sort;

  final Enum$SortDirectionEnum? direction;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$q = q;
    _resultData['q'] = l$q;
    final l$sort = sort;
    _resultData['sort'] = l$sort;
    final l$direction = direction;
    _resultData['direction'] = l$direction == null
        ? null
        : toJson$Enum$SortDirectionEnum(l$direction);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$q = q;
    final l$sort = sort;
    final l$direction = direction;
    final l$$__typename = $__typename;
    return Object.hashAll([l$q, l$sort, l$direction, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$SavedSceneFilters$findSavedFilters$find_filter ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$q = q;
    final lOther$q = other.q;
    if (l$q != lOther$q) {
      return false;
    }
    final l$sort = sort;
    final lOther$sort = other.sort;
    if (l$sort != lOther$sort) {
      return false;
    }
    final l$direction = direction;
    final lOther$direction = other.direction;
    if (l$direction != lOther$direction) {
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

class Variables$Mutation$SaveFilter {
  factory Variables$Mutation$SaveFilter({
    required Input$SaveFilterInput input,
  }) => Variables$Mutation$SaveFilter._({r'input': input});

  Variables$Mutation$SaveFilter._(this._$data);

  factory Variables$Mutation$SaveFilter.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$SaveFilterInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$SaveFilter._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$SaveFilterInput get input => (_$data['input'] as Input$SaveFilterInput);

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
    if (other is! Variables$Mutation$SaveFilter ||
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

class Mutation$SaveFilter {
  Mutation$SaveFilter({
    required this.saveFilter,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SaveFilter.fromJson(Map<String, dynamic> json) {
    final l$saveFilter = json['saveFilter'];
    final l$$__typename = json['__typename'];
    return Mutation$SaveFilter(
      saveFilter: Mutation$SaveFilter$saveFilter.fromJson(
        (l$saveFilter as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$SaveFilter$saveFilter saveFilter;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$saveFilter = saveFilter;
    _resultData['saveFilter'] = l$saveFilter.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$saveFilter = saveFilter;
    final l$$__typename = $__typename;
    return Object.hashAll([l$saveFilter, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SaveFilter || runtimeType != other.runtimeType) {
      return false;
    }
    final l$saveFilter = saveFilter;
    final lOther$saveFilter = other.saveFilter;
    if (l$saveFilter != lOther$saveFilter) {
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

const documentNodeMutationSaveFilter = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SaveFilter'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'SaveFilterInput'),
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
            name: NameNode(value: 'saveFilter'),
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
Mutation$SaveFilter _parserFn$Mutation$SaveFilter(Map<String, dynamic> data) =>
    Mutation$SaveFilter.fromJson(data);
typedef OnMutationCompleted$Mutation$SaveFilter = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$SaveFilter?,
);

class Options$Mutation$SaveFilter
    extends graphql.MutationOptions<Mutation$SaveFilter> {
  Options$Mutation$SaveFilter({
    String? operationName,
    required Variables$Mutation$SaveFilter variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SaveFilter? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SaveFilter? onCompleted,
    graphql.OnMutationUpdate<Mutation$SaveFilter>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'SaveFilter',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$SaveFilter(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSaveFilter,
         parserFn: _parserFn$Mutation$SaveFilter,
       );

  final OnMutationCompleted$Mutation$SaveFilter? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SaveFilter
    extends graphql.WatchQueryOptions<Mutation$SaveFilter> {
  WatchOptions$Mutation$SaveFilter({
    String? operationName,
    required Variables$Mutation$SaveFilter variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SaveFilter? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'SaveFilter',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationSaveFilter,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SaveFilter,
       );
}

extension ClientExtension$Mutation$SaveFilter on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SaveFilter>> mutate$SaveFilter(
    Options$Mutation$SaveFilter options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SaveFilter> watchMutation$SaveFilter(
    WatchOptions$Mutation$SaveFilter options,
  ) => this.watchMutation(options);
}

class Mutation$SaveFilter$saveFilter {
  Mutation$SaveFilter$saveFilter({
    required this.id,
    this.$__typename = 'SavedFilter',
  });

  factory Mutation$SaveFilter$saveFilter.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$SaveFilter$saveFilter(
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
    if (other is! Mutation$SaveFilter$saveFilter ||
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

class Variables$Mutation$DestroySavedFilter {
  factory Variables$Mutation$DestroySavedFilter({required String id}) =>
      Variables$Mutation$DestroySavedFilter._({r'id': id});

  Variables$Mutation$DestroySavedFilter._(this._$data);

  factory Variables$Mutation$DestroySavedFilter.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$DestroySavedFilter._(result$data);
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
    if (other is! Variables$Mutation$DestroySavedFilter ||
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

class Mutation$DestroySavedFilter {
  Mutation$DestroySavedFilter({
    required this.destroySavedFilter,
    this.$__typename = 'Mutation',
  });

  factory Mutation$DestroySavedFilter.fromJson(Map<String, dynamic> json) {
    final l$destroySavedFilter = json['destroySavedFilter'];
    final l$$__typename = json['__typename'];
    return Mutation$DestroySavedFilter(
      destroySavedFilter: (l$destroySavedFilter as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool destroySavedFilter;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$destroySavedFilter = destroySavedFilter;
    _resultData['destroySavedFilter'] = l$destroySavedFilter;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$destroySavedFilter = destroySavedFilter;
    final l$$__typename = $__typename;
    return Object.hashAll([l$destroySavedFilter, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$DestroySavedFilter ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$destroySavedFilter = destroySavedFilter;
    final lOther$destroySavedFilter = other.destroySavedFilter;
    if (l$destroySavedFilter != lOther$destroySavedFilter) {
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

const documentNodeMutationDestroySavedFilter = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'DestroySavedFilter'),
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
            name: NameNode(value: 'destroySavedFilter'),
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
Mutation$DestroySavedFilter _parserFn$Mutation$DestroySavedFilter(
  Map<String, dynamic> data,
) => Mutation$DestroySavedFilter.fromJson(data);
typedef OnMutationCompleted$Mutation$DestroySavedFilter =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$DestroySavedFilter?,
    );

class Options$Mutation$DestroySavedFilter
    extends graphql.MutationOptions<Mutation$DestroySavedFilter> {
  Options$Mutation$DestroySavedFilter({
    String? operationName,
    required Variables$Mutation$DestroySavedFilter variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$DestroySavedFilter? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$DestroySavedFilter? onCompleted,
    graphql.OnMutationUpdate<Mutation$DestroySavedFilter>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'DestroySavedFilter',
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
                     : _parserFn$Mutation$DestroySavedFilter(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationDestroySavedFilter,
         parserFn: _parserFn$Mutation$DestroySavedFilter,
       );

  final OnMutationCompleted$Mutation$DestroySavedFilter? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$DestroySavedFilter
    extends graphql.WatchQueryOptions<Mutation$DestroySavedFilter> {
  WatchOptions$Mutation$DestroySavedFilter({
    String? operationName,
    required Variables$Mutation$DestroySavedFilter variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$DestroySavedFilter? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'DestroySavedFilter',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationDestroySavedFilter,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$DestroySavedFilter,
       );
}

extension ClientExtension$Mutation$DestroySavedFilter on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$DestroySavedFilter>>
  mutate$DestroySavedFilter(
    Options$Mutation$DestroySavedFilter options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$DestroySavedFilter>
  watchMutation$DestroySavedFilter(
    WatchOptions$Mutation$DestroySavedFilter options,
  ) => this.watchMutation(options);
}

class Query$LatestVersion {
  Query$LatestVersion({
    required this.latestversion,
    this.$__typename = 'Query',
  });

  factory Query$LatestVersion.fromJson(Map<String, dynamic> json) {
    final l$latestversion = json['latestversion'];
    final l$$__typename = json['__typename'];
    return Query$LatestVersion(
      latestversion: Query$LatestVersion$latestversion.fromJson(
        (l$latestversion as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$LatestVersion$latestversion latestversion;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$latestversion = latestversion;
    _resultData['latestversion'] = l$latestversion.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$latestversion = latestversion;
    final l$$__typename = $__typename;
    return Object.hashAll([l$latestversion, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$LatestVersion || runtimeType != other.runtimeType) {
      return false;
    }
    final l$latestversion = latestversion;
    final lOther$latestversion = other.latestversion;
    if (l$latestversion != lOther$latestversion) {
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

const documentNodeQueryLatestVersion = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'LatestVersion'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'latestversion'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'version'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'shorthash'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'release_date'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'url'),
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
Query$LatestVersion _parserFn$Query$LatestVersion(Map<String, dynamic> data) =>
    Query$LatestVersion.fromJson(data);
typedef OnQueryComplete$Query$LatestVersion = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$LatestVersion?,
);

class Options$Query$LatestVersion
    extends graphql.QueryOptions<Query$LatestVersion> {
  Options$Query$LatestVersion({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$LatestVersion? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$LatestVersion? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         operationName: operationName ?? 'LatestVersion',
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
                 data == null ? null : _parserFn$Query$LatestVersion(data),
               ),
         onError: onError,
         document: documentNodeQueryLatestVersion,
         parserFn: _parserFn$Query$LatestVersion,
       );

  final OnQueryComplete$Query$LatestVersion? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$LatestVersion
    extends graphql.WatchQueryOptions<Query$LatestVersion> {
  WatchOptions$Query$LatestVersion({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$LatestVersion? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName ?? 'LatestVersion',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryLatestVersion,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$LatestVersion,
       );
}

class FetchMoreOptions$Query$LatestVersion extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$LatestVersion({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQueryLatestVersion,
       );
}

extension ClientExtension$Query$LatestVersion on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$LatestVersion>> query$LatestVersion([
    Options$Query$LatestVersion? options,
  ]) async => await this.query(options ?? Options$Query$LatestVersion());

  graphql.ObservableQuery<Query$LatestVersion> watchQuery$LatestVersion([
    WatchOptions$Query$LatestVersion? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$LatestVersion());

  void writeQuery$LatestVersion({
    required Query$LatestVersion data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryLatestVersion),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$LatestVersion? readQuery$LatestVersion({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryLatestVersion),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$LatestVersion.fromJson(result);
  }
}

class Query$LatestVersion$latestversion {
  Query$LatestVersion$latestversion({
    required this.version,
    required this.shorthash,
    required this.release_date,
    required this.url,
    this.$__typename = 'LatestVersion',
  });

  factory Query$LatestVersion$latestversion.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$version = json['version'];
    final l$shorthash = json['shorthash'];
    final l$release_date = json['release_date'];
    final l$url = json['url'];
    final l$$__typename = json['__typename'];
    return Query$LatestVersion$latestversion(
      version: (l$version as String),
      shorthash: (l$shorthash as String),
      release_date: (l$release_date as String),
      url: (l$url as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String version;

  final String shorthash;

  final String release_date;

  final String url;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$version = version;
    _resultData['version'] = l$version;
    final l$shorthash = shorthash;
    _resultData['shorthash'] = l$shorthash;
    final l$release_date = release_date;
    _resultData['release_date'] = l$release_date;
    final l$url = url;
    _resultData['url'] = l$url;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$version = version;
    final l$shorthash = shorthash;
    final l$release_date = release_date;
    final l$url = url;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$version,
      l$shorthash,
      l$release_date,
      l$url,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$LatestVersion$latestversion ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$version = version;
    final lOther$version = other.version;
    if (l$version != lOther$version) {
      return false;
    }
    final l$shorthash = shorthash;
    final lOther$shorthash = other.shorthash;
    if (l$shorthash != lOther$shorthash) {
      return false;
    }
    final l$release_date = release_date;
    final lOther$release_date = other.release_date;
    if (l$release_date != lOther$release_date) {
      return false;
    }
    final l$url = url;
    final lOther$url = other.url;
    if (l$url != lOther$url) {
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

class Query$ServerLogs {
  Query$ServerLogs({required this.logs, this.$__typename = 'Query'});

  factory Query$ServerLogs.fromJson(Map<String, dynamic> json) {
    final l$logs = json['logs'];
    final l$$__typename = json['__typename'];
    return Query$ServerLogs(
      logs: (l$logs as List<dynamic>)
          .map(
            (e) => Query$ServerLogs$logs.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$ServerLogs$logs> logs;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$logs = logs;
    _resultData['logs'] = l$logs.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$logs = logs;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$logs.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ServerLogs || runtimeType != other.runtimeType) {
      return false;
    }
    final l$logs = logs;
    final lOther$logs = other.logs;
    if (l$logs.length != lOther$logs.length) {
      return false;
    }
    for (int i = 0; i < l$logs.length; i++) {
      final l$logs$entry = l$logs[i];
      final lOther$logs$entry = lOther$logs[i];
      if (l$logs$entry != lOther$logs$entry) {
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

const documentNodeQueryServerLogs = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'ServerLogs'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'logs'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'time'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'level'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'message'),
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
Query$ServerLogs _parserFn$Query$ServerLogs(Map<String, dynamic> data) =>
    Query$ServerLogs.fromJson(data);
typedef OnQueryComplete$Query$ServerLogs = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$ServerLogs?,
);

class Options$Query$ServerLogs extends graphql.QueryOptions<Query$ServerLogs> {
  Options$Query$ServerLogs({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ServerLogs? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$ServerLogs? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         operationName: operationName ?? 'ServerLogs',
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
                 data == null ? null : _parserFn$Query$ServerLogs(data),
               ),
         onError: onError,
         document: documentNodeQueryServerLogs,
         parserFn: _parserFn$Query$ServerLogs,
       );

  final OnQueryComplete$Query$ServerLogs? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$ServerLogs
    extends graphql.WatchQueryOptions<Query$ServerLogs> {
  WatchOptions$Query$ServerLogs({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$ServerLogs? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName ?? 'ServerLogs',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryServerLogs,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$ServerLogs,
       );
}

class FetchMoreOptions$Query$ServerLogs extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$ServerLogs({required graphql.UpdateQuery updateQuery})
    : super(updateQuery: updateQuery, document: documentNodeQueryServerLogs);
}

extension ClientExtension$Query$ServerLogs on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$ServerLogs>> query$ServerLogs([
    Options$Query$ServerLogs? options,
  ]) async => await this.query(options ?? Options$Query$ServerLogs());

  graphql.ObservableQuery<Query$ServerLogs> watchQuery$ServerLogs([
    WatchOptions$Query$ServerLogs? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$ServerLogs());

  void writeQuery$ServerLogs({
    required Query$ServerLogs data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryServerLogs),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$ServerLogs? readQuery$ServerLogs({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryServerLogs),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$ServerLogs.fromJson(result);
  }
}

class Query$ServerLogs$logs {
  Query$ServerLogs$logs({
    required this.time,
    required this.level,
    required this.message,
    this.$__typename = 'LogEntry',
  });

  factory Query$ServerLogs$logs.fromJson(Map<String, dynamic> json) {
    final l$time = json['time'];
    final l$level = json['level'];
    final l$message = json['message'];
    final l$$__typename = json['__typename'];
    return Query$ServerLogs$logs(
      time: (l$time as String),
      level: fromJson$Enum$LogLevel((l$level as String)),
      message: (l$message as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String time;

  final Enum$LogLevel level;

  final String message;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$time = time;
    _resultData['time'] = l$time;
    final l$level = level;
    _resultData['level'] = toJson$Enum$LogLevel(l$level);
    final l$message = message;
    _resultData['message'] = l$message;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$time = time;
    final l$level = level;
    final l$message = message;
    final l$$__typename = $__typename;
    return Object.hashAll([l$time, l$level, l$message, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$ServerLogs$logs || runtimeType != other.runtimeType) {
      return false;
    }
    final l$time = time;
    final lOther$time = other.time;
    if (l$time != lOther$time) {
      return false;
    }
    final l$level = level;
    final lOther$level = other.level;
    if (l$level != lOther$level) {
      return false;
    }
    final l$message = message;
    final lOther$message = other.message;
    if (l$message != lOther$message) {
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

class Variables$Mutation$Migrate {
  factory Variables$Mutation$Migrate({required String backupPath}) =>
      Variables$Mutation$Migrate._({r'backupPath': backupPath});

  Variables$Mutation$Migrate._(this._$data);

  factory Variables$Mutation$Migrate.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$backupPath = data['backupPath'];
    result$data['backupPath'] = (l$backupPath as String);
    return Variables$Mutation$Migrate._(result$data);
  }

  Map<String, dynamic> _$data;

  String get backupPath => (_$data['backupPath'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$backupPath = backupPath;
    result$data['backupPath'] = l$backupPath;
    return result$data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$Migrate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$backupPath = backupPath;
    final lOther$backupPath = other.backupPath;
    if (l$backupPath != lOther$backupPath) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$backupPath = backupPath;
    return Object.hashAll([l$backupPath]);
  }
}

class Mutation$Migrate {
  Mutation$Migrate({required this.migrate, this.$__typename = 'Mutation'});

  factory Mutation$Migrate.fromJson(Map<String, dynamic> json) {
    final l$migrate = json['migrate'];
    final l$$__typename = json['__typename'];
    return Mutation$Migrate(
      migrate: (l$migrate as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String migrate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$migrate = migrate;
    _resultData['migrate'] = l$migrate;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$migrate = migrate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$migrate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$Migrate || runtimeType != other.runtimeType) {
      return false;
    }
    final l$migrate = migrate;
    final lOther$migrate = other.migrate;
    if (l$migrate != lOther$migrate) {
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

const documentNodeMutationMigrate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'Migrate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'backupPath')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'migrate'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'backupPath'),
                      value: VariableNode(name: NameNode(value: 'backupPath')),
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
Mutation$Migrate _parserFn$Mutation$Migrate(Map<String, dynamic> data) =>
    Mutation$Migrate.fromJson(data);
typedef OnMutationCompleted$Mutation$Migrate = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$Migrate?,
);

class Options$Mutation$Migrate
    extends graphql.MutationOptions<Mutation$Migrate> {
  Options$Mutation$Migrate({
    String? operationName,
    required Variables$Mutation$Migrate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$Migrate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$Migrate? onCompleted,
    graphql.OnMutationUpdate<Mutation$Migrate>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'Migrate',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$Migrate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationMigrate,
         parserFn: _parserFn$Mutation$Migrate,
       );

  final OnMutationCompleted$Mutation$Migrate? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$Migrate
    extends graphql.WatchQueryOptions<Mutation$Migrate> {
  WatchOptions$Mutation$Migrate({
    String? operationName,
    required Variables$Mutation$Migrate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$Migrate? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'Migrate',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationMigrate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$Migrate,
       );
}

extension ClientExtension$Mutation$Migrate on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$Migrate>> mutate$Migrate(
    Options$Mutation$Migrate options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$Migrate> watchMutation$Migrate(
    WatchOptions$Mutation$Migrate options,
  ) => this.watchMutation(options);
}

class Mutation$BackupDatabase {
  Mutation$BackupDatabase({this.backupDatabase, this.$__typename = 'Mutation'});

  factory Mutation$BackupDatabase.fromJson(Map<String, dynamic> json) {
    final l$backupDatabase = json['backupDatabase'];
    final l$$__typename = json['__typename'];
    return Mutation$BackupDatabase(
      backupDatabase: (l$backupDatabase as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String? backupDatabase;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$backupDatabase = backupDatabase;
    _resultData['backupDatabase'] = l$backupDatabase;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$backupDatabase = backupDatabase;
    final l$$__typename = $__typename;
    return Object.hashAll([l$backupDatabase, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$BackupDatabase || runtimeType != other.runtimeType) {
      return false;
    }
    final l$backupDatabase = backupDatabase;
    final lOther$backupDatabase = other.backupDatabase;
    if (l$backupDatabase != lOther$backupDatabase) {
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

const documentNodeMutationBackupDatabase = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'BackupDatabase'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'backupDatabase'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: ObjectValueNode(
                  fields: [
                    ObjectFieldNode(
                      name: NameNode(value: 'download'),
                      value: BooleanValueNode(value: false),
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
Mutation$BackupDatabase _parserFn$Mutation$BackupDatabase(
  Map<String, dynamic> data,
) => Mutation$BackupDatabase.fromJson(data);
typedef OnMutationCompleted$Mutation$BackupDatabase = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$BackupDatabase?,
);

class Options$Mutation$BackupDatabase
    extends graphql.MutationOptions<Mutation$BackupDatabase> {
  Options$Mutation$BackupDatabase({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BackupDatabase? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$BackupDatabase? onCompleted,
    graphql.OnMutationUpdate<Mutation$BackupDatabase>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName ?? 'BackupDatabase',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$BackupDatabase(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationBackupDatabase,
         parserFn: _parserFn$Mutation$BackupDatabase,
       );

  final OnMutationCompleted$Mutation$BackupDatabase? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$BackupDatabase
    extends graphql.WatchQueryOptions<Mutation$BackupDatabase> {
  WatchOptions$Mutation$BackupDatabase({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$BackupDatabase? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName ?? 'BackupDatabase',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationBackupDatabase,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$BackupDatabase,
       );
}

extension ClientExtension$Mutation$BackupDatabase on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$BackupDatabase>> mutate$BackupDatabase([
    Options$Mutation$BackupDatabase? options,
  ]) async => await this.mutate(options ?? Options$Mutation$BackupDatabase());

  graphql.ObservableQuery<Mutation$BackupDatabase>
  watchMutation$BackupDatabase([
    WatchOptions$Mutation$BackupDatabase? options,
  ]) => this.watchMutation(options ?? WatchOptions$Mutation$BackupDatabase());
}

class Mutation$OptimiseDatabase {
  Mutation$OptimiseDatabase({
    required this.optimiseDatabase,
    this.$__typename = 'Mutation',
  });

  factory Mutation$OptimiseDatabase.fromJson(Map<String, dynamic> json) {
    final l$optimiseDatabase = json['optimiseDatabase'];
    final l$$__typename = json['__typename'];
    return Mutation$OptimiseDatabase(
      optimiseDatabase: (l$optimiseDatabase as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String optimiseDatabase;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$optimiseDatabase = optimiseDatabase;
    _resultData['optimiseDatabase'] = l$optimiseDatabase;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$optimiseDatabase = optimiseDatabase;
    final l$$__typename = $__typename;
    return Object.hashAll([l$optimiseDatabase, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$OptimiseDatabase ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$optimiseDatabase = optimiseDatabase;
    final lOther$optimiseDatabase = other.optimiseDatabase;
    if (l$optimiseDatabase != lOther$optimiseDatabase) {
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

const documentNodeMutationOptimiseDatabase = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'OptimiseDatabase'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'optimiseDatabase'),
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
  ],
);
Mutation$OptimiseDatabase _parserFn$Mutation$OptimiseDatabase(
  Map<String, dynamic> data,
) => Mutation$OptimiseDatabase.fromJson(data);
typedef OnMutationCompleted$Mutation$OptimiseDatabase = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$OptimiseDatabase?,
);

class Options$Mutation$OptimiseDatabase
    extends graphql.MutationOptions<Mutation$OptimiseDatabase> {
  Options$Mutation$OptimiseDatabase({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$OptimiseDatabase? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$OptimiseDatabase? onCompleted,
    graphql.OnMutationUpdate<Mutation$OptimiseDatabase>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         operationName: operationName ?? 'OptimiseDatabase',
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
                     : _parserFn$Mutation$OptimiseDatabase(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationOptimiseDatabase,
         parserFn: _parserFn$Mutation$OptimiseDatabase,
       );

  final OnMutationCompleted$Mutation$OptimiseDatabase? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$OptimiseDatabase
    extends graphql.WatchQueryOptions<Mutation$OptimiseDatabase> {
  WatchOptions$Mutation$OptimiseDatabase({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$OptimiseDatabase? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName ?? 'OptimiseDatabase',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationOptimiseDatabase,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$OptimiseDatabase,
       );
}

extension ClientExtension$Mutation$OptimiseDatabase on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$OptimiseDatabase>>
  mutate$OptimiseDatabase([Options$Mutation$OptimiseDatabase? options]) async =>
      await this.mutate(options ?? Options$Mutation$OptimiseDatabase());

  graphql.ObservableQuery<Mutation$OptimiseDatabase>
  watchMutation$OptimiseDatabase([
    WatchOptions$Mutation$OptimiseDatabase? options,
  ]) => this.watchMutation(options ?? WatchOptions$Mutation$OptimiseDatabase());
}
