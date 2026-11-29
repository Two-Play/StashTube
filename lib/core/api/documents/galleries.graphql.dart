import '../stash_schema.graphql.dart';

import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;

import 'refs.graphql.dart';

class Fragment$GalleryFields {
  Fragment$GalleryFields({
    required this.id,
    this.title,
    this.date,
    this.details,
    required this.image_count,
    required this.paths,
    required this.files,
    this.folder,
    this.studio,
    required this.performers,
    this.$__typename = 'Gallery',
  });

  factory Fragment$GalleryFields.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$date = json['date'];
    final l$details = json['details'];
    final l$image_count = json['image_count'];
    final l$paths = json['paths'];
    final l$files = json['files'];
    final l$folder = json['folder'];
    final l$studio = json['studio'];
    final l$performers = json['performers'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryFields(
      id: (l$id as String),
      title: (l$title as String?),
      date: (l$date as String?),
      details: (l$details as String?),
      image_count: (l$image_count as int),
      paths: Fragment$GalleryFields$paths.fromJson(
        (l$paths as Map<String, dynamic>),
      ),
      files: (l$files as List<dynamic>)
          .map(
            (e) => Fragment$GalleryFields$files.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      folder: l$folder == null
          ? null
          : Fragment$GalleryFields$folder.fromJson(
              (l$folder as Map<String, dynamic>),
            ),
      studio: l$studio == null
          ? null
          : Fragment$StudioRef.fromJson((l$studio as Map<String, dynamic>)),
      performers: (l$performers as List<dynamic>)
          .map(
            (e) => Fragment$PerformerRef.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String? title;

  final String? date;

  final String? details;

  final int image_count;

  final Fragment$GalleryFields$paths paths;

  final List<Fragment$GalleryFields$files> files;

  final Fragment$GalleryFields$folder? folder;

  final Fragment$StudioRef? studio;

  final List<Fragment$PerformerRef> performers;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$date = date;
    _resultData['date'] = l$date;
    final l$details = details;
    _resultData['details'] = l$details;
    final l$image_count = image_count;
    _resultData['image_count'] = l$image_count;
    final l$paths = paths;
    _resultData['paths'] = l$paths.toJson();
    final l$files = files;
    _resultData['files'] = l$files.map((e) => e.toJson()).toList();
    final l$folder = folder;
    _resultData['folder'] = l$folder?.toJson();
    final l$studio = studio;
    _resultData['studio'] = l$studio?.toJson();
    final l$performers = performers;
    _resultData['performers'] = l$performers.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$date = date;
    final l$details = details;
    final l$image_count = image_count;
    final l$paths = paths;
    final l$files = files;
    final l$folder = folder;
    final l$studio = studio;
    final l$performers = performers;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$date,
      l$details,
      l$image_count,
      l$paths,
      Object.hashAll(l$files.map((v) => v)),
      l$folder,
      l$studio,
      Object.hashAll(l$performers.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryFields || runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$title = title;
    final lOther$title = other.title;
    if (l$title != lOther$title) {
      return false;
    }
    final l$date = date;
    final lOther$date = other.date;
    if (l$date != lOther$date) {
      return false;
    }
    final l$details = details;
    final lOther$details = other.details;
    if (l$details != lOther$details) {
      return false;
    }
    final l$image_count = image_count;
    final lOther$image_count = other.image_count;
    if (l$image_count != lOther$image_count) {
      return false;
    }
    final l$paths = paths;
    final lOther$paths = other.paths;
    if (l$paths != lOther$paths) {
      return false;
    }
    final l$files = files;
    final lOther$files = other.files;
    if (l$files.length != lOther$files.length) {
      return false;
    }
    for (int i = 0; i < l$files.length; i++) {
      final l$files$entry = l$files[i];
      final lOther$files$entry = lOther$files[i];
      if (l$files$entry != lOther$files$entry) {
        return false;
      }
    }
    final l$folder = folder;
    final lOther$folder = other.folder;
    if (l$folder != lOther$folder) {
      return false;
    }
    final l$studio = studio;
    final lOther$studio = other.studio;
    if (l$studio != lOther$studio) {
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

const fragmentDefinitionGalleryFields = FragmentDefinitionNode(
  name: NameNode(value: 'GalleryFields'),
  typeCondition: TypeConditionNode(
    on: NamedTypeNode(name: NameNode(value: 'Gallery'), isNonNull: false),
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
        name: NameNode(value: 'title'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'date'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: null,
      ),
      FieldNode(
        name: NameNode(value: 'details'),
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
        name: NameNode(value: 'paths'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'cover'),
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
        name: NameNode(value: 'files'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'basename'),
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
        name: NameNode(value: 'folder'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FieldNode(
              name: NameNode(value: 'path'),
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
        name: NameNode(value: 'studio'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'StudioRef'),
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
        name: NameNode(value: 'performers'),
        alias: null,
        arguments: [],
        directives: [],
        selectionSet: SelectionSetNode(
          selections: [
            FragmentSpreadNode(
              name: NameNode(value: 'PerformerRef'),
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
);
const documentNodeFragmentGalleryFields = DocumentNode(
  definitions: [
    fragmentDefinitionGalleryFields,
    fragmentDefinitionStudioRef,
    fragmentDefinitionPerformerRef,
  ],
);

extension ClientExtension$Fragment$GalleryFields on graphql.GraphQLClient {
  void writeFragment$GalleryFields({
    required Fragment$GalleryFields data,
    required Map<String, dynamic> idFields,
    bool broadcast = true,
  }) => this.writeFragment(
    graphql.FragmentRequest(
      idFields: idFields,
      fragment: const graphql.Fragment(
        fragmentName: 'GalleryFields',
        document: documentNodeFragmentGalleryFields,
      ),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Fragment$GalleryFields? readFragment$GalleryFields({
    required Map<String, dynamic> idFields,
    bool optimistic = true,
  }) {
    final result = this.readFragment(
      graphql.FragmentRequest(
        idFields: idFields,
        fragment: const graphql.Fragment(
          fragmentName: 'GalleryFields',
          document: documentNodeFragmentGalleryFields,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Fragment$GalleryFields.fromJson(result);
  }
}

class Fragment$GalleryFields$paths {
  Fragment$GalleryFields$paths({
    required this.cover,
    this.$__typename = 'GalleryPathsType',
  });

  factory Fragment$GalleryFields$paths.fromJson(Map<String, dynamic> json) {
    final l$cover = json['cover'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryFields$paths(
      cover: (l$cover as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String cover;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$cover = cover;
    _resultData['cover'] = l$cover;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$cover = cover;
    final l$$__typename = $__typename;
    return Object.hashAll([l$cover, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryFields$paths ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$cover = cover;
    final lOther$cover = other.cover;
    if (l$cover != lOther$cover) {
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

class Fragment$GalleryFields$files {
  Fragment$GalleryFields$files({
    required this.basename,
    this.$__typename = 'GalleryFile',
  });

  factory Fragment$GalleryFields$files.fromJson(Map<String, dynamic> json) {
    final l$basename = json['basename'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryFields$files(
      basename: (l$basename as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String basename;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$basename = basename;
    _resultData['basename'] = l$basename;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$basename = basename;
    final l$$__typename = $__typename;
    return Object.hashAll([l$basename, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryFields$files ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$basename = basename;
    final lOther$basename = other.basename;
    if (l$basename != lOther$basename) {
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

class Fragment$GalleryFields$folder {
  Fragment$GalleryFields$folder({
    required this.path,
    this.$__typename = 'Folder',
  });

  factory Fragment$GalleryFields$folder.fromJson(Map<String, dynamic> json) {
    final l$path = json['path'];
    final l$$__typename = json['__typename'];
    return Fragment$GalleryFields$folder(
      path: (l$path as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String path;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$path = path;
    _resultData['path'] = l$path;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$path = path;
    final l$$__typename = $__typename;
    return Object.hashAll([l$path, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Fragment$GalleryFields$folder ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$path = path;
    final lOther$path = other.path;
    if (l$path != lOther$path) {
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

class Variables$Query$FindGalleries {
  factory Variables$Query$FindGalleries({
    Input$FindFilterType? filter,
    Input$GalleryFilterType? gallery_filter,
  }) => Variables$Query$FindGalleries._({
    if (filter != null) r'filter': filter,
    if (gallery_filter != null) r'gallery_filter': gallery_filter,
  });

  Variables$Query$FindGalleries._(this._$data);

  factory Variables$Query$FindGalleries.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    if (data.containsKey('filter')) {
      final l$filter = data['filter'];
      result$data['filter'] = l$filter == null
          ? null
          : Input$FindFilterType.fromJson((l$filter as Map<String, dynamic>));
    }
    if (data.containsKey('gallery_filter')) {
      final l$gallery_filter = data['gallery_filter'];
      result$data['gallery_filter'] = l$gallery_filter == null
          ? null
          : Input$GalleryFilterType.fromJson(
              (l$gallery_filter as Map<String, dynamic>),
            );
    }
    return Variables$Query$FindGalleries._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$FindFilterType? get filter =>
      (_$data['filter'] as Input$FindFilterType?);

  Input$GalleryFilterType? get gallery_filter =>
      (_$data['gallery_filter'] as Input$GalleryFilterType?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    if (_$data.containsKey('filter')) {
      final l$filter = filter;
      result$data['filter'] = l$filter?.toJson();
    }
    if (_$data.containsKey('gallery_filter')) {
      final l$gallery_filter = gallery_filter;
      result$data['gallery_filter'] = l$gallery_filter?.toJson();
    }
    return result$data;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$FindGalleries ||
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
    final l$gallery_filter = gallery_filter;
    final lOther$gallery_filter = other.gallery_filter;
    if (_$data.containsKey('gallery_filter') !=
        other._$data.containsKey('gallery_filter')) {
      return false;
    }
    if (l$gallery_filter != lOther$gallery_filter) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$filter = filter;
    final l$gallery_filter = gallery_filter;
    return Object.hashAll([
      _$data.containsKey('filter') ? l$filter : const {},
      _$data.containsKey('gallery_filter') ? l$gallery_filter : const {},
    ]);
  }
}

class Query$FindGalleries {
  Query$FindGalleries({
    required this.findGalleries,
    this.$__typename = 'Query',
  });

  factory Query$FindGalleries.fromJson(Map<String, dynamic> json) {
    final l$findGalleries = json['findGalleries'];
    final l$$__typename = json['__typename'];
    return Query$FindGalleries(
      findGalleries: Query$FindGalleries$findGalleries.fromJson(
        (l$findGalleries as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$FindGalleries$findGalleries findGalleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGalleries = findGalleries;
    _resultData['findGalleries'] = l$findGalleries.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGalleries = findGalleries;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGalleries, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindGalleries || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGalleries = findGalleries;
    final lOther$findGalleries = other.findGalleries;
    if (l$findGalleries != lOther$findGalleries) {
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

const documentNodeQueryFindGalleries = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindGalleries'),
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
          variable: VariableNode(name: NameNode(value: 'gallery_filter')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryFilterType'),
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
            name: NameNode(value: 'findGalleries'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'filter'),
                value: VariableNode(name: NameNode(value: 'filter')),
              ),
              ArgumentNode(
                name: NameNode(value: 'gallery_filter'),
                value: VariableNode(name: NameNode(value: 'gallery_filter')),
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
                  name: NameNode(value: 'galleries'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FragmentSpreadNode(
                        name: NameNode(value: 'GalleryFields'),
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
    fragmentDefinitionGalleryFields,
    fragmentDefinitionStudioRef,
    fragmentDefinitionPerformerRef,
  ],
);
Query$FindGalleries _parserFn$Query$FindGalleries(Map<String, dynamic> data) =>
    Query$FindGalleries.fromJson(data);
typedef OnQueryComplete$Query$FindGalleries = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindGalleries?,
);

class Options$Query$FindGalleries
    extends graphql.QueryOptions<Query$FindGalleries> {
  Options$Query$FindGalleries({
    String? operationName,
    Variables$Query$FindGalleries? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindGalleries? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindGalleries? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables?.toJson() ?? {},
         operationName: operationName ?? 'FindGalleries',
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
                 data == null ? null : _parserFn$Query$FindGalleries(data),
               ),
         onError: onError,
         document: documentNodeQueryFindGalleries,
         parserFn: _parserFn$Query$FindGalleries,
       );

  final OnQueryComplete$Query$FindGalleries? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindGalleries
    extends graphql.WatchQueryOptions<Query$FindGalleries> {
  WatchOptions$Query$FindGalleries({
    String? operationName,
    Variables$Query$FindGalleries? variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindGalleries? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables?.toJson() ?? {},
         operationName: operationName ?? 'FindGalleries',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryFindGalleries,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindGalleries,
       );
}

class FetchMoreOptions$Query$FindGalleries extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindGalleries({
    required graphql.UpdateQuery updateQuery,
    Variables$Query$FindGalleries? variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables?.toJson() ?? {},
         document: documentNodeQueryFindGalleries,
       );
}

extension ClientExtension$Query$FindGalleries on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindGalleries>> query$FindGalleries([
    Options$Query$FindGalleries? options,
  ]) async => await this.query(options ?? Options$Query$FindGalleries());

  graphql.ObservableQuery<Query$FindGalleries> watchQuery$FindGalleries([
    WatchOptions$Query$FindGalleries? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$FindGalleries());

  void writeQuery$FindGalleries({
    required Query$FindGalleries data,
    Variables$Query$FindGalleries? variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindGalleries),
      variables: variables?.toJson() ?? const {},
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindGalleries? readQuery$FindGalleries({
    Variables$Query$FindGalleries? variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFindGalleries),
        variables: variables?.toJson() ?? const {},
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindGalleries.fromJson(result);
  }
}

class Query$FindGalleries$findGalleries {
  Query$FindGalleries$findGalleries({
    required this.count,
    required this.galleries,
    this.$__typename = 'FindGalleriesResultType',
  });

  factory Query$FindGalleries$findGalleries.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$count = json['count'];
    final l$galleries = json['galleries'];
    final l$$__typename = json['__typename'];
    return Query$FindGalleries$findGalleries(
      count: (l$count as int),
      galleries: (l$galleries as List<dynamic>)
          .map(
            (e) => Fragment$GalleryFields.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final int count;

  final List<Fragment$GalleryFields> galleries;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$count = count;
    _resultData['count'] = l$count;
    final l$galleries = galleries;
    _resultData['galleries'] = l$galleries.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$count = count;
    final l$galleries = galleries;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$count,
      Object.hashAll(l$galleries.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindGalleries$findGalleries ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$count = count;
    final lOther$count = other.count;
    if (l$count != lOther$count) {
      return false;
    }
    final l$galleries = galleries;
    final lOther$galleries = other.galleries;
    if (l$galleries.length != lOther$galleries.length) {
      return false;
    }
    for (int i = 0; i < l$galleries.length; i++) {
      final l$galleries$entry = l$galleries[i];
      final lOther$galleries$entry = lOther$galleries[i];
      if (l$galleries$entry != lOther$galleries$entry) {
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

class Variables$Query$FindGallery {
  factory Variables$Query$FindGallery({required String id}) =>
      Variables$Query$FindGallery._({r'id': id});

  Variables$Query$FindGallery._(this._$data);

  factory Variables$Query$FindGallery.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$FindGallery._(result$data);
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
    if (other is! Variables$Query$FindGallery ||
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

class Query$FindGallery {
  Query$FindGallery({this.findGallery, this.$__typename = 'Query'});

  factory Query$FindGallery.fromJson(Map<String, dynamic> json) {
    final l$findGallery = json['findGallery'];
    final l$$__typename = json['__typename'];
    return Query$FindGallery(
      findGallery: l$findGallery == null
          ? null
          : Fragment$GalleryFields.fromJson(
              (l$findGallery as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$GalleryFields? findGallery;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGallery = findGallery;
    _resultData['findGallery'] = l$findGallery?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGallery = findGallery;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGallery, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$FindGallery || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGallery = findGallery;
    final lOther$findGallery = other.findGallery;
    if (l$findGallery != lOther$findGallery) {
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

const documentNodeQueryFindGallery = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'FindGallery'),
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
            name: NameNode(value: 'findGallery'),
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
                  name: NameNode(value: 'GalleryFields'),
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
    fragmentDefinitionGalleryFields,
    fragmentDefinitionStudioRef,
    fragmentDefinitionPerformerRef,
  ],
);
Query$FindGallery _parserFn$Query$FindGallery(Map<String, dynamic> data) =>
    Query$FindGallery.fromJson(data);
typedef OnQueryComplete$Query$FindGallery = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$FindGallery?,
);

class Options$Query$FindGallery
    extends graphql.QueryOptions<Query$FindGallery> {
  Options$Query$FindGallery({
    String? operationName,
    required Variables$Query$FindGallery variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindGallery? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$FindGallery? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'FindGallery',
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
                 data == null ? null : _parserFn$Query$FindGallery(data),
               ),
         onError: onError,
         document: documentNodeQueryFindGallery,
         parserFn: _parserFn$Query$FindGallery,
       );

  final OnQueryComplete$Query$FindGallery? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$FindGallery
    extends graphql.WatchQueryOptions<Query$FindGallery> {
  WatchOptions$Query$FindGallery({
    String? operationName,
    required Variables$Query$FindGallery variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$FindGallery? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'FindGallery',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryFindGallery,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$FindGallery,
       );
}

class FetchMoreOptions$Query$FindGallery extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$FindGallery({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$FindGallery variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryFindGallery,
       );
}

extension ClientExtension$Query$FindGallery on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$FindGallery>> query$FindGallery(
    Options$Query$FindGallery options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$FindGallery> watchQuery$FindGallery(
    WatchOptions$Query$FindGallery options,
  ) => this.watchQuery(options);

  void writeQuery$FindGallery({
    required Query$FindGallery data,
    required Variables$Query$FindGallery variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryFindGallery),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$FindGallery? readQuery$FindGallery({
    required Variables$Query$FindGallery variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryFindGallery),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$FindGallery.fromJson(result);
  }
}

class Variables$Query$GalleryUrls {
  factory Variables$Query$GalleryUrls({required String id}) =>
      Variables$Query$GalleryUrls._({r'id': id});

  Variables$Query$GalleryUrls._(this._$data);

  factory Variables$Query$GalleryUrls.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$GalleryUrls._(result$data);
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
    if (other is! Variables$Query$GalleryUrls ||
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

class Query$GalleryUrls {
  Query$GalleryUrls({this.findGallery, this.$__typename = 'Query'});

  factory Query$GalleryUrls.fromJson(Map<String, dynamic> json) {
    final l$findGallery = json['findGallery'];
    final l$$__typename = json['__typename'];
    return Query$GalleryUrls(
      findGallery: l$findGallery == null
          ? null
          : Query$GalleryUrls$findGallery.fromJson(
              (l$findGallery as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$GalleryUrls$findGallery? findGallery;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGallery = findGallery;
    _resultData['findGallery'] = l$findGallery?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGallery = findGallery;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGallery, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GalleryUrls || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGallery = findGallery;
    final lOther$findGallery = other.findGallery;
    if (l$findGallery != lOther$findGallery) {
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

const documentNodeQueryGalleryUrls = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'GalleryUrls'),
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
            name: NameNode(value: 'findGallery'),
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
Query$GalleryUrls _parserFn$Query$GalleryUrls(Map<String, dynamic> data) =>
    Query$GalleryUrls.fromJson(data);
typedef OnQueryComplete$Query$GalleryUrls = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$GalleryUrls?,
);

class Options$Query$GalleryUrls
    extends graphql.QueryOptions<Query$GalleryUrls> {
  Options$Query$GalleryUrls({
    String? operationName,
    required Variables$Query$GalleryUrls variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$GalleryUrls? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$GalleryUrls? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryUrls',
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
                 data == null ? null : _parserFn$Query$GalleryUrls(data),
               ),
         onError: onError,
         document: documentNodeQueryGalleryUrls,
         parserFn: _parserFn$Query$GalleryUrls,
       );

  final OnQueryComplete$Query$GalleryUrls? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$GalleryUrls
    extends graphql.WatchQueryOptions<Query$GalleryUrls> {
  WatchOptions$Query$GalleryUrls({
    String? operationName,
    required Variables$Query$GalleryUrls variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$GalleryUrls? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryUrls',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryGalleryUrls,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$GalleryUrls,
       );
}

class FetchMoreOptions$Query$GalleryUrls extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$GalleryUrls({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$GalleryUrls variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryGalleryUrls,
       );
}

extension ClientExtension$Query$GalleryUrls on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$GalleryUrls>> query$GalleryUrls(
    Options$Query$GalleryUrls options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$GalleryUrls> watchQuery$GalleryUrls(
    WatchOptions$Query$GalleryUrls options,
  ) => this.watchQuery(options);

  void writeQuery$GalleryUrls({
    required Query$GalleryUrls data,
    required Variables$Query$GalleryUrls variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryGalleryUrls),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$GalleryUrls? readQuery$GalleryUrls({
    required Variables$Query$GalleryUrls variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryGalleryUrls),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$GalleryUrls.fromJson(result);
  }
}

class Query$GalleryUrls$findGallery {
  Query$GalleryUrls$findGallery({
    required this.id,
    required this.urls,
    this.$__typename = 'Gallery',
  });

  factory Query$GalleryUrls$findGallery.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$urls = json['urls'];
    final l$$__typename = json['__typename'];
    return Query$GalleryUrls$findGallery(
      id: (l$id as String),
      urls: (l$urls as List<dynamic>).map((e) => (e as String)).toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final List<String> urls;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$urls = urls;
    _resultData['urls'] = l$urls.map((e) => e).toList();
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
      Object.hashAll(l$urls.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GalleryUrls$findGallery ||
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
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

class Variables$Mutation$GalleryEdit {
  factory Variables$Mutation$GalleryEdit({
    required Input$GalleryUpdateInput input,
  }) => Variables$Mutation$GalleryEdit._({r'input': input});

  Variables$Mutation$GalleryEdit._(this._$data);

  factory Variables$Mutation$GalleryEdit.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$GalleryEdit._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryUpdateInput get input =>
      (_$data['input'] as Input$GalleryUpdateInput);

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
    if (other is! Variables$Mutation$GalleryEdit ||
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

class Mutation$GalleryEdit {
  Mutation$GalleryEdit({this.galleryUpdate, this.$__typename = 'Mutation'});

  factory Mutation$GalleryEdit.fromJson(Map<String, dynamic> json) {
    final l$galleryUpdate = json['galleryUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryEdit(
      galleryUpdate: l$galleryUpdate == null
          ? null
          : Fragment$GalleryFields.fromJson(
              (l$galleryUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Fragment$GalleryFields? galleryUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleryUpdate = galleryUpdate;
    _resultData['galleryUpdate'] = l$galleryUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleryUpdate = galleryUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$galleryUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GalleryEdit || runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleryUpdate = galleryUpdate;
    final lOther$galleryUpdate = other.galleryUpdate;
    if (l$galleryUpdate != lOther$galleryUpdate) {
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

const documentNodeMutationGalleryEdit = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GalleryEdit'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryUpdateInput'),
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
            name: NameNode(value: 'galleryUpdate'),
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
                  name: NameNode(value: 'GalleryFields'),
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
    fragmentDefinitionGalleryFields,
    fragmentDefinitionStudioRef,
    fragmentDefinitionPerformerRef,
  ],
);
Mutation$GalleryEdit _parserFn$Mutation$GalleryEdit(
  Map<String, dynamic> data,
) => Mutation$GalleryEdit.fromJson(data);
typedef OnMutationCompleted$Mutation$GalleryEdit = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$GalleryEdit?,
);

class Options$Mutation$GalleryEdit
    extends graphql.MutationOptions<Mutation$GalleryEdit> {
  Options$Mutation$GalleryEdit({
    String? operationName,
    required Variables$Mutation$GalleryEdit variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryEdit? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryEdit? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryEdit>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryEdit',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$GalleryEdit(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryEdit,
         parserFn: _parserFn$Mutation$GalleryEdit,
       );

  final OnMutationCompleted$Mutation$GalleryEdit? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GalleryEdit
    extends graphql.WatchQueryOptions<Mutation$GalleryEdit> {
  WatchOptions$Mutation$GalleryEdit({
    String? operationName,
    required Variables$Mutation$GalleryEdit variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryEdit? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryEdit',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationGalleryEdit,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GalleryEdit,
       );
}

extension ClientExtension$Mutation$GalleryEdit on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GalleryEdit>> mutate$GalleryEdit(
    Options$Mutation$GalleryEdit options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$GalleryEdit> watchMutation$GalleryEdit(
    WatchOptions$Mutation$GalleryEdit options,
  ) => this.watchMutation(options);
}

class Variables$Query$GalleryChapters {
  factory Variables$Query$GalleryChapters({required String id}) =>
      Variables$Query$GalleryChapters._({r'id': id});

  Variables$Query$GalleryChapters._(this._$data);

  factory Variables$Query$GalleryChapters.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Query$GalleryChapters._(result$data);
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
    if (other is! Variables$Query$GalleryChapters ||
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

class Query$GalleryChapters {
  Query$GalleryChapters({this.findGallery, this.$__typename = 'Query'});

  factory Query$GalleryChapters.fromJson(Map<String, dynamic> json) {
    final l$findGallery = json['findGallery'];
    final l$$__typename = json['__typename'];
    return Query$GalleryChapters(
      findGallery: l$findGallery == null
          ? null
          : Query$GalleryChapters$findGallery.fromJson(
              (l$findGallery as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$GalleryChapters$findGallery? findGallery;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$findGallery = findGallery;
    _resultData['findGallery'] = l$findGallery?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$findGallery = findGallery;
    final l$$__typename = $__typename;
    return Object.hashAll([l$findGallery, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GalleryChapters || runtimeType != other.runtimeType) {
      return false;
    }
    final l$findGallery = findGallery;
    final lOther$findGallery = other.findGallery;
    if (l$findGallery != lOther$findGallery) {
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

const documentNodeQueryGalleryChapters = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'GalleryChapters'),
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
            name: NameNode(value: 'findGallery'),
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
                  name: NameNode(value: 'chapters'),
                  alias: null,
                  arguments: [],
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
                        name: NameNode(value: 'title'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'image_index'),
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
Query$GalleryChapters _parserFn$Query$GalleryChapters(
  Map<String, dynamic> data,
) => Query$GalleryChapters.fromJson(data);
typedef OnQueryComplete$Query$GalleryChapters = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$GalleryChapters?,
);

class Options$Query$GalleryChapters
    extends graphql.QueryOptions<Query$GalleryChapters> {
  Options$Query$GalleryChapters({
    String? operationName,
    required Variables$Query$GalleryChapters variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$GalleryChapters? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$GalleryChapters? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryChapters',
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
                 data == null ? null : _parserFn$Query$GalleryChapters(data),
               ),
         onError: onError,
         document: documentNodeQueryGalleryChapters,
         parserFn: _parserFn$Query$GalleryChapters,
       );

  final OnQueryComplete$Query$GalleryChapters? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$GalleryChapters
    extends graphql.WatchQueryOptions<Query$GalleryChapters> {
  WatchOptions$Query$GalleryChapters({
    String? operationName,
    required Variables$Query$GalleryChapters variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$GalleryChapters? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryChapters',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryGalleryChapters,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$GalleryChapters,
       );
}

class FetchMoreOptions$Query$GalleryChapters extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$GalleryChapters({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$GalleryChapters variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryGalleryChapters,
       );
}

extension ClientExtension$Query$GalleryChapters on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$GalleryChapters>> query$GalleryChapters(
    Options$Query$GalleryChapters options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$GalleryChapters> watchQuery$GalleryChapters(
    WatchOptions$Query$GalleryChapters options,
  ) => this.watchQuery(options);

  void writeQuery$GalleryChapters({
    required Query$GalleryChapters data,
    required Variables$Query$GalleryChapters variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryGalleryChapters),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$GalleryChapters? readQuery$GalleryChapters({
    required Variables$Query$GalleryChapters variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryGalleryChapters,
        ),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$GalleryChapters.fromJson(result);
  }
}

class Query$GalleryChapters$findGallery {
  Query$GalleryChapters$findGallery({
    required this.id,
    required this.chapters,
    this.$__typename = 'Gallery',
  });

  factory Query$GalleryChapters$findGallery.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$chapters = json['chapters'];
    final l$$__typename = json['__typename'];
    return Query$GalleryChapters$findGallery(
      id: (l$id as String),
      chapters: (l$chapters as List<dynamic>)
          .map(
            (e) => Query$GalleryChapters$findGallery$chapters.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final List<Query$GalleryChapters$findGallery$chapters> chapters;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$chapters = chapters;
    _resultData['chapters'] = l$chapters.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$chapters = chapters;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      Object.hashAll(l$chapters.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GalleryChapters$findGallery ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$chapters = chapters;
    final lOther$chapters = other.chapters;
    if (l$chapters.length != lOther$chapters.length) {
      return false;
    }
    for (int i = 0; i < l$chapters.length; i++) {
      final l$chapters$entry = l$chapters[i];
      final lOther$chapters$entry = lOther$chapters[i];
      if (l$chapters$entry != lOther$chapters$entry) {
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

class Query$GalleryChapters$findGallery$chapters {
  Query$GalleryChapters$findGallery$chapters({
    required this.id,
    required this.title,
    required this.image_index,
    this.$__typename = 'GalleryChapter',
  });

  factory Query$GalleryChapters$findGallery$chapters.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$image_index = json['image_index'];
    final l$$__typename = json['__typename'];
    return Query$GalleryChapters$findGallery$chapters(
      id: (l$id as String),
      title: (l$title as String),
      image_index: (l$image_index as int),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String title;

  final int image_index;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$image_index = image_index;
    _resultData['image_index'] = l$image_index;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$image_index = image_index;
    final l$$__typename = $__typename;
    return Object.hashAll([l$id, l$title, l$image_index, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$GalleryChapters$findGallery$chapters ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$title = title;
    final lOther$title = other.title;
    if (l$title != lOther$title) {
      return false;
    }
    final l$image_index = image_index;
    final lOther$image_index = other.image_index;
    if (l$image_index != lOther$image_index) {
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

class Variables$Mutation$GalleryChapterCreate {
  factory Variables$Mutation$GalleryChapterCreate({
    required Input$GalleryChapterCreateInput input,
  }) => Variables$Mutation$GalleryChapterCreate._({r'input': input});

  Variables$Mutation$GalleryChapterCreate._(this._$data);

  factory Variables$Mutation$GalleryChapterCreate.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryChapterCreateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$GalleryChapterCreate._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryChapterCreateInput get input =>
      (_$data['input'] as Input$GalleryChapterCreateInput);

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
    if (other is! Variables$Mutation$GalleryChapterCreate ||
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

class Mutation$GalleryChapterCreate {
  Mutation$GalleryChapterCreate({
    this.galleryChapterCreate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GalleryChapterCreate.fromJson(Map<String, dynamic> json) {
    final l$galleryChapterCreate = json['galleryChapterCreate'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryChapterCreate(
      galleryChapterCreate: l$galleryChapterCreate == null
          ? null
          : Mutation$GalleryChapterCreate$galleryChapterCreate.fromJson(
              (l$galleryChapterCreate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$GalleryChapterCreate$galleryChapterCreate?
  galleryChapterCreate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleryChapterCreate = galleryChapterCreate;
    _resultData['galleryChapterCreate'] = l$galleryChapterCreate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleryChapterCreate = galleryChapterCreate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$galleryChapterCreate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GalleryChapterCreate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleryChapterCreate = galleryChapterCreate;
    final lOther$galleryChapterCreate = other.galleryChapterCreate;
    if (l$galleryChapterCreate != lOther$galleryChapterCreate) {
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

const documentNodeMutationGalleryChapterCreate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GalleryChapterCreate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryChapterCreateInput'),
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
            name: NameNode(value: 'galleryChapterCreate'),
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
Mutation$GalleryChapterCreate _parserFn$Mutation$GalleryChapterCreate(
  Map<String, dynamic> data,
) => Mutation$GalleryChapterCreate.fromJson(data);
typedef OnMutationCompleted$Mutation$GalleryChapterCreate =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$GalleryChapterCreate?,
    );

class Options$Mutation$GalleryChapterCreate
    extends graphql.MutationOptions<Mutation$GalleryChapterCreate> {
  Options$Mutation$GalleryChapterCreate({
    String? operationName,
    required Variables$Mutation$GalleryChapterCreate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterCreate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryChapterCreate? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryChapterCreate>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryChapterCreate',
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
                     : _parserFn$Mutation$GalleryChapterCreate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryChapterCreate,
         parserFn: _parserFn$Mutation$GalleryChapterCreate,
       );

  final OnMutationCompleted$Mutation$GalleryChapterCreate?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GalleryChapterCreate
    extends graphql.WatchQueryOptions<Mutation$GalleryChapterCreate> {
  WatchOptions$Mutation$GalleryChapterCreate({
    String? operationName,
    required Variables$Mutation$GalleryChapterCreate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterCreate? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryChapterCreate',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationGalleryChapterCreate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GalleryChapterCreate,
       );
}

extension ClientExtension$Mutation$GalleryChapterCreate
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GalleryChapterCreate>>
  mutate$GalleryChapterCreate(
    Options$Mutation$GalleryChapterCreate options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$GalleryChapterCreate>
  watchMutation$GalleryChapterCreate(
    WatchOptions$Mutation$GalleryChapterCreate options,
  ) => this.watchMutation(options);
}

class Mutation$GalleryChapterCreate$galleryChapterCreate {
  Mutation$GalleryChapterCreate$galleryChapterCreate({
    required this.id,
    this.$__typename = 'GalleryChapter',
  });

  factory Mutation$GalleryChapterCreate$galleryChapterCreate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryChapterCreate$galleryChapterCreate(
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
    if (other is! Mutation$GalleryChapterCreate$galleryChapterCreate ||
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

class Variables$Mutation$GalleryChapterUpdate {
  factory Variables$Mutation$GalleryChapterUpdate({
    required Input$GalleryChapterUpdateInput input,
  }) => Variables$Mutation$GalleryChapterUpdate._({r'input': input});

  Variables$Mutation$GalleryChapterUpdate._(this._$data);

  factory Variables$Mutation$GalleryChapterUpdate.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryChapterUpdateInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$GalleryChapterUpdate._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryChapterUpdateInput get input =>
      (_$data['input'] as Input$GalleryChapterUpdateInput);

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
    if (other is! Variables$Mutation$GalleryChapterUpdate ||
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

class Mutation$GalleryChapterUpdate {
  Mutation$GalleryChapterUpdate({
    this.galleryChapterUpdate,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GalleryChapterUpdate.fromJson(Map<String, dynamic> json) {
    final l$galleryChapterUpdate = json['galleryChapterUpdate'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryChapterUpdate(
      galleryChapterUpdate: l$galleryChapterUpdate == null
          ? null
          : Mutation$GalleryChapterUpdate$galleryChapterUpdate.fromJson(
              (l$galleryChapterUpdate as Map<String, dynamic>),
            ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$GalleryChapterUpdate$galleryChapterUpdate?
  galleryChapterUpdate;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleryChapterUpdate = galleryChapterUpdate;
    _resultData['galleryChapterUpdate'] = l$galleryChapterUpdate?.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleryChapterUpdate = galleryChapterUpdate;
    final l$$__typename = $__typename;
    return Object.hashAll([l$galleryChapterUpdate, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GalleryChapterUpdate ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleryChapterUpdate = galleryChapterUpdate;
    final lOther$galleryChapterUpdate = other.galleryChapterUpdate;
    if (l$galleryChapterUpdate != lOther$galleryChapterUpdate) {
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

const documentNodeMutationGalleryChapterUpdate = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GalleryChapterUpdate'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryChapterUpdateInput'),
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
            name: NameNode(value: 'galleryChapterUpdate'),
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
Mutation$GalleryChapterUpdate _parserFn$Mutation$GalleryChapterUpdate(
  Map<String, dynamic> data,
) => Mutation$GalleryChapterUpdate.fromJson(data);
typedef OnMutationCompleted$Mutation$GalleryChapterUpdate =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$GalleryChapterUpdate?,
    );

class Options$Mutation$GalleryChapterUpdate
    extends graphql.MutationOptions<Mutation$GalleryChapterUpdate> {
  Options$Mutation$GalleryChapterUpdate({
    String? operationName,
    required Variables$Mutation$GalleryChapterUpdate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterUpdate? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryChapterUpdate? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryChapterUpdate>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryChapterUpdate',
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
                     : _parserFn$Mutation$GalleryChapterUpdate(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryChapterUpdate,
         parserFn: _parserFn$Mutation$GalleryChapterUpdate,
       );

  final OnMutationCompleted$Mutation$GalleryChapterUpdate?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GalleryChapterUpdate
    extends graphql.WatchQueryOptions<Mutation$GalleryChapterUpdate> {
  WatchOptions$Mutation$GalleryChapterUpdate({
    String? operationName,
    required Variables$Mutation$GalleryChapterUpdate variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterUpdate? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryChapterUpdate',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationGalleryChapterUpdate,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GalleryChapterUpdate,
       );
}

extension ClientExtension$Mutation$GalleryChapterUpdate
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GalleryChapterUpdate>>
  mutate$GalleryChapterUpdate(
    Options$Mutation$GalleryChapterUpdate options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$GalleryChapterUpdate>
  watchMutation$GalleryChapterUpdate(
    WatchOptions$Mutation$GalleryChapterUpdate options,
  ) => this.watchMutation(options);
}

class Mutation$GalleryChapterUpdate$galleryChapterUpdate {
  Mutation$GalleryChapterUpdate$galleryChapterUpdate({
    required this.id,
    this.$__typename = 'GalleryChapter',
  });

  factory Mutation$GalleryChapterUpdate$galleryChapterUpdate.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryChapterUpdate$galleryChapterUpdate(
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
    if (other is! Mutation$GalleryChapterUpdate$galleryChapterUpdate ||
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

class Variables$Mutation$GalleryChapterDestroy {
  factory Variables$Mutation$GalleryChapterDestroy({required String id}) =>
      Variables$Mutation$GalleryChapterDestroy._({r'id': id});

  Variables$Mutation$GalleryChapterDestroy._(this._$data);

  factory Variables$Mutation$GalleryChapterDestroy.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$id = data['id'];
    result$data['id'] = (l$id as String);
    return Variables$Mutation$GalleryChapterDestroy._(result$data);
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
    if (other is! Variables$Mutation$GalleryChapterDestroy ||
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

class Mutation$GalleryChapterDestroy {
  Mutation$GalleryChapterDestroy({
    required this.galleryChapterDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GalleryChapterDestroy.fromJson(Map<String, dynamic> json) {
    final l$galleryChapterDestroy = json['galleryChapterDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryChapterDestroy(
      galleryChapterDestroy: (l$galleryChapterDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool galleryChapterDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleryChapterDestroy = galleryChapterDestroy;
    _resultData['galleryChapterDestroy'] = l$galleryChapterDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleryChapterDestroy = galleryChapterDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$galleryChapterDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GalleryChapterDestroy ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleryChapterDestroy = galleryChapterDestroy;
    final lOther$galleryChapterDestroy = other.galleryChapterDestroy;
    if (l$galleryChapterDestroy != lOther$galleryChapterDestroy) {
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

const documentNodeMutationGalleryChapterDestroy = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GalleryChapterDestroy'),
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
            name: NameNode(value: 'galleryChapterDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'id'),
                value: VariableNode(name: NameNode(value: 'id')),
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
Mutation$GalleryChapterDestroy _parserFn$Mutation$GalleryChapterDestroy(
  Map<String, dynamic> data,
) => Mutation$GalleryChapterDestroy.fromJson(data);
typedef OnMutationCompleted$Mutation$GalleryChapterDestroy =
    FutureOr<void> Function(
      Map<String, dynamic>?,
      Mutation$GalleryChapterDestroy?,
    );

class Options$Mutation$GalleryChapterDestroy
    extends graphql.MutationOptions<Mutation$GalleryChapterDestroy> {
  Options$Mutation$GalleryChapterDestroy({
    String? operationName,
    required Variables$Mutation$GalleryChapterDestroy variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterDestroy? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryChapterDestroy? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryChapterDestroy>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryChapterDestroy',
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
                     : _parserFn$Mutation$GalleryChapterDestroy(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryChapterDestroy,
         parserFn: _parserFn$Mutation$GalleryChapterDestroy,
       );

  final OnMutationCompleted$Mutation$GalleryChapterDestroy?
  onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GalleryChapterDestroy
    extends graphql.WatchQueryOptions<Mutation$GalleryChapterDestroy> {
  WatchOptions$Mutation$GalleryChapterDestroy({
    String? operationName,
    required Variables$Mutation$GalleryChapterDestroy variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryChapterDestroy? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryChapterDestroy',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationGalleryChapterDestroy,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GalleryChapterDestroy,
       );
}

extension ClientExtension$Mutation$GalleryChapterDestroy
    on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GalleryChapterDestroy>>
  mutate$GalleryChapterDestroy(
    Options$Mutation$GalleryChapterDestroy options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$GalleryChapterDestroy>
  watchMutation$GalleryChapterDestroy(
    WatchOptions$Mutation$GalleryChapterDestroy options,
  ) => this.watchMutation(options);
}

class Variables$Mutation$SetGalleryCover {
  factory Variables$Mutation$SetGalleryCover({
    required Input$GallerySetCoverInput input,
  }) => Variables$Mutation$SetGalleryCover._({r'input': input});

  Variables$Mutation$SetGalleryCover._(this._$data);

  factory Variables$Mutation$SetGalleryCover.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GallerySetCoverInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$SetGalleryCover._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GallerySetCoverInput get input =>
      (_$data['input'] as Input$GallerySetCoverInput);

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
    if (other is! Variables$Mutation$SetGalleryCover ||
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

class Mutation$SetGalleryCover {
  Mutation$SetGalleryCover({
    required this.setGalleryCover,
    this.$__typename = 'Mutation',
  });

  factory Mutation$SetGalleryCover.fromJson(Map<String, dynamic> json) {
    final l$setGalleryCover = json['setGalleryCover'];
    final l$$__typename = json['__typename'];
    return Mutation$SetGalleryCover(
      setGalleryCover: (l$setGalleryCover as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool setGalleryCover;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$setGalleryCover = setGalleryCover;
    _resultData['setGalleryCover'] = l$setGalleryCover;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$setGalleryCover = setGalleryCover;
    final l$$__typename = $__typename;
    return Object.hashAll([l$setGalleryCover, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$SetGalleryCover ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$setGalleryCover = setGalleryCover;
    final lOther$setGalleryCover = other.setGalleryCover;
    if (l$setGalleryCover != lOther$setGalleryCover) {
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

const documentNodeMutationSetGalleryCover = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'SetGalleryCover'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GallerySetCoverInput'),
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
            name: NameNode(value: 'setGalleryCover'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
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
Mutation$SetGalleryCover _parserFn$Mutation$SetGalleryCover(
  Map<String, dynamic> data,
) => Mutation$SetGalleryCover.fromJson(data);
typedef OnMutationCompleted$Mutation$SetGalleryCover = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$SetGalleryCover?,
);

class Options$Mutation$SetGalleryCover
    extends graphql.MutationOptions<Mutation$SetGalleryCover> {
  Options$Mutation$SetGalleryCover({
    String? operationName,
    required Variables$Mutation$SetGalleryCover variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SetGalleryCover? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$SetGalleryCover? onCompleted,
    graphql.OnMutationUpdate<Mutation$SetGalleryCover>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'SetGalleryCover',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$SetGalleryCover(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationSetGalleryCover,
         parserFn: _parserFn$Mutation$SetGalleryCover,
       );

  final OnMutationCompleted$Mutation$SetGalleryCover? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$SetGalleryCover
    extends graphql.WatchQueryOptions<Mutation$SetGalleryCover> {
  WatchOptions$Mutation$SetGalleryCover({
    String? operationName,
    required Variables$Mutation$SetGalleryCover variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$SetGalleryCover? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'SetGalleryCover',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationSetGalleryCover,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$SetGalleryCover,
       );
}

extension ClientExtension$Mutation$SetGalleryCover on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$SetGalleryCover>> mutate$SetGalleryCover(
    Options$Mutation$SetGalleryCover options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$SetGalleryCover>
  watchMutation$SetGalleryCover(
    WatchOptions$Mutation$SetGalleryCover options,
  ) => this.watchMutation(options);
}

class Variables$Mutation$ResetGalleryCover {
  factory Variables$Mutation$ResetGalleryCover({
    required Input$GalleryResetCoverInput input,
  }) => Variables$Mutation$ResetGalleryCover._({r'input': input});

  Variables$Mutation$ResetGalleryCover._(this._$data);

  factory Variables$Mutation$ResetGalleryCover.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryResetCoverInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$ResetGalleryCover._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryResetCoverInput get input =>
      (_$data['input'] as Input$GalleryResetCoverInput);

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
    if (other is! Variables$Mutation$ResetGalleryCover ||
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

class Mutation$ResetGalleryCover {
  Mutation$ResetGalleryCover({
    required this.resetGalleryCover,
    this.$__typename = 'Mutation',
  });

  factory Mutation$ResetGalleryCover.fromJson(Map<String, dynamic> json) {
    final l$resetGalleryCover = json['resetGalleryCover'];
    final l$$__typename = json['__typename'];
    return Mutation$ResetGalleryCover(
      resetGalleryCover: (l$resetGalleryCover as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool resetGalleryCover;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$resetGalleryCover = resetGalleryCover;
    _resultData['resetGalleryCover'] = l$resetGalleryCover;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$resetGalleryCover = resetGalleryCover;
    final l$$__typename = $__typename;
    return Object.hashAll([l$resetGalleryCover, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ResetGalleryCover ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$resetGalleryCover = resetGalleryCover;
    final lOther$resetGalleryCover = other.resetGalleryCover;
    if (l$resetGalleryCover != lOther$resetGalleryCover) {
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

const documentNodeMutationResetGalleryCover = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ResetGalleryCover'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryResetCoverInput'),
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
            name: NameNode(value: 'resetGalleryCover'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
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
Mutation$ResetGalleryCover _parserFn$Mutation$ResetGalleryCover(
  Map<String, dynamic> data,
) => Mutation$ResetGalleryCover.fromJson(data);
typedef OnMutationCompleted$Mutation$ResetGalleryCover =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$ResetGalleryCover?);

class Options$Mutation$ResetGalleryCover
    extends graphql.MutationOptions<Mutation$ResetGalleryCover> {
  Options$Mutation$ResetGalleryCover({
    String? operationName,
    required Variables$Mutation$ResetGalleryCover variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ResetGalleryCover? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ResetGalleryCover? onCompleted,
    graphql.OnMutationUpdate<Mutation$ResetGalleryCover>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'ResetGalleryCover',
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
                     : _parserFn$Mutation$ResetGalleryCover(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationResetGalleryCover,
         parserFn: _parserFn$Mutation$ResetGalleryCover,
       );

  final OnMutationCompleted$Mutation$ResetGalleryCover? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ResetGalleryCover
    extends graphql.WatchQueryOptions<Mutation$ResetGalleryCover> {
  WatchOptions$Mutation$ResetGalleryCover({
    String? operationName,
    required Variables$Mutation$ResetGalleryCover variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ResetGalleryCover? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'ResetGalleryCover',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationResetGalleryCover,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ResetGalleryCover,
       );
}

extension ClientExtension$Mutation$ResetGalleryCover on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ResetGalleryCover>>
  mutate$ResetGalleryCover(Options$Mutation$ResetGalleryCover options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$ResetGalleryCover>
  watchMutation$ResetGalleryCover(
    WatchOptions$Mutation$ResetGalleryCover options,
  ) => this.watchMutation(options);
}

class Variables$Mutation$GalleryDestroy {
  factory Variables$Mutation$GalleryDestroy({
    required Input$GalleryDestroyInput input,
  }) => Variables$Mutation$GalleryDestroy._({r'input': input});

  Variables$Mutation$GalleryDestroy._(this._$data);

  factory Variables$Mutation$GalleryDestroy.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$input = data['input'];
    result$data['input'] = Input$GalleryDestroyInput.fromJson(
      (l$input as Map<String, dynamic>),
    );
    return Variables$Mutation$GalleryDestroy._(result$data);
  }

  Map<String, dynamic> _$data;

  Input$GalleryDestroyInput get input =>
      (_$data['input'] as Input$GalleryDestroyInput);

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
    if (other is! Variables$Mutation$GalleryDestroy ||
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

class Mutation$GalleryDestroy {
  Mutation$GalleryDestroy({
    required this.galleryDestroy,
    this.$__typename = 'Mutation',
  });

  factory Mutation$GalleryDestroy.fromJson(Map<String, dynamic> json) {
    final l$galleryDestroy = json['galleryDestroy'];
    final l$$__typename = json['__typename'];
    return Mutation$GalleryDestroy(
      galleryDestroy: (l$galleryDestroy as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final bool galleryDestroy;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$galleryDestroy = galleryDestroy;
    _resultData['galleryDestroy'] = l$galleryDestroy;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$galleryDestroy = galleryDestroy;
    final l$$__typename = $__typename;
    return Object.hashAll([l$galleryDestroy, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$GalleryDestroy || runtimeType != other.runtimeType) {
      return false;
    }
    final l$galleryDestroy = galleryDestroy;
    final lOther$galleryDestroy = other.galleryDestroy;
    if (l$galleryDestroy != lOther$galleryDestroy) {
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

const documentNodeMutationGalleryDestroy = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'GalleryDestroy'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'input')),
          type: NamedTypeNode(
            name: NameNode(value: 'GalleryDestroyInput'),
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
            name: NameNode(value: 'galleryDestroy'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'input'),
                value: VariableNode(name: NameNode(value: 'input')),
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
Mutation$GalleryDestroy _parserFn$Mutation$GalleryDestroy(
  Map<String, dynamic> data,
) => Mutation$GalleryDestroy.fromJson(data);
typedef OnMutationCompleted$Mutation$GalleryDestroy = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$GalleryDestroy?,
);

class Options$Mutation$GalleryDestroy
    extends graphql.MutationOptions<Mutation$GalleryDestroy> {
  Options$Mutation$GalleryDestroy({
    String? operationName,
    required Variables$Mutation$GalleryDestroy variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryDestroy? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$GalleryDestroy? onCompleted,
    graphql.OnMutationUpdate<Mutation$GalleryDestroy>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryDestroy',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$GalleryDestroy(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationGalleryDestroy,
         parserFn: _parserFn$Mutation$GalleryDestroy,
       );

  final OnMutationCompleted$Mutation$GalleryDestroy? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$GalleryDestroy
    extends graphql.WatchQueryOptions<Mutation$GalleryDestroy> {
  WatchOptions$Mutation$GalleryDestroy({
    String? operationName,
    required Variables$Mutation$GalleryDestroy variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$GalleryDestroy? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName ?? 'GalleryDestroy',
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeMutationGalleryDestroy,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$GalleryDestroy,
       );
}

extension ClientExtension$Mutation$GalleryDestroy on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$GalleryDestroy>> mutate$GalleryDestroy(
    Options$Mutation$GalleryDestroy options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$GalleryDestroy> watchMutation$GalleryDestroy(
    WatchOptions$Mutation$GalleryDestroy options,
  ) => this.watchMutation(options);
}
