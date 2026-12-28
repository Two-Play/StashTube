import 'dart:async';

import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:http/http.dart' as http;

import '../../core/api/documents/galleries.graphql.dart';
import '../../core/api/documents/groups.graphql.dart';
import '../../core/api/documents/images.graphql.dart';
import '../../core/api/documents/markers.graphql.dart';
import '../../core/api/documents/performers.graphql.dart';
import '../../core/api/documents/refs.graphql.dart';
import '../../core/api/documents/scenes.graphql.dart';
import '../../core/api/documents/studios.graphql.dart';
import '../../core/api/documents/system.graphql.dart';
import '../../core/api/documents/watch_stats.graphql.dart';
import '../../core/api/documents/tags.graphql.dart';
import '../../core/api/documents/tasks.graphql.dart';
import '../../core/api/stash_schema.graphql.dart';
import '../../core/config/server_config.dart';
import '../../core/network/origin_guard.dart';
import '../../features/player/playback_tracker.dart';
import '../connection_status.dart';
import '../models/duplicates.dart';
import '../models/gallery.dart';
import '../models/group.dart';
import '../models/image_details.dart';
import '../models/image_item.dart';
import '../models/json.dart';
import '../models/list_queries.dart';
import '../models/marker.dart';
import '../models/page_result.dart';
import '../models/performer.dart';
import '../models/performer_profile.dart';
import '../models/scene.dart';
import '../models/saved_filter.dart';
import '../models/scene_details.dart';
import '../models/scrub_thumbnails.dart';
import '../models/server_info.dart';
import '../models/server_task.dart';
import '../models/stats.dart';
import '../models/studio.dart';
import '../models/tag.dart';
import '../models/watch_history.dart';
import 'stash_session.dart';

/// What went wrong, so the UI can show the error in the user's language
/// (`errorText`); [StashApiException.message] stays English for logs.
enum StashErrorKind {
  /// The server's own error text, shown as is.
  server,
  unreachable,
  unauthorized,
  invalidCredentials,
  notReady,
  notFound,
  notSaved,

  /// iOS refused the connection into the local network: the user denied
  /// StashTube's "Local Network" permission.
  localNetworkDenied,
}

class StashApiException implements Exception {
  const StashApiException(
    this.message, {
    this.isNetworkError = false,
    this.isTimeout = false,
    this.serverBusy = false,
    this.kind = StashErrorKind.server,
    this.detail,
  });

  final String message;
  final StashErrorKind kind;

  /// Extra information for the localized text, e.g. the network error.
  final String? detail;

  /// True when the server could not be reached (wrong URL, offline, ...),
  /// as opposed to the server rejecting the query.
  final bool isNetworkError;

  /// The server (or a proxy in front of it) answered with HTTP 5xx: it is
  /// there but failing or overloaded, so retrying right away only adds load
  /// ([stashRetry] doesn't).
  final bool serverBusy;

  /// True when the server took the request but didn't answer in time: it may
  /// still be working on it, so asking again only adds to its load.
  final bool isTimeout;

  @override
  String toString() => message;
}

/// The exception for a server that couldn't be reached because of [cause];
/// [host] is the server's host when known (else read from the error text).
/// On iOS a denied "Local Network" permission makes connections into the
/// LAN fail like an unreachable host; that gets its own
/// [StashErrorKind.localNetworkDenied], so the user learns what to switch on.
///
/// A [StashApiException] stays as it is: signing in for the session cookie
/// happens inside the request ([StashSessionClient]), and a rejected password
/// is not an unreachable server. A password in the address is left out.
StashApiException unreachableException(Object cause, {String? host, String prefix = 'Could not reach the server: '}) {
  if (cause is StashApiException) return cause;
  final text = ServerConfig.redactUserInfo('$cause');
  return StashApiException(
    '$prefix$text',
    isNetworkError: true,
    isTimeout: cause is TimeoutException,
    kind: isLocalNetworkDenied(text, host: host) ? StashErrorKind.localNetworkDenied : StashErrorKind.unreachable,
    detail: text,
  );
}

/// The server answered at [config]'s address with a redirect to HTTPS on the
/// same host: it is to be used at [baseUrl].
class ServerMovedException implements Exception {
  const ServerMovedException(this.baseUrl);

  final String baseUrl;
}

/// Where an `http://` [config] redirects to HTTPS on the same host, else
/// null. A redirected POST becomes a GET without a body, and the credentials
/// stay behind on the old origin, so such an address never works itself.
/// Asked without credentials. Other redirects are left alone: a login must
/// not be sent to a host the user didn't enter.
Future<String?> httpsRedirect(ServerConfig config, {http.Client? client, Duration timeout = _verifyTimeout}) async {
  final url = Uri.parse(config.graphqlEndpoint);
  if (url.scheme != 'http') return null;
  final used = client ?? createHttpClient();
  try {
    final request = http.Request('GET', url.replace(userInfo: ''))..followRedirects = false;
    final response = await used.send(request).timeout(timeout);
    unawaited(response.stream.listen(null).cancel());
    final location = response.headers['location'];
    if (response.statusCode < 300 || response.statusCode >= 400 || location == null) return null;
    final target = url.resolve(location);
    if (target.scheme != 'https' || target.host.toLowerCase() != url.host.toLowerCase()) return null;
    if (!target.path.endsWith('/graphql')) return null;
    return ServerConfig.normalizeUrl(target.replace(userInfo: url.userInfo).toString());
  } on FormatException {
    return null;
  } catch (e) {
    throw unreachableException(e, host: url.host);
  } finally {
    if (client == null) used.close();
  }
}

/// Whether [error] (a network error's text) looks like iOS blocking the
/// connection to [host] for lack of the local network permission: a host in
/// the LAN (not loopback, not a VPN address such as Tailscale's) and
/// "No route to host" (errno 65) or "Local network prohibited".
bool isLocalNetworkDenied(String error, {String? host, TargetPlatform? platform}) {
  if ((platform ?? defaultTargetPlatform) != TargetPlatform.iOS) return false;
  final h = (host ?? _hostIn(error))?.toLowerCase();
  if (h == null || !ServerConfig.isLocalHost(h) || _isLoopbackOrVpn(h)) return false;
  return RegExp(r'errno\s*=\s*65\b|no route to host|local network prohibited', caseSensitive: false).hasMatch(error);
}

/// The host in a socket or client error's text (`uri=http://host:9999/…`
/// or `address = host`).
String? _hostIn(String error) {
  final uri = RegExp(r'uri=(\S+)').firstMatch(error);
  if (uri != null) {
    final host = Uri.tryParse(uri.group(1)!.replaceAll(RegExp(r'[,)]+$'), ''))?.host;
    if (host != null && host.isNotEmpty) return host;
  }
  return RegExp(r'address = ([^\s,]+)').firstMatch(error)?.group(1);
}

bool _isLoopbackOrVpn(String host) {
  if (host == 'localhost' || host.endsWith('.localhost') || host.endsWith('.ts.net')) return true;
  try {
    final ip = Uri.parseIPv4Address(host);
    return ip[0] == 127 || (ip[0] == 100 && ip[1] >= 64 && ip[1] <= 127);
  } on FormatException {
    return host == '::1' || host == '[::1]';
  }
}

/// Retry policy for failed providers (Riverpod 3 retries by default, up to
/// 10 times). Only retry when the server was unreachable, a few times with
/// backoff; errors the server reports (bad query, wrong API key), HTTP 5xx
/// answers (a failing or overloaded server, [StashApiException.serverBusy])
/// and requests it didn't answer in time ([StashApiException.isTimeout]) are
/// shown right away instead of hammering it.
Duration? stashRetry(int retryCount, Object error) {
  if (retryCount >= 3) return null;
  if (error is! StashApiException || !error.isNetworkError || error.serverBusy || error.isTimeout) return null;
  return Duration(milliseconds: 500 * (1 << retryCount));
}

