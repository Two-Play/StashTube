import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/secret_store.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/core/config/theme.dart';
import 'package:stash_app_mobile/features/backup/backup_files.dart';
import 'package:stash_app_mobile/features/backup/backup_page.dart';
import 'package:stash_app_mobile/features/backup/settings_backup.dart';
import 'package:stash_app_mobile/features/library/watch_later.dart';
import 'package:stash_app_mobile/l10n/gen/app_localizations.dart';

class _Files implements BackupFiles {
  _Files(this.content);

  String? content;
  String? shared;
  String? sharedName;

  @override
  Future<void> share(String content, String name, Rect origin) async {
    shared = content;
    sharedName = name;
  }

  @override
  Future<String?> pick() async => content;
}

/// Server ids differ between devices: the same server, saved twice.
const _here = ServerProfile(id: 'here', name: 'Home', baseUrl: 'http://nas:9999');
const _there = ServerProfile(
  id: 'there',
  name: 'My NAS',
  baseUrl: 'http://proxy:secretproxy@nas:9999',
  apiKey: 'secretkey',
  username: 'me',
  password: 'secretpassword',
);

Future<SharedPreferences> _prefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

String _file({Object? settings, Object? servers, Object version = 1, String format = backupFormat}) => jsonEncode({
      'format': format,
      'version': version,
      'settings': settings ?? <String, Object?>{},
      'servers': servers ?? <Object?>[],
    });

