import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/secret_store.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/models/scene.dart';
import 'package:stash_app_mobile/features/cast/cast_providers.dart';
import 'package:stash_app_mobile/features/player/player_providers.dart';

import '../fake_player.dart';

/// A Stash server that records the saved resume positions.
class _Server {
  _Server(this._server) {
    _server.listen((request) async {
      final response = request.response;
      if (request.uri.path == '/login') {
        response.headers.add(HttpHeaders.setCookieHeader, 'session=$port; Path=/');
      } else {
        final body = jsonDecode(await utf8.decoder.bind(request).join()) as Map<String, dynamic>;
        final variables = body['variables'] as Map<String, dynamic>;
        saved[variables['id'] as String] = (variables['resume_time'] as num).toDouble();
        cookies.add(request.headers.value(HttpHeaders.cookieHeader));
        response.headers.contentType = ContentType.json;
        response.write('{"data":{"__typename":"Mutation","sceneSaveActivity":true}}');
      }
      await response.close();
    });
  }

  static Future<_Server> start() async => _Server(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer _server;
  final saved = <String, double>{};
  final cookies = <String?>[];

  int get port => _server.port;

  Future<void> close() => _server.close(force: true);
}

/// Plays on the real providers, down to HTTP.
void main() {
  late _Server a;
  late _Server b;
  late FakePlayer player;
  late ProviderContainer container;
  late List<String> log;

  Future<void> setUpApp({bool session = false}) async {
    a = await _Server.start();
    b = await _Server.start();
    SharedPreferences.setMockInitialValues({
      'server_profiles': jsonEncode([
        for (final (id, server) in [('a', a), ('b', b)])
          {'id': id, 'name': id, 'url': 'http://127.0.0.1:${server.port}', if (session) 'username': 'me'},
      ]),
      'active_server': 'a',
    });
    final secrets = MemorySecretStore();
    if (session) {
      await secrets.write(ServerProfile.passwordSecret('a'), 'test');
      await secrets.write(ServerProfile.passwordSecret('b'), 'test');
    }
    player = FakePlayer();
    container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      secretStoreProvider.overrideWithValue(secrets),
      playerProvider.overrideWithValue(player),
      isCastingProvider.overrideWithValue(false),
      castPlaybackProvider.overrideWithValue(const AsyncValue.loading()),
    ]);
    addTearDown(() async {
      container.dispose();
      await a.close();
      await b.close();
    });
  }

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // The binding answers every request with 400 otherwise.
    HttpOverrides.global = null;
    log = [];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) => log.add(message ?? '');
    addTearDown(() => debugPrint = print);
  });

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 200));

  /// Scene 1 is playing at 30 s, not saved yet.
  Future<void> watch() async {
    await container.read(playbackTrackerProvider).start(const Scene(id: '1', title: 'One', duration: 100));
    await player.seek(const Duration(seconds: 30));
    await Future<void>.delayed(Duration.zero);
  }

  test('tearing the app down saves the resume position', () async {
    await setUpApp();
    await watch();
    container.dispose();
    await settle();
    expect(a.saved, {'1': 30});
    expect(log, isEmpty);
  });

  test('a server switch saves to the old server only', () async {
    await setUpApp();
    container.listen(resumeTimesProvider, (_, _) {});
    await watch();
    await container.read(serverProfilesProvider.notifier).activate('b');
    container.read(playbackTrackerProvider);
    await settle();
    expect(a.saved, {'1': 30});
    expect(b.saved, isEmpty);
    expect(container.read(resumeTimesProvider), isEmpty, reason: 'scene ids are per server');
    expect(log, isEmpty);
  });

  test('new credentials for the same server keep the position in the lists', () async {
    await setUpApp();
    container.listen(resumeTimesProvider, (_, _) {});
    await watch();
    await container
        .read(serverProfilesProvider.notifier)
        .update('a', ServerConfig(baseUrl: 'http://127.0.0.1:${a.port}', apiKey: 'test-key'));
    container.read(playbackTrackerProvider);
    await settle();
    expect(a.saved, {'1': 30});
    expect(container.read(resumeTimesProvider), {'1': 30});
    expect(log, isEmpty);
  });

  test("a session login's last save keeps the old server's cookie", () async {
    await setUpApp(session: true);
    await watch();
    // Signed in by an earlier request.
    await container.read(playbackTrackerProvider).flush();
    await player.seek(const Duration(seconds: 40));
    await Future<void>.delayed(Duration.zero);
    await container.read(serverProfilesProvider.notifier).activate('b');
    container.read(playbackTrackerProvider);
    await settle();
    expect(a.saved, {'1': 40});
    expect(a.cookies.last, 'session=${a.port}');
    expect(b.saved, isEmpty);
    expect(log, isEmpty);
  });
}