/// No caching at all: lists are paginated and refreshed by their providers,
/// which hold the results. `networkOnly` would still write every response
/// into the normalized cache, which then grows with every page, filter and
/// random seed and is never read.
final stashGraphQLPolicies = DefaultPolicies(
  query: Policies(fetch: FetchPolicy.noCache),
  mutate: Policies(fetch: FetchPolicy.noCache),
  watchQuery: Policies(fetch: FetchPolicy.noCache),
  watchMutation: Policies(fetch: FetchPolicy.noCache),
);

/// How long to wait for an answer: the client's own default of 5 s gave up on
/// slow servers and large libraries while they were still working. A server
/// that can't be reached at all shows sooner ([connectTimeout]).
const stashRequestTimeout = Duration(seconds: 45);

/// For what can take minutes on a large library and must not be reported as
/// failed meanwhile: backup, duplicate search, merging, deleting, bulk edits.
const stashSlowRequestTimeout = Duration(minutes: 10);

/// For checking an address at the login, where several are tried in turn.
const _verifyTimeout = Duration(seconds: 15);

GraphQLClient createGraphQLClient(
  ServerConfig config, {
  http.Client? httpClient,
  StashSessionCookie? session,
  Duration timeout = stashRequestTimeout,
}) =>
    GraphQLClient(
      queryRequestTimeout: timeout,
      link: HttpLink(
        config.graphqlEndpoint,
        defaultHeaders: {...config.authHeaders, if (session != null) 'Cookie': session.header},
        httpClient: httpClient ?? OriginGuardClient(createHttpClient(), origin: Uri.parse(config.baseUrl)),
      ),
      // Required by the client; stays empty with these policies.
      cache: GraphQLCache(),
      defaultPolicies: stashGraphQLPolicies,
    );

/// A scene's place in a group: the group and the scene's position in it.
typedef SceneGroupEntry = ({String groupId, int? sceneIndex});

/// All access to the Stash GraphQL API goes through this class.
class StashRepository implements PlaybackActivityApi {
  StashRepository(this._client, {this._auth = AuthHeaders.none, http.Client? httpClient, this._onReachability})
    : _http = httpClient ?? OriginGuardClient(http.Client());

  final GraphQLClient _client;

  /// The same client with [stashSlowRequestTimeout].
  late final _slowClient = _client.copyWith(queryRequestTimeout: stashSlowRequestTimeout);

  /// Told after every call whether the server answered (true) or couldn't be
  /// reached (false); feeds [connectionStatusProvider]. Server and auth
  /// errors aren't reported.
  final void Function(bool reachable)? _onReachability;
  final AuthHeaders _auth;

  /// For non-GraphQL server files such as the sprite VTT.
  final http.Client _http;

  static const defaultPageSize = 24;

  /// Checks that [config] points to a reachable, set-up Stash server and,
  /// with a login, that it signs in.
  ///
  /// Throws a [ServerMovedException] when the address redirects to HTTPS
  /// ([httpsRedirect]), before any credentials are sent.
  static Future<void> verifyServer(ServerConfig config) async {
    final moved = await httpsRedirect(config);
    if (moved != null) throw ServerMovedException(moved);
    StashSessionCookie? session;
    if (config.usesSession) {
      final client = createHttpClient();
      try {
        session = await stashLogin(client, config);
      } finally {
        client.close();
      }
    }
    final repo = StashRepository(createGraphQLClient(config, session: session, timeout: _verifyTimeout));
    final data = await repo._query(Options$Query$SystemStatus());
    final status = toJson$Enum$SystemStatusEnum(data.systemStatus.status);
    // After a Stash update the database needs migrating: the app can still
    // be added and offers the migration ([ServerState.needsMigration]).
    if (status != 'OK' && status != 'NEEDS_MIGRATION') {
      throw StashApiException(
        'Server is reachable but not ready (status: $status).',
        kind: StashErrorKind.notReady,
        detail: status,
      );
    }
  }

  Future<String?> serverVersion() async => (await _query(Options$Query$Version())).version.version;