void main() {
  test('an export holds the settings and lists, and no secret', () async {
    final prefs = await _prefs({
      'theme_mode': 'dark',
      'auto_pip': false,
      'watch_later:there': ['1', '2'],
      'shorts_settings:there': jsonEncode({'portraitOnly': false, 'unknown': 'secretleftover'}),
      // What must stay out, including what old versions stored.
      'api_key': 'secretlegacykey',
      'url': 'http://a:secretlegacy@nas',
      'lock_pin_salt': 'secretsalt',
      'lock_pin_hash': 'secrethash',
      'lock_enabled': true,
      'server_profiles': '[{"apiKey":"secretjson"}]',
      'search_history:there': ['secretsearch'],
      'app_icon': 'notes',
    });
    final content = exportBackup(prefs, const [_there]);

    expect(content, isNot(contains('secret')));
    expect(content, isNot(contains('lock_enabled')));
    expect(content, isNot(contains('app_icon')));
    final backup = parseBackup(content);
    expect(backup.settings['theme_mode'], 'dark');
    expect(backup.settings['auto_pip'], false);
    expect(backup.settings['accent_color'], isNull);
    expect(backup.servers.single.url, 'http://nas:9999');
    expect(backup.servers.single.watchLater, ['1', '2']);
    expect(backup.servers.single.shorts!['portraitOnly'], false);
  });

  test('an import maps lists by address, merges them and resets defaults', () async {
    final source = await _prefs({
      'theme_mode': 'light',
      'watch_later:there': ['2', '3'],
    });
    final content = exportBackup(source, const [_there]);
    final prefs = await _prefs({
      'accent_color': 7,
      'watch_later:here': ['1', '2'],
    });

    final plan = planImport(parseBackup(content), prefs, const [_here]);
    expect({for (final c in plan.settings) c.key: c.value}, {'theme_mode': 'light', 'accent_color': null});
    expect(plan.servers.single.added, 1);
    expect(plan.unknownServers, isEmpty);

    await applyImport(plan, prefs);
    expect(prefs.getString('theme_mode'), 'light');
    expect(prefs.containsKey('accent_color'), isFalse);
    expect(prefs.getStringList('watch_later:here'), ['1', '2', '3']);
    expect(planImport(parseBackup(content), prefs, const [_here]).isEmpty, isTrue);
  });

  test('the skip settings travel with their server', () async {
    final skip = jsonEncode({
      'tags': [
        {'id': '4', 'name': 'Intro'},
      ],
      'automatic': true,
    });
    final content = exportBackup(await _prefs({'skip_settings:there': skip}), const [_there]);
    final prefs = await _prefs({});

    final plan = planImport(parseBackup(content), prefs, const [_here]);
    expect(plan.servers.single.skip, isNotNull);
    await applyImport(plan, prefs);

    expect(jsonDecode(prefs.getString('skip_settings:here')!), jsonDecode(skip));
    expect(planImport(parseBackup(content), prefs, const [_here]).isEmpty, isTrue);
  });

  test('data of a server not saved here is skipped and named', () async {
    final content = _file(servers: [
      {'name': 'Elsewhere', 'url': 'http://other', 'watchLater': ['1']},
    ]);
    final plan = planImport(parseBackup(content), await _prefs({}), const [_here]);
    expect(plan.unknownServers, ['Elsewhere']);
    expect(plan.servers, isEmpty);
  });

  test('broken, foreign, wrongly typed and newer files are rejected', () {
    Matcher rejected(BackupError error) => throwsA(isA<BackupException>().having((e) => e.error, 'error', error));
    for (final content in [
      'not json',
      '[]',
      '{}',
      _file(format: 'something'),
      _file(settings: {'auto_pip': 'yes'}),
      _file(settings: {'accent_color': 1.5}),
      _file(settings: {'nav_bar_order': [1]}),
      _file(servers: ['x']),
      _file(servers: [
        {'name': 'a', 'url': 'http://a', 'watchLater': [1]},
      ]),
      _file(servers: [
        {'name': 'a', 'url': 'http://a', 'watchLater': <String>[], 'shorts': {'onlyTags': 'no'}},
      ]),
      ' ' * (maxBackupBytes + 1),
    ]) {
      expect(() => parseBackup(content), rejected(BackupError.invalid), reason: content.trim());
    }
    expect(() => parseBackup(_file(version: 2)), rejected(BackupError.newer));
    // Unknown settings, e.g. from a later app, are left alone.
    expect(parseBackup(_file(settings: {'future': 1, 'lock_enabled': true})).settings, isEmpty);
  });

  group('page', () {
    final l = lookupAppLocalizations(const Locale('en'));

    Future<(ProviderContainer, _Files)> pump(WidgetTester tester, String? content) async {
      final files = _Files(content);
      final container = (await tester.runAsync(() async {
        final prefs = await _prefs({
          'server_profiles': jsonEncode([_here.toJson()]),
          'active_server': 'here',
        });
        return ProviderContainer(overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
          backupFilesProvider.overrideWithValue(files),
        ]);
      }))!;
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BackupSettingsPage(),
        ),
      ));
      return (container, files);
    }

    final content = _file(settings: {
      'theme_mode': 'dark',
    }, servers: [
      {'name': 'Home', 'url': 'http://nas:9999', 'watchLater': ['5']},
    ]);

    testWidgets('import shows what changes and only applies it when confirmed', (tester) async {
      final (container, _) = await pump(tester, content);
      expect(container.read(themeModeProvider), ThemeMode.system);
      expect(container.read(watchLaterProvider), isEmpty);

      await tester.tap(find.text(l.backupImport));
      await tester.pumpAndSettle();
      expect(find.text(l.backupImportTitle), findsOneWidget);
      expect(find.textContaining(l.backupTheme), findsOneWidget);
      expect(find.textContaining(l.backupWatchLaterAdded(1)), findsOneWidget);
      await tester.tap(find.text(l.cancel));
      await tester.pumpAndSettle();
      expect(container.read(themeModeProvider), ThemeMode.system);

      await tester.tap(find.text(l.backupImport));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.backupApply));
      await tester.pumpAndSettle();
      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(container.read(watchLaterProvider), ['5']);
      expect(find.text(l.backupImported), findsOneWidget);
    });

    testWidgets('a broken file shows a message', (tester) async {
      await pump(tester, '{');
      await tester.tap(find.text(l.backupImport));
      await tester.pumpAndSettle();
      expect(find.text(l.backupInvalid), findsOneWidget);
    });

    testWidgets('export shares a dated file', (tester) async {
      final (_, files) = await pump(tester, null);
      await tester.tap(find.text(l.backupExport));
      await tester.pumpAndSettle();
      expect(files.sharedName, matches(r'^stashtube-backup-\d{4}-\d\d-\d\d\.json$'));
      expect(parseBackup(files.shared!).settings, isNotEmpty);
    });
  });
}
