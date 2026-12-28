import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/config/server_config.dart';
import '../../core/network/origin_guard.dart';
import 'stash_repository.dart';

/// Stash's session cookie after signing in (2.7).
class StashSessionCookie {
  const StashSessionCookie(this.value, {this.expires, this.lifetime});

  final String value;

  /// From the cookie's `Max-Age`; null when the server sent none.
  final DateTime? expires;

  /// How long the cookie was valid when it was issued.
  final Duration? lifetime;

  /// Renewed this long before it expires, so a stream opened with it
  /// doesn't lose it right away.
  static const renewBefore = Duration(minutes: 10);

  /// Whether to sign in again at [now]: [renewBefore] it expires, but not
  /// before half its lifetime is over. A session as short as that would
  /// otherwise be renewed with every request.
  bool needsRenewal(DateTime now) {
    final expires = this.expires;
    if (expires == null) return false;
    final half = lifetime == null ? renewBefore : lifetime! ~/ 2;
    return !expires.isAfter(now.add(half < renewBefore ? half : renewBefore));
  }

  String get header => 'session=$value';
}

/// How long signing in may take, answer included, before it counts as
/// unreachable: a server that keeps the connection open must not leave the
/// login spinning forever.
const stashLoginTimeout = Duration(seconds: 20);

/// Signs in with [config]'s username and password the way Stash's login
/// page does (`POST /login`). Stash answers a valid login with a redirect
/// and a `session` cookie, a wrong one with the login page again. Only the
/// headers are read; the body is dropped unread. The caller closes
/// [client], which also ends a request that timed out.
Future<StashSessionCookie> stashLogin(
  http.Client client,
  ServerConfig config, {
  DateTime Function()? now,
  Duration timeout = stashLoginTimeout,
}) async {
  final request = http.Request('POST', Uri.parse('${config.baseUrl}/login'))
    ..followRedirects = false
    ..headers.addAll({'Authorization': ?config.basicAuth})
    ..bodyFields = {'username': config.username ?? '', 'password': config.password ?? ''};
  final http.StreamedResponse response;
  try {
    response = await client.send(request).timeout(timeout);
    unawaited(response.stream.listen(null).cancel());
  } catch (e) {
    throw unreachableException(e, host: request.url.host);
  }
  return parseSessionCookie(response.headers['set-cookie'] ?? '', now: now) ??
      (throw const StashApiException('Invalid username or password.', kind: StashErrorKind.invalidCredentials));
}

/// The `session` cookie in a `Set-Cookie` header (several cookies are
/// joined by commas), or null.
StashSessionCookie? parseSessionCookie(String setCookie, {DateTime Function()? now}) {
  final match = RegExp(r'(?:^|[,\s])session=([^;,\s]+)').firstMatch(setCookie);
  if (match == null) return null;
  // The attributes of this cookie: up to the next cookie ("…, name=").
  final rest = setCookie.substring(match.end);
  final end = RegExp(r',\s*[^\s;=,]+=').firstMatch(rest)?.start ?? rest.length;
  final maxAge = RegExp(r'Max-Age=(\d+)', caseSensitive: false).firstMatch(rest.substring(0, end));
  final lifetime = maxAge == null ? null : Duration(seconds: int.parse(maxAge.group(1)!));
  return StashSessionCookie(
    match.group(1)!,
    expires: lifetime == null ? null : (now ?? DateTime.now)().add(lifetime),
    lifetime: lifetime,
  );
}

/// The session cookie of the active server, when it signs in with a
/// username and password instead of an API key; null otherwise or before
/// the first request.
class StashSessionNotifier extends Notifier<StashSessionCookie?> {
  Future<StashSessionCookie?>? _pending;

  /// How long a rejected username or password is answered from memory
  /// instead of asking the server again: every request would otherwise send
  /// a login first, which costs the server a password hash each and can
  /// trip a ban for failed logins.
  static const rejectedFor = Duration(minutes: 1);

  /// The last rejected login, for [rejectedFor].
  ({ServerConfig config, DateTime at, StashApiException error})? _rejected;

  /// Injectable for tests.
  @visibleForTesting
  http.Client Function() createClient = createHttpClient;
  @visibleForTesting
  DateTime Function() now = DateTime.now;

  @override
  StashSessionCookie? build() {
    ref.watch(serverConfigProvider);
    _pending = null;
    _rejected = null;
    return null;
  }