  Future<PageResult<Scene>> findScenes(SceneQuery query, {int page = 1, int perPage = defaultPageSize}) async {
    final data = await _query(
      Options$Query$FindScenes(
        variables: Variables$Query$FindScenes(
          filter: _findFilter(
            search: query.search,
            page: page,
            perPage: perPage,
            sort: query.sortField,
            direction: query.direction,
          ),
          scene_filter: _input(query.toSceneFilter(), Input$SceneFilterType.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    final result = data.findScenes;
    return PageResult(
      items: [
        for (final s in result.scenes)
          if (s.id != query.excludeSceneId) Scene.fromFields(s),
      ],
      totalCount: result.count,
    );
  }

  Future<PageResult<Performer>> findPerformers(
    PerformerQuery query, {
    int page = 1,
    int perPage = defaultPageSize,
  }) async {
    final data = await _query(
      Options$Query$FindPerformers(
        variables: Variables$Query$FindPerformers(
          filter: _findFilter(
            search: query.search,
            page: page,
            perPage: perPage,
            sort: query.sortField,
            direction: query.direction,
          ),
          performer_filter: _input(query.toPerformerFilter(), Input$PerformerFilterType.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    final result = data.findPerformers;
    return PageResult(items: [for (final p in result.performers) Performer.fromFields(p)], totalCount: result.count);
  }

  Future<Performer> findPerformer(String id) async {
    final data = await _query(Options$Query$FindPerformer(variables: Variables$Query$FindPerformer(id: id)));
    final performer = data.findPerformer;
    if (performer == null) throw const StashApiException('Performer not found.', kind: StashErrorKind.notFound);
    return Performer.fromFields(performer, details: performer.details);
  }

  /// The performer's details for their channel's about tab, and how many
  /// images and galleries they have.
  Future<PerformerProfile> performerProfile(String id) async {
    final data = await _query(Options$Query$PerformerProfile(variables: Variables$Query$PerformerProfile(id: id)));
    final performer = data.findPerformer;
    if (performer == null) throw const StashApiException('Performer not found.', kind: StashErrorKind.notFound);
    return PerformerProfile.fromGraphql(performer);
  }

  /// Scene markers of all scenes (the markers page), or of a channel's.
  Future<PageResult<Marker>> findMarkers(MarkerQuery query, {int page = 1, int perPage = defaultPageSize}) async {
    final data = await _query(
      Options$Query$FindSceneMarkers(
        variables: Variables$Query$FindSceneMarkers(
          filter: _findFilter(
            search: query.search,
            page: page,
            perPage: perPage,
            sort: query.sortField,
            direction: query.direction,
          ),
          scene_marker_filter: _input(query.toMarkerFilter(), Input$SceneMarkerFilterType.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    final result = data.findSceneMarkers;
    final markers = [for (final m in result.scene_markers) Marker.fromGraphql(m)];
    final ends = markers.isEmpty ? null : await _markerEnds([for (final m in markers) m.id]);
    return PageResult(
      items: ends == null ? markers : [for (final m in markers) ends.containsKey(m.id) ? m.withEnd(ends[m.id]) : m],
      totalCount: result.count,
    );
  }

  /// The marker end queries the server rejected (older Stash), so they
  /// aren't sent again.
  final _unsupportedMarkerEnds = <String>{};

  /// End times by marker id, or null on servers without them.
  Future<Map<String, double?>?> _markerEnds(List<String> ids) => _optionalMarkerEnds(
    'list',
    () async => [
      for (final m in (await _query(Options$Query$MarkerEnds(variables: Variables$Query$MarkerEnds(ids: ids))))
          .findSceneMarkers
          .scene_markers)
        (m.id, m.end_seconds),
    ],
  );

  /// End times of the scene's markers, or null on servers without them.
  Future<Map<String, double?>?> sceneMarkerEnds(String sceneId) => _optionalMarkerEnds(
    'scene',
    () async => [
      for (final m in (await _query(
            Options$Query$SceneMarkerEnds(variables: Variables$Query$SceneMarkerEnds(id: sceneId)),
          )).findScene?.scene_markers ??
          const <Query$SceneMarkerEnds$findScene$scene_markers>[])
        (m.id, m.end_seconds),
    ],
  );

  Future<Map<String, double?>?> _optionalMarkerEnds(
    String kind,
    Future<List<(String, double?)>> Function() load,
  ) async {
    if (_unsupportedMarkerEnds.contains(kind)) return null;
    try {
      return {for (final (id, end) in await load()) id: end};
    } on StashApiException catch (e) {
      if (e.isNetworkError) rethrow;
      _unsupportedMarkerEnds.add(kind);
      return null;
    }
  }

  /// How many markers [query] finds, without loading them.
  Future<int> countMarkers(MarkerQuery query) async {
    final data = await _query(
      Options$Query$SceneMarkerCount(
        variables: Variables$Query$SceneMarkerCount(
          scene_marker_filter: _input(query.toMarkerFilter(), Input$SceneMarkerFilterType.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    return data.findSceneMarkers.count;
  }

  Future<PageResult<Studio>> findStudios(StudioQuery query, {int page = 1, int perPage = defaultPageSize}) async {
    final data = await _query(
      Options$Query$FindStudios(
        variables: Variables$Query$FindStudios(
          filter: _findFilter(search: query.search, page: page, perPage: perPage, sort: 'name', direction: 'ASC'),
        ),
      ),
    );
    final result = data.findStudios;
    return PageResult(items: [for (final s in result.studios) Studio.fromFields(s)], totalCount: result.count);
  }

  Future<Studio> findStudio(String id) async {
    final data = await _query(Options$Query$FindStudio(variables: Variables$Query$FindStudio(id: id)));
    final studio = data.findStudio;
    if (studio == null) throw const StashApiException('Studio not found.', kind: StashErrorKind.notFound);
    return Studio.fromFields(studio);
  }

  /// How many images and galleries the studio and its sub-studios have.
  Future<ChannelMediaCounts> studioMediaCounts(String id) async {
    final data = await _query(Options$Query$StudioMediaCounts(variables: Variables$Query$StudioMediaCounts(id: id)));
    final studio = data.findStudio;
    if (studio == null) throw const StashApiException('Studio not found.', kind: StashErrorKind.notFound);
    return ChannelMediaCounts.fromStudio(studio);
  }

  @override
  Future<void> saveActivity(String sceneId, {required double resumeTime, required double playDuration}) => _mutate(
    Options$Mutation$SceneSaveActivity(
      variables: Variables$Mutation$SceneSaveActivity(id: sceneId, resume_time: resumeTime, playDuration: playDuration),
    ),
  );

  @override
  Future<void> addPlay(String sceneId) =>
      _mutate(Options$Mutation$SceneAddPlay(variables: Variables$Mutation$SceneAddPlay(id: sceneId)));

  /// One image with everything the viewer's info sheet shows.
  Future<ImageDetails> findImageDetails(String id) async {
    final data = await _query(Options$Query$FindImageDetails(variables: Variables$Query$FindImageDetails(id: id)));
    final image = data.findImage;
    if (image == null) throw const StashApiException('Image not found.', kind: StashErrorKind.notFound);
    return ImageDetails.fromGraphql(image);
  }

  Future<PageResult<ImageItem>> findImages(ImageQuery query, {int page = 1, int perPage = defaultPageSize}) async {
    final data = await _query(
      Options$Query$FindImages(
        variables: Variables$Query$FindImages(
          filter: _findFilter(
            search: query.search,
            page: page,
            perPage: perPage,
            sort: query.sortField,
            direction: query.direction,
          ),
          image_filter: _input(query.toImageFilter(), Input$ImageFilterType.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    final result = data.findImages;
    return PageResult(items: [for (final i in result.images) ImageItem.fromGraphql(i)], totalCount: result.count);
  }

  Future<PageResult<Gallery>> findGalleries(GalleryQuery query, {int page = 1, int perPage = defaultPageSize}) async {
    final data = await _query(
      Options$Query$FindGalleries(
        variables: Variables$Query$FindGalleries(
          filter: _findFilter(
            search: query.search,
            page: page,
            perPage: perPage,
            sort: query.sortField,
            direction: query.direction,
          ),
          gallery_filter: _input(query.toGalleryFilter(), Input$GalleryFilterType.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    final result = data.findGalleries;
    return PageResult(items: [for (final g in result.galleries) Gallery.fromFields(g)], totalCount: result.count);
  }

  Future<Gallery> findGallery(String id) async {
    final data = await _query(Options$Query$FindGallery(variables: Variables$Query$FindGallery(id: id)));
    final gallery = data.findGallery;
    if (gallery == null) throw const StashApiException('Gallery not found.', kind: StashErrorKind.notFound);
    return Gallery.fromFields(gallery);
  }

  /// Tags; without a search only tags that have scenes.
  Future<PageResult<Tag>> findTags(TagQuery query, {int page = 1, int perPage = defaultPageSize}) async {
    final data = await _query(
      Options$Query$FindTags(
        variables: Variables$Query$FindTags(
          filter: _findFilter(
            search: query.search,
            page: page,
            perPage: perPage,
            sort: query.sort.field,
            direction: query.direction,
          ),
          tag_filter: (query.search == null || query.search!.isEmpty)
              ? Input$TagFilterType(
                  scene_count: Input$IntCriterionInput(value: 0, modifier: Enum$CriterionModifier.GREATER_THAN),
                )
              : null,
        ),
      ),
    );
    final result = data.findTags;
    return PageResult(items: [for (final t in result.tags) Tag.fromFields(t)], totalCount: result.count);
  }

  Future<Tag> findTag(String id) async {
    final data = await _query(Options$Query$FindTag(variables: Variables$Query$FindTag(id: id)));
    final tag = data.findTag;
    if (tag == null) throw const StashApiException('Tag not found.', kind: StashErrorKind.notFound);
    return Tag.fromFields(tag, description: tag.description);
  }

  /// Scene filters saved in Stash's web UI; empty on servers that don't
  /// support them in this form.
  Future<List<SavedFilter>> savedSceneFilters() async {
    try {
      final data = await _query(Options$Query$SavedSceneFilters());
      return [for (final f in data.findSavedFilters) SavedFilter.fromGraphql(f)];
    } on StashApiException catch (e) {
      if (e.isNetworkError) rethrow;
      return const [];
    }
  }

  /// Scenes by id, in the order of [ids] (unknown ids are skipped).
  Future<List<Scene>> findScenesByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final data = await _query(Options$Query$FindScenesByIds(variables: Variables$Query$FindScenesByIds(ids: ids)));
    final byId = {for (final s in data.findScenes.scenes) s.id: Scene.fromFields(s)};
    return [for (final id in ids) ?byId[id]];
  }

  Future<PageResult<Group>> findGroups(GroupQuery query, {int page = 1, int perPage = defaultPageSize}) async {
    final data = await _query(
      Options$Query$FindGroups(
        variables: Variables$Query$FindGroups(
          filter: _findFilter(search: query.search, page: page, perPage: perPage, sort: 'name', direction: 'ASC'),
        ),
      ),
    );
    final result = data.findGroups;
    return PageResult(items: [for (final g in result.groups) Group.fromFields(g)], totalCount: result.count);
  }

  Future<Group> findGroup(String id) async {
    final data = await _query(Options$Query$FindGroup(variables: Variables$Query$FindGroup(id: id)));
    final group = data.findGroup;
    if (group == null) throw const StashApiException('Group not found.', kind: StashErrorKind.notFound);
    return Group.fromFields(group, synopsis: group.synopsis);
  }

  /// The groups [sceneId] is in, with its position in each (PL-1).
  Future<List<SceneGroupEntry>> sceneGroups(String sceneId) async {
    final data = await _query(Options$Query$SceneGroups(variables: Variables$Query$SceneGroups(id: sceneId)));
    final scene = data.findScene;
    if (scene == null) throw const StashApiException('Scene not found.', kind: StashErrorKind.notFound);
    return [for (final g in scene.groups) (groupId: g.group.id, sceneIndex: g.scene_index)];
  }

  /// Puts [sceneId] into exactly [groups]; returns them as saved.
  Future<List<SceneGroupEntry>> setSceneGroups(String sceneId, List<SceneGroupEntry> groups) async {
    final data = await _mutate(
      Options$Mutation$SceneSetGroups(
        variables: Variables$Mutation$SceneSetGroups(
          id: sceneId,
          groups: [for (final g in groups) Input$SceneGroupInput(group_id: g.groupId, scene_index: g.sceneIndex)],
        ),
      ),
    );
    final scene = data.sceneUpdate ?? _notSaved();
    return [for (final g in scene.groups) (groupId: g.group.id, sceneIndex: g.scene_index)];
  }

  /// The position after the group's last scene (1 for an empty group).
  Future<int> nextGroupIndex(String groupId) async {
    final data = await _query(
      Options$Query$LastGroupScene(variables: Variables$Query$LastGroupScene(group_id: groupId)),
    );
    final last = data.findScenes.scenes.firstOrNull;
    final index = last?.groups.where((g) => g.group.id == groupId).firstOrNull?.scene_index;
    return (index ?? 0) + 1;
  }

  /// The last change of each scene's groups still running (see [_changeGroups]).
  final _groupChanges = <String, Future<void>>{};

  /// Runs [change] once the scene's earlier group changes are done: each one
  /// reads the groups and writes them all back, so two at once would undo
  /// each other.
  Future<void> _changeGroups(String sceneId, Future<void> Function() change) async {
    final earlier = _groupChanges[sceneId];
    final done = Completer<void>();
    _groupChanges[sceneId] = done.future;
    try {
      if (earlier != null) await earlier;
      await change();
    } finally {
      done.complete();
      if (identical(_groupChanges[sceneId], done.future)) _groupChanges.remove(sceneId);
    }
  }

  /// Appends [sceneId] to the group, keeping the scene's other groups.
  /// Reads the scene's groups fresh, so a stale list can't drop any.
  Future<void> addSceneToGroup(String sceneId, String groupId) => _changeGroups(sceneId, () async {
    final current = await sceneGroups(sceneId);
    if (current.any((g) => g.groupId == groupId)) return;
    final index = await nextGroupIndex(groupId);
    await setSceneGroups(sceneId, [...current, (groupId: groupId, sceneIndex: index)]);
  });

  /// Removes [sceneId] from the group, keeping its other groups.
  Future<void> removeSceneFromGroup(String sceneId, String groupId) => _changeGroups(sceneId, () async {
    final current = await sceneGroups(sceneId);
    if (!current.any((g) => g.groupId == groupId)) return;
    await setSceneGroups(sceneId, [
      for (final g in current)
        if (g.groupId != groupId) g,
    ]);
  });

  Future<Group> createGroup(String name) async {
    final data = await _mutate(Options$Mutation$GroupCreate(variables: Variables$Mutation$GroupCreate(name: name)));
    final group = data.groupCreate;
    if (group == null) throw const StashApiException('Group was not created.', kind: StashErrorKind.notSaved);
    return Group.fromFields(group);
  }

  Future<LibraryStats> libraryStats() async => LibraryStats.fromGraphql((await _query(Options$Query$Stats())).stats);

  /// Null when the server doesn't support activity stats (older Stash).
  Future<ActivityStats?> activityStats() async {
    try {
      return ActivityStats.fromGraphql((await _query(Options$Query$ActivityStats())).stats);
    } on StashApiException catch (e) {
      if (e.isNetworkError) rethrow;
      return null;
    }
  }
  /// When played scenes were played, from [since] on; null when the server
  /// has no play history (older Stash). Reads played scenes most recently
  /// played first, page by page, and stops at the first page without a
  /// play since [since] or after [PlayHistory.maxScenes] scenes.
  Future<PlayHistory?> playHistory({required DateTime since}) async {
    const perPage = 250;
    final plays = <DateTime>[];
    try {
      for (var page = 1; ; page++) {
        final data = await _query(
          Options$Query$PlayHistory(
            variables: Variables$Query$PlayHistory(
              filter: _findFilter(page: page, perPage: perPage, sort: 'last_played_at', direction: 'DESC'),
            ),
          ),
        );
        final result = data.findScenes;
        var recent = false;
        for (final scene in result.scenes) {
          for (final time in scene.play_history) {
            final played = DateTime.tryParse(time)?.toLocal();
            if (played == null || played.isBefore(since)) continue;
            plays.add(played);
            recent = true;
          }
        }
        final read = page * perPage;
        if (result.scenes.isEmpty || read >= result.count || !recent) break;
        if (read >= PlayHistory.maxScenes) return PlayHistory(plays, truncated: true);
      }
    } on StashApiException catch (e) {
      if (e.isNetworkError) rethrow;
      return null;
    }
    return PlayHistory(plays);
  }


  Future<SceneDetails> findSceneDetails(String sceneId) async {
    // Both at once; the end times are optional (older Stash has none).
    // Its error (a network error) is rethrown where awaited below, or not
    // reported when the details failed first.
    final ends = sceneMarkerEnds(sceneId)..ignore();
    final data = await _query(Options$Query$FindSceneDetails(variables: Variables$Query$FindSceneDetails(id: sceneId)));
    final scene = data.findScene;
    if (scene == null) throw const StashApiException('Scene not found.', kind: StashErrorKind.notFound);
    return SceneDetails.fromGraphql(scene).withMarkerEnds(await ends);
  }

  /// Seek preview thumbnails of a scene; null if Stash hasn't generated
  /// sprites for it or they can't be loaded (previews are optional).
  Future<ScrubThumbnails?> scrubThumbnails(SceneDetails details) async {
    final vttUrl = details.vttUrl;
    if (vttUrl == null) return null;
    try {
      final response = await _http.get(Uri.parse(vttUrl), headers: _auth.forUrl(vttUrl));
      if (response.statusCode != 200) return null;
      return ScrubThumbnails.parse(response.body, spriteUrl: details.spriteUrl, vttUrl: vttUrl);
    } catch (_) {
      return null;
    }
  }

  /// [rating100] null removes the rating.
  Future<void> setSceneRating(String sceneId, int? rating100) => _mutate(
    Options$Mutation$SceneSetRating(
      variables: Variables$Mutation$SceneSetRating(id: sceneId, rating100: rating100),
    ),
  );

  // Updates: [changes] holds only the fields to change, in the GraphQL input
  // shape (e.g. {'title': 'x', 'studio_id': '3'}); the id is added here.

  Future<Scene> updateScene(String id, Map<String, dynamic> changes) async {
    final data = await _mutate(
      Options$Mutation$SceneEdit(
        variables: Variables$Mutation$SceneEdit(
          input: _updateInput(id, changes, Input$SceneUpdateInput.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    return Scene.fromFields(data.sceneUpdate ?? _notSaved());
  }

  Future<Performer> updatePerformer(String id, Map<String, dynamic> changes) async {
    final data = await _mutate(
      Options$Mutation$PerformerEdit(
        variables: Variables$Mutation$PerformerEdit(
          input: _updateInput(id, changes, Input$PerformerUpdateInput.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    final performer = data.performerUpdate ?? _notSaved();
    return Performer.fromFields(performer, details: performer.details);
  }

  Future<Studio> updateStudio(String id, Map<String, dynamic> changes) async {
    final data = await _mutate(
      Options$Mutation$StudioEdit(
        variables: Variables$Mutation$StudioEdit(
          input: _updateInput(id, changes, Input$StudioUpdateInput.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    return Studio.fromFields(data.studioUpdate ?? _notSaved());
  }

  Future<Tag> updateTag(String id, Map<String, dynamic> changes) async {
    final data = await _mutate(
      Options$Mutation$TagEdit(
        variables: Variables$Mutation$TagEdit(
          input: _updateInput(id, changes, Input$TagUpdateInput.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    final tag = data.tagUpdate ?? _notSaved();
    return Tag.fromFields(tag, description: tag.description);
  }

  Future<Gallery> updateGallery(String id, Map<String, dynamic> changes) async {
    final data = await _mutate(
      Options$Mutation$GalleryEdit(
        variables: Variables$Mutation$GalleryEdit(
          input: _updateInput(id, changes, Input$GalleryUpdateInput.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    return Gallery.fromFields(data.galleryUpdate ?? _notSaved());
  }

  static Never _notSaved() => throw const StashApiException('Nothing was saved.', kind: StashErrorKind.notSaved);

  Future<List<String>?> sceneUrls(String id) => _urls(
    () async => (await _query(Options$Query$SceneUrls(variables: Variables$Query$SceneUrls(id: id)))).findScene?.urls,
  );

  Future<List<String>?> performerUrls(String id) => _urls(
    () async => (await _query(
      Options$Query$PerformerUrls(variables: Variables$Query$PerformerUrls(id: id)),
    )).findPerformer?.urls,
  );

  Future<List<String>?> studioUrls(String id) => _urls(
    () async =>
        (await _query(Options$Query$StudioUrls(variables: Variables$Query$StudioUrls(id: id)))).findStudio?.urls,
  );

  Future<List<String>?> galleryUrls(String id) => _urls(
    () async =>
        (await _query(Options$Query$GalleryUrls(variables: Variables$Query$GalleryUrls(id: id)))).findGallery?.urls,
  );

  /// Null when the server doesn't support URL lists for this kind.
  Future<List<String>?> _urls(Future<List<String>?> Function() load) async {
    try {
      return await load() ?? const [];
    } on StashApiException catch (e) {
      if (e.isNetworkError) rethrow;
      return null;
    }
  }

  Future<Performer> createPerformer(String name) async {
    final data =
        await _mutate(Options$Mutation$PerformerCreate(variables: Variables$Mutation$PerformerCreate(name: name)));
    final performer = data.performerCreate;
    if (performer == null) throw const StashApiException('Performer was not created.', kind: StashErrorKind.notSaved);
    return Performer.fromFields(performer);
  }

  Future<Studio> createStudio(String name) async {
    final data = await _mutate(Options$Mutation$StudioCreate(variables: Variables$Mutation$StudioCreate(name: name)));
    final studio = data.studioCreate;
    if (studio == null) throw const StashApiException('Studio was not created.', kind: StashErrorKind.notSaved);
    return Studio.fromFields(studio);
  }

  Future<Tag> createTag(String name) async {
    final data = await _mutate(Options$Mutation$TagCreate(variables: Variables$Mutation$TagCreate(name: name)));
    final tag = data.tagCreate;
    if (tag == null) throw const StashApiException('Tag was not created.', kind: StashErrorKind.notSaved);
    return Tag.fromFields(tag);
  }

  /// Replaces the scene's tags; returns them as saved by the server.
  Future<List<Tag>> setSceneTags(String sceneId, List<String> tagIds) async {
    final data = await _mutate(
      Options$Mutation$SceneSetTags(
        variables: Variables$Mutation$SceneSetTags(id: sceneId, tag_ids: tagIds),
      ),
    );
    return [for (final t in data.sceneUpdate?.tags ?? const <Fragment$TagRef>[]) Tag.fromRef(t)];
  }

  /// Increments the O-counter; returns the new count.
  Future<int> addSceneO(String sceneId) async =>
      (await _mutate(Options$Mutation$SceneAddO(variables: Variables$Mutation$SceneAddO(id: sceneId)))).sceneAddO.count;

  /// Removes the latest O; returns the new count.
  Future<int> removeSceneO(String sceneId) async => (await _mutate(
    Options$Mutation$SceneDeleteO(variables: Variables$Mutation$SceneDeleteO(id: sceneId)),
  )).sceneDeleteO.count;

  Future<SceneMarker> createMarker({
    required String sceneId,
    required double seconds,
    required String primaryTagId,
    String title = '',
    double? endSeconds,
  }) async {
    final data = await _mutate(
      Options$Mutation$SceneMarkerCreate(
        variables: Variables$Mutation$SceneMarkerCreate(
          input: Input$SceneMarkerCreateInput(
            scene_id: sceneId,
            seconds: seconds,
            // Only sent when set: older servers reject the field.
            end_seconds: endSeconds,
            primary_tag_id: primaryTagId,
            title: title,
          ),
        ),
      ),
    );
    final marker = data.sceneMarkerCreate;
    if (marker == null) throw const StashApiException('Marker was not created.', kind: StashErrorKind.notSaved);
    return SceneMarker.fromFields(marker).withEnd(endSeconds);
  }

  /// Saves [changes] to a marker (`title`, `primary_tag_id`, `seconds`,
  /// `end_seconds`; an `end_seconds` of null removes the end).
  Future<SceneMarker> updateMarker(String id, Map<String, dynamic> changes) async {
    final data = await _mutate(
      Options$Mutation$SceneMarkerUpdate(
        variables: Variables$Mutation$SceneMarkerUpdate(
          input: _updateInput(id, changes, Input$SceneMarkerUpdateInput.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    final marker = data.sceneMarkerUpdate ?? _notSaved();
    final end = changes.containsKey('end_seconds') ? changes['end_seconds'] as double? : null;
    return SceneMarker.fromFields(marker).withEnd(end);
  }

  Future<void> deleteMarker(String id) async {
    final data = await _mutate(
      Options$Mutation$SceneMarkerDestroy(variables: Variables$Mutation$SceneMarkerDestroy(id: id)),
    );
    if (!data.sceneMarkerDestroy) _notSaved();
  }

  Future<void> setPerformerFavorite(String performerId, bool favorite) => _mutate(
    Options$Mutation$PerformerSetFavorite(
      variables: Variables$Mutation$PerformerSetFavorite(id: performerId, favorite: favorite),
    ),
  );

  /// Whether the studio is a favorite; null when the server has no studio
  /// favorites (Stash before 0.25) or doesn't know the studio.
  Future<bool?> studioFavorite(String studioId) async {
    try {
      final data =
          await _query(Options$Query$StudioFavorite(variables: Variables$Query$StudioFavorite(id: studioId)));
      return data.findStudio?.favorite;
    } on StashApiException catch (e) {
      if (e.isNetworkError) rethrow;
      return null;
    }
  }

  Future<void> setStudioFavorite(String studioId, bool favorite) => _mutate(
    Options$Mutation$StudioSetFavorite(
      variables: Variables$Mutation$StudioSetFavorite(id: studioId, favorite: favorite),
    ),
  );

  /// [rating100] null removes the rating.
  Future<void> setPerformerRating(String performerId, int? rating100) => _mutate(
    Options$Mutation$PerformerSetRating(
      variables: Variables$Mutation$PerformerSetRating(id: performerId, rating100: rating100),
    ),
  );

  /// The studio's rating (its `rating100` null when unrated); null when the
  /// server has no studio ratings or doesn't know the studio.
  Future<({int? rating100})?> studioRating(String studioId) async {
    try {
      final data = await _query(Options$Query$StudioRating(variables: Variables$Query$StudioRating(id: studioId)));
      final studio = data.findStudio;
      return studio == null ? null : (rating100: studio.rating100);
    } on StashApiException catch (e) {
      if (e.isNetworkError) rethrow;
      return null;
    }
  }

  /// [rating100] null removes the rating.
  Future<void> setStudioRating(String studioId, int? rating100) => _mutate(
    Options$Mutation$StudioSetRating(
      variables: Variables$Mutation$StudioSetRating(id: studioId, rating100: rating100),
    ),
  );

  Future<List<ServerJob>> jobQueue() async => [
    for (final job in (await _query(Options$Query$JobQueue())).jobQueue ?? const <Fragment$JobFields>[])
      ServerJob.fromFields(job),
  ];

  Future<void> stopJob(String id) =>
      _mutate(Options$Mutation$StopJob(variables: Variables$Mutation$StopJob(job_id: id)));

  /// Scans all library paths; returns the job id.
  Future<String> scanLibrary(Set<ScanOption> options) async => (await _mutate(
    Options$Mutation$MetadataScan(
      variables: Variables$Mutation$MetadataScan(
        input: _input(
          {for (final o in ScanOption.values) o.key: options.contains(o)},
          Input$ScanMetadataInput.fromJson,
          (i) => i.toJson(),
        )!,
      ),
    ),
  )).metadataScan;

  /// Generates what's missing (no overwrite) for the whole library.
  Future<String> generate(Set<GenerateOption> options) async => (await _mutate(
    Options$Mutation$MetadataGenerate(
      variables: Variables$Mutation$MetadataGenerate(
        input: _input(
          {for (final o in GenerateOption.values) o.key: options.contains(o), 'overwrite': false},
          Input$GenerateMetadataInput.fromJson,
          (i) => i.toJson(),
        )!,
      ),
    ),
  )).metadataGenerate;

  /// Tags all files with every performer, studio and tag their paths name.
  Future<String> autoTag() async => (await _mutate(
    Options$Mutation$MetadataAutoTag(
      variables: Variables$Mutation$MetadataAutoTag(
        input: Input$AutoTagMetadataInput(performers: const ['*'], studios: const ['*'], tags: const ['*']),
      ),
    ),
  )).metadataAutoTag;

  /// Removes the entries of files that are gone from disk.
  Future<String> clean() async => (await _mutate(
    Options$Mutation$MetadataClean(
      variables: Variables$Mutation$MetadataClean(input: Input$CleanMetadataInput(dryRun: false)),
    ),
  )).metadataClean;

  /// Looks whether a few random scenes and markers have their previews
  /// generated: Stash names the preview URLs for every scene and answers
  /// 404 for missing files.
  Future<PreviewCheck> checkPreviews({int sample = 8}) async {
    final scenes = (await findScenes(SceneQuery(sort: SceneSort.random), perPage: sample)).items;
    final markers = (await findMarkers(MarkerQuery(sort: MarkerSort.random), perPage: sample ~/ 2)).items;
    Future<int> count(Iterable<String?> urls) async =>
        (await Future.wait(urls.map(fileExists))).where((found) => found).length;
    final (animated, videos, markerAnimated) = await (
      count(scenes.map((s) => s.webpUrl)),
      count(scenes.map((s) => s.previewUrl)),
      count(markers.map((m) => m.previewUrl)),
    ).wait;
    return PreviewCheck(
      scenes: scenes.length,
      animated: animated,
      videos: videos,
      markers: markers.length,
      markerAnimated: markerAnimated,
    );
  }

  /// Whether the server has the file at [url]; asks for one byte only and
  /// reads no body: a server or proxy that ignores the range would
  /// otherwise send the whole preview.
  @visibleForTesting
  Future<bool> fileExists(String? url) async {
    if (url == null) return false;
    try {
      final request = http.Request('GET', Uri.parse(url))
        ..headers.addAll({..._auth.forUrl(url), 'Range': 'bytes=0-0'});
      final response = await _http.send(request).timeout(_existsTimeout);
      // Cancelling the body closes the connection instead of downloading it.
      unawaited(response.stream.listen(null).cancel());
      return response.statusCode == 200 || response.statusCode == 206;
    } catch (_) {
      return false;
    }
  }

  static const _existsTimeout = Duration(seconds: 15);

  // --- Deleting ---------------------------------------------------------------

  /// Deletes scenes with their generated files (previews, sprites); with
  /// [deleteFiles] also their video files on the server's disk.
  Future<void> deleteScenes(List<String> ids, {required bool deleteFiles}) async {
    final data = await _mutate(
      Options$Mutation$ScenesDestroy(
        variables: Variables$Mutation$ScenesDestroy(
          input: Input$ScenesDestroyInput(ids: ids, delete_file: deleteFiles, delete_generated: true),
        ),
      ),
      slow: true,
    );
    if (!data.scenesDestroy) _notSaved();
  }

  /// Deletes images; with [deleteFiles] also their files on disk.
  Future<void> deleteImages(List<String> ids, {required bool deleteFiles}) async {
    final data = await _mutate(
      Options$Mutation$ImagesDestroy(
        variables: Variables$Mutation$ImagesDestroy(
          input: Input$ImagesDestroyInput(ids: ids, delete_file: deleteFiles, delete_generated: true),
        ),
      ),
      slow: true,
    );
    if (!data.imagesDestroy) _notSaved();
  }

  /// Deletes a gallery; with [deleteFiles] also its zip, or the folder's
  /// images that belong to no other gallery.
  Future<void> deleteGallery(String id, {required bool deleteFiles}) async {
    final data = await _mutate(
      Options$Mutation$GalleryDestroy(
        variables: Variables$Mutation$GalleryDestroy(
          input: Input$GalleryDestroyInput(ids: [id], delete_file: deleteFiles, delete_generated: true),
        ),
      ),
      slow: true,
    );
    if (!data.galleryDestroy) _notSaved();
  }

  Future<void> deletePerformer(String id) async {
    final data = await _mutate(
      Options$Mutation$PerformerDestroy(variables: Variables$Mutation$PerformerDestroy(id: id)),
      slow: true,
    );
    if (!data.performerDestroy) _notSaved();
  }

  Future<void> deleteStudio(String id) async {
    final data = await _mutate(
      Options$Mutation$StudioDestroy(variables: Variables$Mutation$StudioDestroy(id: id)),
      slow: true,
    );
    if (!data.studioDestroy) _notSaved();
  }

  Future<void> deleteTag(String id) async {
    final data = await _mutate(
      Options$Mutation$TagDestroy(variables: Variables$Mutation$TagDestroy(id: id)),
      slow: true,
    );
    if (!data.tagDestroy) _notSaved();
  }

  Future<void> deleteGroup(String id) async {
    final data = await _mutate(
      Options$Mutation$GroupDestroy(variables: Variables$Mutation$GroupDestroy(id: id)),
      slow: true,
    );
    if (!data.groupDestroy) _notSaved();
  }

  // --- Images -----------------------------------------------------------------

  /// Saves [changes] to an image (`title`, `rating100`, `tag_ids`, ...).
  Future<void> updateImage(String id, Map<String, dynamic> changes) async {
    final data = await _mutate(
      Options$Mutation$ImageEdit(
        variables: Variables$Mutation$ImageEdit(
          input: _updateInput(id, changes, Input$ImageUpdateInput.fromJson, (i) => i.toJson()),
        ),
      ),
    );
    if (data.imageUpdate == null) _notSaved();
  }

  /// Increments the image's O-counter; returns the new count.
  Future<int> addImageO(String id) async =>
      (await _mutate(Options$Mutation$ImageIncrementO(variables: Variables$Mutation$ImageIncrementO(id: id))))
          .imageIncrementO;

  /// Decrements the image's O-counter; returns the new count.
  Future<int> removeImageO(String id) async =>
      (await _mutate(Options$Mutation$ImageDecrementO(variables: Variables$Mutation$ImageDecrementO(id: id))))
          .imageDecrementO;

  // --- Galleries --------------------------------------------------------------

  /// The gallery's chapters by position; empty when the server has none.
  Future<List<GalleryChapter>> galleryChapters(String galleryId) async {
    final data =
        await _query(Options$Query$GalleryChapters(variables: Variables$Query$GalleryChapters(id: galleryId)));
    return [for (final c in data.findGallery?.chapters ?? const <Query$GalleryChapters$findGallery$chapters>[]) GalleryChapter.fromGraphql(c)]
      ..sort((a, b) => a.imageIndex.compareTo(b.imageIndex));
  }

  Future<void> createGalleryChapter({required String galleryId, required String title, required int imageIndex}) async {
    final data = await _mutate(
      Options$Mutation$GalleryChapterCreate(
        variables: Variables$Mutation$GalleryChapterCreate(
          input: Input$GalleryChapterCreateInput(gallery_id: galleryId, title: title, image_index: imageIndex),
        ),
      ),
    );
    if (data.galleryChapterCreate == null) _notSaved();
  }

  Future<void> updateGalleryChapter(String id, {String? title, int? imageIndex}) async {
    final data = await _mutate(
      Options$Mutation$GalleryChapterUpdate(
        variables: Variables$Mutation$GalleryChapterUpdate(
          input: Input$GalleryChapterUpdateInput(id: id, title: title, image_index: imageIndex),
        ),
      ),
    );
    if (data.galleryChapterUpdate == null) _notSaved();
  }

  Future<void> deleteGalleryChapter(String id) async {
    final data = await _mutate(
      Options$Mutation$GalleryChapterDestroy(variables: Variables$Mutation$GalleryChapterDestroy(id: id)),
    );
    if (!data.galleryChapterDestroy) _notSaved();
  }

  /// Makes [imageId] the gallery's cover; [resetGalleryCover] goes back to
  /// Stash's choice.
  Future<void> setGalleryCover(String galleryId, String imageId) async {
    final data = await _mutate(
      Options$Mutation$SetGalleryCover(
        variables: Variables$Mutation$SetGalleryCover(
          input: Input$GallerySetCoverInput(gallery_id: galleryId, cover_image_id: imageId),
        ),
      ),
    );
    if (!data.setGalleryCover) _notSaved();
  }

  Future<void> resetGalleryCover(String galleryId) async {
    final data = await _mutate(
      Options$Mutation$ResetGalleryCover(
        variables: Variables$Mutation$ResetGalleryCover(input: Input$GalleryResetCoverInput(gallery_id: galleryId)),
      ),
    );
    if (!data.resetGalleryCover) _notSaved();
  }

  // --- Scenes in bulk, merging, duplicates ------------------------------------

  /// Makes the frame at [seconds] the scene's cover; Stash does it as a job,
  /// whose id is returned.
  Future<String> generateSceneCover(String sceneId, double seconds) async => (await _mutate(
    Options$Mutation$SceneGenerateScreenshot(
      variables: Variables$Mutation$SceneGenerateScreenshot(id: sceneId, at: seconds),
    ),
    slow: true,
  )).sceneGenerateScreenshot;

  /// Applies [changes] to all of [ids]: `rating100`, `organized`,
  /// `studio_id`, or `tag_ids`/`performer_ids`/`group_ids` as
  /// `{'ids': [...], 'mode': 'ADD' | 'REMOVE' | 'SET'}`.
  Future<void> bulkUpdateScenes(List<String> ids, Map<String, dynamic> changes) async {
    final data = await _mutate(
      Options$Mutation$BulkSceneUpdate(
        variables: Variables$Mutation$BulkSceneUpdate(
          input: _input({'ids': ids, ...changes}, Input$BulkSceneUpdateInput.fromJson, (i) => i.toJson())!,
        ),
      ),
      slow: true,
    );
    if (data.bulkSceneUpdate == null) _notSaved();
  }

  /// Merges [sources] into [destination] (files, plays and O-history move
  /// over; the sources are deleted).
  Future<void> mergeScenes(List<String> sources, String destination) async {
    final data = await _mutate(
      Options$Mutation$SceneMerge(
        variables: Variables$Mutation$SceneMerge(
          input: Input$SceneMergeInput(
            source: sources,
            destination: destination,
            play_history: true,
            o_history: true,
          ),
        ),
      ),
      slow: true,
    );
    if (data.sceneMerge == null) _notSaved();
  }

  /// Moves everything of [sources] to [destination] and deletes them.
  Future<void> mergePerformers(List<String> sources, String destination) => _mutate(
    Options$Mutation$PerformerMerge(
      variables: Variables$Mutation$PerformerMerge(
        input: Input$PerformerMergeInput(source: sources, destination: destination),
      ),
    ),
    slow: true,
  );

  Future<void> mergeTags(List<String> sources, String destination) async {
    final data = await _mutate(
      Options$Mutation$TagsMerge(
        variables: Variables$Mutation$TagsMerge(input: Input$TagsMergeInput(source: sources, destination: destination)),
      ),
      slow: true,
    );
    if (data.tagsMerge == null) _notSaved();
  }

  /// Groups of scenes whose videos look alike; needs Stash's perceptual
  /// hashes (generated by a scan or "Generate"). [durationDiff] in seconds
  /// limits how far their lengths may differ (null: any).
  Future<List<List<DuplicateScene>>> findDuplicateScenes({required int distance, double? durationDiff}) async {
    final data = await _query(
      Options$Query$FindDuplicateScenes(
        variables: Variables$Query$FindDuplicateScenes(distance: distance, duration_diff: durationDiff ?? -1),
      ),
      slow: true,
    );
    return [
      for (final group in data.findDuplicateScenes)
        if (group.length > 1) [for (final s in group) DuplicateScene.fromGraphql(s)],
    ];
  }

  // --- Saved filters ----------------------------------------------------------

  /// Saves [query]'s filter, search and sort as a scene filter named [name],
  /// in the web UI's format so both can use it; with [id] it replaces that
  /// filter. Returns the saved filter's id.
  ///
  /// [base] is the saved filter the list shows, if any: all of it is kept,
  /// also what the app can't show, with the picked criteria on top; throws a
  /// [SavedFilterConflict] when they don't fit together. With [keepSort] its
  /// sort stays as well, which the app may not know.
  Future<String> saveSceneFilter({
    String? id,
    required String name,
    required SceneQuery query,
    SavedFilter? base,
    bool keepSort = false,
  }) async {
    final filter = query.filter;
    final direction = keepSort ? base?.direction : query.direction;
    final picked = toSavedSceneFilter(
      filter.toOwnCriteria(),
      labels: {
        'tags': {for (final t in filter.tags) t.id: t.name},
        'performers': {for (final p in filter.performers) p.id: p.name},
        'studios': {for (final s in filter.studios) s.id: s.name},
      },
    );
    final data = await _mutate(
      Options$Mutation$SaveFilter(
        variables: Variables$Mutation$SaveFilter(
          input: Input$SaveFilterInput(
            id: id,
            mode: Enum$FilterMode.SCENES,
            name: name,
            find_filter: Input$FindFilterType(
              q: query.search == null || query.search!.isEmpty ? null : query.search,
              sort: keepSort ? base?.sort : query.sortField,
              direction: direction == null ? null : fromJson$Enum$SortDirectionEnum(direction),
            ),
            object_filter: extendSavedFilter(
              base?.objectFilter ?? toSavedSceneFilter(filter.savedFilter ?? const {}),
              picked,
            ),
            ui_options: base?.uiOptions,
          ),
        ),
      ),
    );
    return data.saveFilter.id;
  }

  /// Renames a saved scene filter, keeping what it filters as saved.
  Future<void> renameSavedFilter(SavedFilter filter, String name) => _mutate(
    Options$Mutation$SaveFilter(
      variables: Variables$Mutation$SaveFilter(
        input: Input$SaveFilterInput(
          id: filter.id,
          mode: Enum$FilterMode.SCENES,
          name: name,
          find_filter: Input$FindFilterType(
            q: filter.search,
            sort: filter.sort,
            direction: filter.direction == null ? null : fromJson$Enum$SortDirectionEnum(filter.direction!),
          ),
          object_filter: filter.objectFilter,
          ui_options: filter.uiOptions,
        ),
      ),
    ),
  );

  Future<void> deleteSavedFilter(String id) async {
    final data =
        await _mutate(Options$Mutation$DestroySavedFilter(variables: Variables$Mutation$DestroySavedFilter(id: id)));
    if (!data.destroySavedFilter) _notSaved();
  }

  // --- The server -------------------------------------------------------------

  Future<ServerStatus> systemStatus() async =>
      ServerStatus.fromGraphql((await _query(Options$Query$SystemStatus())).systemStatus);

  /// [systemStatus] in the background (the migration banner): null on any
  /// error, which isn't reported as the server being unreachable either.
  Future<ServerStatus?> systemStatusQuietly() async {
    try {
      return ServerStatus.fromGraphql((await _send(() => _client.query(Options$Query$SystemStatus()))).systemStatus);
    } catch (_) {
      return null;
    }
  }

  /// The newest Stash release; null when the server can't tell (no internet
  /// there, or GitHub's limit).
  Future<StashRelease?> latestRelease() async {
    try {
      return StashRelease.fromGraphql((await _query(Options$Query$LatestVersion())).latestversion);
    } on StashApiException catch (e) {
      if (e.isNetworkError) rethrow;
      return null;
    }
  }

  /// The server's recent log lines, newest first.
  Future<List<ServerLogEntry>> serverLogs() async {
    final entries = [for (final e in (await _query(Options$Query$ServerLogs())).logs) ServerLogEntry.fromGraphql(e)];
    // Stable, so lines of the same second keep the server's order.
    final indexed = entries.indexed.toList()
      ..sort((a, b) {
        final ta = a.$2.time, tb = b.$2.time;
        final c = ta == null || tb == null ? 0 : tb.compareTo(ta);
        return c != 0 ? c : a.$1.compareTo(b.$1);
      });
    return [for (final (_, e) in indexed) e];
  }

  /// Migrates the database after a Stash update, backing it up first to
  /// Stash's backup location. Returns the job's id.
  Future<String> migrateDatabase() async =>
      (await _mutate(Options$Mutation$Migrate(variables: Variables$Mutation$Migrate(backupPath: '')))).migrate;

  /// Backs up the database on the server (its backup directory).
  Future<void> backupDatabase() => _mutate(Options$Mutation$BackupDatabase(), slow: true);

  /// Stash's database maintenance (`VACUUM`, `ANALYZE`) as a job.
  Future<String> optimiseDatabase() async => (await _mutate(Options$Mutation$OptimiseDatabase())).optimiseDatabase;

  Future<void> stopAllJobs() => _mutate(Options$Mutation$StopAllJobs());

  static Input$FindFilterType _findFilter({
    String? search,
    required int page,
    required int perPage,
    required String sort,
    required String direction,
  }) => Input$FindFilterType(
    q: search == null || search.isEmpty ? null : search,
    page: page,
    per_page: perPage,
    sort: sort,
    direction: fromJson$Enum$SortDirectionEnum(direction),
  );

  static T _updateInput<T>(
    String id,
    Map<String, dynamic> changes,
    T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic> Function(T) toJson,
  ) => _input({'id': id, ...changes}, fromJson, toJson)!;

  /// Turns a filter or update built as a map (the app's queries and forms
  /// build them that way) into its generated input type. The generated
  /// parser ignores keys the schema doesn't have; in debug builds and tests
  /// such a key fails here instead of silently going missing.
  static T? _input<T>(
    Map<String, dynamic>? map,
    T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic> Function(T) toJson,
  ) {
    if (map == null) return null;
    assert(fitsInput(map, fromJson, toJson), 'Not in the Stash schema: $map');
    return fromJson(map);
  }

  /// [slow] waits up to [stashSlowRequestTimeout].
  Future<T> _query<T>(QueryOptions<T> options, {bool slow = false}) =>
      _run(() => (slow ? _slowClient : _client).query(options));

  Future<T> _mutate<T>(MutationOptions<T> options, {bool slow = false}) =>
      _run(() => (slow ? _slowClient : _client).mutate(options));

  Future<T> _run<T>(Future<QueryResult<T>> Function() request) async {
    try {
      final data = await _send(request);
      _onReachability?.call(true);
      return data;
    } on StashApiException catch (e) {
      if (e.isNetworkError) _onReachability?.call(false);
      rethrow;
    }
  }

  /// The server's host, for telling a blocked local network apart.
  String? get _host => switch (_client.link) {
        HttpLink(:final uri) => uri.host,
        _ => null,
      };

  Future<T> _send<T>(Future<QueryResult<T>> Function() request) async {
    final QueryResult<T> result;
    try {
      result = await request();
    } catch (e) {
      throw unreachableException(e, host: _host, prefix: '');
    }

    final exception = result.exception;
    if (exception != null) {
      final link = exception.linkException;
      if (link is HttpLinkServerException) {
        // Stash answers invalid queries (e.g. fields unknown to older
        // versions) with HTTP 422 plus GraphQL errors: not a network problem.
        final errors = link.parsedResponse?.errors ?? const [];
        if (errors.isNotEmpty) throw StashApiException(errors.map((e) => e.message).join('\n'));
      }
      // Without a valid API key Stash answers 401 with an empty body, which
      // the link fails to parse (HttpLinkParserException).
      final status = switch (link) {
        HttpLinkServerException(:final response) || HttpLinkParserException(:final response) => response.statusCode,
        _ => null,
      };
      if (status == 401 || status == 403) {
        throw const StashApiException('Not authorized \u2013 check the API key.', kind: StashErrorKind.unauthorized);
      }
      if (link is HttpLinkParserException && status != null && status >= 300) {
        // Not a Stash answer (wrong address, a proxy's error page): retrying
        // only helps when the server side is failing.
        throw StashApiException(
          'The server answered with HTTP $status.',
          isNetworkError: status >= 500,
          serverBusy: status >= 500,
          kind: StashErrorKind.unreachable,
          detail: 'HTTP $status',
        );
      }
      if (link != null) {
        throw unreachableException(link.originalException ?? link, host: _host);
      }
      throw StashApiException(exception.graphqlErrors.map((e) => e.message).join('\n'));
    }
    try {
      return result.parsedData ?? (throw const StashApiException('The server sent no data.'));
    } on StashApiException {
      rethrow;
    } catch (e) {
      // A response that doesn't match the generated types: another schema.
      throw StashApiException('Unexpected response from the server: $e');
    }
  }
}

final graphQLClientProvider = Provider<GraphQLClient>((ref) {
  final config = ref.watch(serverConfigProvider);
  if (config == null) throw StateError('No server configured');
  return createGraphQLClient(config, httpClient: ref.watch(stashHttpClientProvider));
});

// Not on authHeadersProvider: a renewed session cookie must not rebuild the
// repository and everything loaded through it; the client adds the cookie.
final stashRepositoryProvider = Provider<StashRepository>((ref) {
  final serverId = ref.watch(activeServerIdProvider);
  return StashRepository(
    ref.watch(graphQLClientProvider),
    auth: switch (ref.watch(serverConfigProvider)) {
      final config? => AuthHeaders(Uri.parse(config.baseUrl), config.authHeaders),
      null => AuthHeaders.none,
    },
    httpClient: ref.watch(stashHttpClientProvider),
    // Read on each report, not watched: the status doesn't rebuild the
    // repository. Calls that end after a server switch report nothing.
    onReachability: (reachable) {
      if (ref.mounted && ref.read(activeServerIdProvider) == serverId) {
        ref.read(connectionStatusProvider.notifier).report(reachable: reachable);
      }
    },
  );
});
