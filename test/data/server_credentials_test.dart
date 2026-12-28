import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/data/repositories/stash_session.dart';
import 'package:stash_app_mobile/features/auth/login_page.dart';
import 'package:stash_app_mobile/l10n/errors.dart';
import 'package:stash_app_mobile/l10n/gen/app_localizations_en.dart';

void main() {
  final l = AppLocalizationsEn();

  group('user info in the address (a proxy\'s basic auth)', () {
    test('goes to images and streams on the server, decoded, and nowhere else', () {
      const config = ServerConfig(baseUrl: 'https://me:p%40ss@stash.example.com');
      final basic = 'Basic ${base64Encode(utf8.encode('me:p@ss'))}';
      expect(config.authHeaders, {'Authorization': basic});
      final container = ProviderContainer(overrides: [serverConfigProvider.overrideWithValue(config)]);
      addTearDown(container.dispose);
      final auth = container.read(authHeadersProvider);
      expect(auth.forUrl('https://stash.example.com/scene/1/stream'), {'Authorization': basic});
      expect(auth.forUrl('https://elsewhere.example.com/scene/1/stream'), isEmpty);
    });

    test('is left out of error messages', () {
      final error = unreachableException(
        http.ClientException('Connection refused', Uri.parse('https://me:secret@stash.example.com/graphql')),
      );
      for (final text in [error.message, error.detail!, errorText(l, error), errorDetails(error)!]) {
        expect(text, isNot(contains('secret')));
        expect(text, contains('stash.example.com/graphql'));
      }
      expect(errorText(l, Exception('GET http://me:secret@host/x failed')), isNot(contains('secret')));
      expect(ServerConfig.redactUserInfo('https://host/a@b and mail@host'), 'https://host/a@b and mail@host');
    });
  });

  test('a changed password shows as such, not as an unreachable server', () async {
    const config = ServerConfig(baseUrl: 'http://s', username: 'me', password: 'old');
    final session = StashSessionClient(
      MockClient((_) async => http.Response('', 401)),
      origin: Uri.parse(config.baseUrl),
      ensure: () => stashLogin(MockClient((_) async => http.Response('<html>login</html>', 200)), config),
      renew: () async => null,
    );
    final repo = StashRepository(createGraphQLClient(config, httpClient: session));
    await expectLater(
      repo.serverVersion(),
      throwsA(
        isA<StashApiException>()
            .having((e) => e.kind, 'kind', StashErrorKind.invalidCredentials)
            .having((e) => e.isNetworkError, 'isNetworkError', isFalse),
      ),
    );
  });

  group('http:// that redirects to https://', () {
    Future<String?> redirect(String baseUrl, String location, {List<http.BaseRequest>? seen}) => httpsRedirect(
      ServerConfig(baseUrl: baseUrl, apiKey: 'k'),
      client: MockClient((request) async {
        seen?.add(request);
        return http.Response('', 301, headers: {'location': location});
      }),
    );

    test('is found on the same host, asking without credentials', () async {
      final seen = <http.BaseRequest>[];
      expect(
        await redirect('http://me:pw@s.example.com/stash', 'https://s.example.com/stash/graphql', seen: seen),
        'https://me:pw@s.example.com/stash',
      );
      expect(seen.single.url.userInfo, isEmpty);
      expect(seen.single.headers.keys.map((k) => k.toLowerCase()), isNot(contains('apikey')));
    });

    test('another host, a login page or an https address is left alone', () async {
      expect(await redirect('http://s.example.com', 'https://evil.example.com/graphql'), isNull);
      expect(await redirect('http://s.example.com', 'https://s.example.com/login'), isNull);
      expect(await redirect('http://s.example.com', '/graphql'), isNull);
      expect(await redirect('https://s.example.com', 'https://s.example.com/graphql'), isNull);
    });

    test('verifying sends no credentials to such an address', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      final methods = <String>[];
      server.listen((request) {
        methods.add(request.method);
        expect(request.headers.value('ApiKey'), isNull);
        request.response
          ..statusCode = 308
          ..headers.set('location', 'https://127.0.0.1/graphql')
          ..close();
      });
      await expectLater(
        StashRepository.verifyServer(ServerConfig(baseUrl: 'http://127.0.0.1:${server.port}', apiKey: 'k')),
        throwsA(isA<ServerMovedException>().having((e) => e.baseUrl, 'baseUrl', 'https://127.0.0.1')),
      );
      expect(methods, ['GET']);
    });

    test('the login goes on, and saves, at the https address with the same credentials', () async {
      final found = await findServer(
        [const ServerConfig(baseUrl: 'http://s', username: 'me', password: 'pw')],
        verify: (c) async {
          if (c.baseUrl == 'http://s') throw const ServerMovedException('https://s');
        },
      );
      expect(found, const ServerConfig(baseUrl: 'https://s', username: 'me', password: 'pw'));
    });
  });

  test('a short session is renewed after half its time, not with every request', () {
    final start = DateTime(2026);
    StashSessionCookie cookie(int seconds) =>
        parseSessionCookie('session=a; Max-Age=$seconds', now: () => start)!;
    final short = cookie(300);
    expect(short.needsRenewal(start), isFalse);
    expect(short.needsRenewal(start.add(const Duration(seconds: 149))), isFalse);
    expect(short.needsRenewal(start.add(const Duration(seconds: 151))), isTrue);
    final long = cookie(3600);
    expect(long.needsRenewal(start.add(const Duration(minutes: 49))), isFalse);
    expect(long.needsRenewal(start.add(const Duration(minutes: 51))), isTrue);
  });
}