  /// A valid cookie, signing in first when there is none or it is about to
  /// expire; null when the server doesn't use a session.
  Future<StashSessionCookie?> ensure() async {
    final config = ref.read(serverConfigProvider);
    if (config == null || !config.usesSession) return null;
    final cookie = state;
    if (cookie != null && !cookie.needsRenewal(now())) return cookie;
    return renew();
  }

  /// Signs in again, e.g. after the server rejected the cookie. Concurrent
  /// calls share one login.
  Future<StashSessionCookie?> renew() => _pending ??= _login().whenComplete(() => _pending = null);

  Future<StashSessionCookie?> _login() async {
    final config = ref.read(serverConfigProvider);
    if (config == null || !config.usesSession) return null;
    final rejected = _rejected;
    if (rejected != null && rejected.config == config && now().difference(rejected.at) < rejectedFor) {
      throw rejected.error;
    }
    final client = createClient();
    try {
      final StashSessionCookie cookie;
      try {
        cookie = await stashLogin(client, config, now: now);
      } on StashApiException catch (e) {
        if (e.kind == StashErrorKind.invalidCredentials) _rejected = (config: config, at: now(), error: e);
        rethrow;
      }
      _rejected = null;
      // Another server or changed credentials meanwhile.
      if (!ref.mounted || ref.read(serverConfigProvider) != config) return null;
      state = cookie;
      return cookie;
    } finally {
      client.close();
    }
  }
}

final stashSessionProvider = NotifierProvider<StashSessionNotifier, StashSessionCookie?>(StashSessionNotifier.new);

/// Sends the session cookie with every request to the server's [origin]
/// and, when the server answers 401, signs in again and repeats the request
/// once. Requests to other origins go out without it.
class StashSessionClient extends http.BaseClient {
  StashSessionClient(this._inner, {required this.origin, required this.ensure, required this.renew});

  final http.Client _inner;
  final Uri origin;
  final Future<StashSessionCookie?> Function() ensure;
  final Future<StashSessionCookie?> Function() renew;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (!sameOrigin(request.url, origin)) return _inner.send(request);
    final cookie = await ensure();
    if (cookie == null) return _inner.send(request);

    // Copied before sending: a sent request can't be sent again.
    final retry = request is http.Request ? _copy(request) : null;
    request.headers['Cookie'] = cookie.header;
    final response = await _inner.send(request);
    if (response.statusCode != 401 || retry == null) return response;

    await response.stream.drain<void>();
    final renewed = await renew();
    if (renewed == null) return _inner.send(retry);
    retry.headers['Cookie'] = renewed.header;
    return _inner.send(retry);
  }

  static http.Request _copy(http.Request request) => http.Request(request.method, request.url)
    ..headers.addAll(request.headers)
    ..bodyBytes = request.bodyBytes
    ..followRedirects = request.followRedirects
    ..maxRedirects = request.maxRedirects
    ..persistentConnection = request.persistentConnection;

  @override
  void close() => _inner.close();
}

/// The HTTP client for the active server's GraphQL API and files: adds the
/// session cookie where needed (the API key is a default header), and
/// keeps both on the server's origin, redirects included
/// ([OriginGuardClient]).
///
/// A replaced client (server switch, teardown) still has a request to send:
/// the last playback position, saved while the providers are disposed. So it
/// is not closed (idle connections time out by themselves) and its callbacks
/// don't use `ref` any more, only the cookie it last had for its own server.
final stashHttpClientProvider = Provider<http.Client>((ref) {
  final config = ref.watch(serverConfigProvider);
  final origin = Uri.parse(config?.baseUrl ?? ServerConfig.demoUrl);
  final usesSession = config?.usesSession ?? false;
  StashSessionCookie? last;
  return StashSessionClient(
    OriginGuardClient(createHttpClient(), origin: origin),
    origin: origin,
    ensure: () async {
      if (!usesSession || !ref.mounted) return last;
      return last = await ref.read(stashSessionProvider.notifier).ensure();
    },
    renew: () async {
      if (!usesSession || !ref.mounted) return null;
      return last = await ref.read(stashSessionProvider.notifier).renew();
    },
  );
});

/// Auth headers for the current server, for image and video requests:
/// the API key, or the session cookie once signed in. Bound to the
/// server's origin: take them with [AuthHeaders.forUrl].
final authHeadersProvider = Provider<AuthHeaders>((ref) {
  final config = ref.watch(serverConfigProvider);
  if (config == null) return AuthHeaders.none;
  final headers = config.authHeaders;
  final cookie = ref.watch(stashSessionProvider);
  return AuthHeaders(
    Uri.parse(config.baseUrl),
    cookie == null ? headers : {...headers, 'Cookie': cookie.header},
  );
});
