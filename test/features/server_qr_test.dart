import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/secret_store.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/auth/login_page.dart';
import 'package:stash_app_mobile/features/security/app_lock.dart';
import 'package:stash_app_mobile/features/server_qr/server_qr.dart';
import 'package:stash_app_mobile/features/server_qr/server_qr_page.dart';
import 'package:stash_app_mobile/l10n/gen/app_localizations.dart';

const _server = ServerProfile(
  id: 's1',
  name: 'Home & "NAS"',
  baseUrl: 'https://proxy:proxypass@stash.example.com/stash',
  apiKey: 'ab+c/d=&e',
  username: 'me',
  password: 'secretpassword',
);

class _Scanner implements QrScanner {
  String? result;
  QrScanError? error;

  @override
  Future<String?> scan({required String hint, required String cancel}) async {
    if (error != null) throw QrScanException(error!);
    return result;
  }
}

void main() {
  final l = lookupAppLocalizations(const Locale('en'));

  group('code', () {
    test('holds address and name, the key only when asked, never a password', () {
      final plain = ServerQr.of(_server).encode();
      expect(plain, isNot(contains('proxypass')));
      expect(plain, isNot(contains('secretpassword')));
      final read = ServerQr.tryParse(plain)!;
      expect(read.url, 'https://stash.example.com/stash');
      expect(read.name, _server.name);
      expect(read.apiKey, isNull);

      final withKey = ServerQr.of(_server, includeKey: true).encode();
      expect(withKey, isNot(contains('proxypass')));
      expect(withKey, isNot(contains('secretpassword')));
      expect(ServerQr.tryParse(withKey)!.apiKey, _server.apiKey);
    });

    test('a plain web address works, other codes do not', () {
      expect(ServerQr.tryParse('http://nas:9999/')!.url, 'http://nas:9999');
      expect(ServerQr.tryParse('http://good.example@evil.example')!.url, 'http://evil.example');
      for (final text in [
        '',
        'hello',
        'WIFI:S:home;;',
        'mailto:a@b.c',
        'stashtube://server?v=2&url=http%3A%2F%2Fnas',
        'stashtube://server?v=1',
        'stashtube://server?v=1&url=ftp%3A%2F%2Fnas',
        'stashtube://other?v=1&url=http%3A%2F%2Fnas',
        'stashtube://server?v=1&url=%E0%A4%A',
      ]) {
        expect(ServerQr.tryParse(text), isNull, reason: text);
      }
    });
  });

  Widget app(Widget home, ProviderContainer container) => UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      );

  Future<ProviderContainer> containerWith(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
    List<ServerConfig>? tried,
    _Scanner? scanner,
    MemorySecretStore? secrets,
  }) async {
    final container = (await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues(prefs);
      final stored = await SharedPreferences.getInstance();
      return ProviderContainer(overrides: [
        sharedPreferencesProvider.overrideWithValue(stored),
        secretStoreProvider.overrideWithValue(secrets ?? MemorySecretStore()),
        if (scanner != null) qrScannerProvider.overrideWithValue(scanner),
        if (tried != null)
          serverVerifierProvider.overrideWithValue((config) async {
            tried.add(config);
            throw const StashApiException('no', kind: StashErrorKind.unauthorized);
          }),
      ]);
    }))!;
    addTearDown(container.dispose);
    return container;
  }

  testWidgets('the key is off until confirmed', (tester) async {
    final container = await containerWith(tester);
    await tester.pumpWidget(app(const ServerQrPage(server: _server), container));
    expect(find.byType(QrImageView), findsOneWidget);
    Switch toggle() => tester.widget<Switch>(find.byType(Switch));
    expect(toggle().value, isFalse);

    Future<void> tapSwitch() async {
      await tester.ensureVisible(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
    }

    await tapSwitch();
    expect(find.text(l.qrKeyWarning), findsOneWidget);
    await tester.tap(find.text(l.cancel));
    await tester.pumpAndSettle();
    expect(toggle().value, isFalse);

    await tapSwitch();
    await tester.tap(find.widgetWithText(TextButton, l.qrKeyInclude));
    await tester.pumpAndSettle();
    expect(toggle().value, isTrue);
    expect(find.text(l.qrKeyShown), findsOneWidget);
  });

  testWidgets('with the app lock the key asks for the PIN first', (tester) async {
    final secrets = MemorySecretStore();
    final container = await containerWith(tester, secrets: secrets);
    await tester.runAsync(() => container.read(appLockSettingsProvider.notifier).enable('1234'));
    await tester.pumpWidget(app(const ServerQrPage(server: _server), container));
    await tester.ensureVisible(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, l.qrKeyInclude));
    await tester.pumpAndSettle();
    expect(find.text(l.enterYourPin), findsOneWidget);
    expect(find.text(l.qrKeyShown), findsNothing);
  });

  testWidgets('a scan only fills the login; connecting asks as usual', (tester) async {
    final tried = <ServerConfig>[];
    final scanner = _Scanner()
      ..result = ServerQr.of(
        const ServerProfile(id: 'x', name: 'Cabin', baseUrl: 'http://stash.example.com:9999', apiKey: 'k1'),
        includeKey: true,
      ).encode();
    final container = await containerWith(tester, tried: tried, scanner: scanner);
    await tester.pumpWidget(app(const LoginPage(), container));
    await tester.tap(find.text(l.qrScan));
    await tester.pumpAndSettle();

    expect(tried, isEmpty, reason: 'nothing is sent by scanning');
    expect(find.text('http://stash.example.com:9999'), findsOneWidget);
    expect(find.text('Cabin'), findsOneWidget);
    expect(find.text(l.qrFilledWithKey), findsOneWidget);

    // Plain HTTP over the internet: the usual warning.
    await tester.ensureVisible(find.text(l.connect));
    await tester.tap(find.text(l.connect));
    await tester.pumpAndSettle();
    expect(find.text(l.insecureConnectionTitle), findsOneWidget);
    await tester.tap(find.text(l.connectAnyway));
    await tester.pumpAndSettle();
    expect(tried.single.apiKey, isNull, reason: 'first without credentials');
    expect(find.widgetWithText(TextFormField, 'k1'), findsOneWidget, reason: 'filled in for the second step');
  });

  testWidgets('a scanned key does not follow a changed address', (tester) async {
    final tried = <ServerConfig>[];
    final scanner = _Scanner()..result = 'stashtube://server?v=1&url=http%3A%2F%2Fnas&key=k1';
    final container = await containerWith(tester, tried: tried, scanner: scanner);
    await tester.pumpWidget(app(const LoginPage(), container));
    await tester.tap(find.text(l.qrScan));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, l.serverUrl), 'http://other');
    await tester.ensureVisible(find.text(l.connect));
    await tester.tap(find.text(l.connect));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, 'k1'), findsNothing);
    expect(find.text(l.qrFilledWithKey), findsNothing);
  });

  testWidgets('unknown codes and a refused camera show a message', (tester) async {
    final scanner = _Scanner()..result = 'WIFI:S:home;;';
    final container = await containerWith(tester, scanner: scanner);
    await tester.pumpWidget(app(const LoginPage(), container));
    await tester.tap(find.text(l.qrScan));
    await tester.pumpAndSettle();
    expect(find.text(l.qrUnknown), findsOneWidget);

    scanner.error = QrScanError.denied;
    await tester.tap(find.text(l.qrScan));
    await tester.pumpAndSettle();
    expect(find.text(l.qrCameraDenied), findsOneWidget);
  });
}
