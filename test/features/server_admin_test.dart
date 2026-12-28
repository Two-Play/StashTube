import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stash_app_mobile/data/models/server_info.dart';
import 'package:stash_app_mobile/data/models/server_task.dart';
import 'package:stash_app_mobile/data/repositories/stash_repository.dart';
import 'package:stash_app_mobile/features/server_tasks/server_admin.dart';
import 'package:stash_app_mobile/widgets/connection_banner.dart';

import '../helpers.dart';

/// A server on v0.31.0 with v0.31.2 out; [status] is what it reports.
class _Repository implements StashRepository {
  ServerStatus status = const ServerStatus(state: ServerState.ok, databaseSchema: 75, appSchema: 75);
  int migrations = 0;

  /// Whether migrating is done at once.
  bool migrates = true;
  List<ServerJob> jobs = const [ServerJob(id: '1', state: JobState.running, description: 'Migrating')];
  StashApiException? statusError;
  int backups = 0;

  @override
  Future<String?> serverVersion() async => 'v0.31.0';

  @override
  Future<StashRelease?> latestRelease() async =>
      const StashRelease(version: 'v0.31.2');

  @override
  Future<ServerStatus?> systemStatusQuietly() async => status;

  @override
  Future<ServerStatus> systemStatus() async => statusError == null ? status : throw statusError!;

  @override
  Future<List<ServerJob>> jobQueue() async => jobs;

  @override
  Future<String> migrateDatabase() async {
    migrations++;
    if (migrates) status = const ServerStatus(state: ServerState.ok, databaseSchema: 76, appSchema: 76);
    return '1';
  }

  @override
  Future<void> backupDatabase() async => backups++;

  @override
  Future<String> optimiseDatabase() async => '2';

  @override
  Future<List<ServerLogEntry>> serverLogs() async => [
    ServerLogEntry(time: DateTime(2026, 11, 28, 12, 0, 5), level: LogLevel.error, message: 'Scan failed'),
    ServerLogEntry(time: DateTime(2026, 11, 28, 12), level: LogLevel.info, message: 'Scan started'),
    ServerLogEntry(time: DateTime(2026, 11, 28, 11), level: LogLevel.debug, message: 'Reading config'),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repository repo;
  final started = <String>[];

  Future<void> pump(WidgetTester tester, Widget child) async {
    repo = _Repository();
    started.clear();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [stashRepositoryProvider.overrideWithValue(repo), ...testServer],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: Scaffold(body: child)),
    ));
    await tester.pumpAndSettle();
  }

  /// Starts a migration that doesn't end by itself.
  Future<void> startMigration(WidgetTester tester) async {
    await pump(tester, const ConnectionBannerScope(child: Text('tab content')));
    repo
      ..migrates = false
      ..status = const ServerStatus(state: ServerState.needsMigration, databaseSchema: 75, appSchema: 76);
    ProviderScope.containerOf(tester.element(find.text('tab content'))).invalidate(serverStatusProvider);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Migrate'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Migrate').last);
    await tester.pump();
    expect(find.text('Migrating the database\u2026'), findsOneWidget);
  }

  Widget tiles() => ListView(
    children: [
      ServerAdminTiles(startJob: (name, task) async => started.add(name)),
    ],
  );

  testWidgets('shows the version with the newer release, the schema and the maintenance', (tester) async {
    await pump(tester, tiles());
    expect(find.text('Stash v0.31.0'), findsOneWidget);
    expect(find.text('Update available: v0.31.2'), findsOneWidget);
    expect(find.text('Schema version 75'), findsOneWidget);

    await tester.tap(find.text('Back up database'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Back up'));
    await tester.pumpAndSettle();
    expect(repo.backups, 1);
    expect(find.text('Database backed up'), findsOneWidget);

    await tester.tap(find.text('Optimize database'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Start'));
    await tester.pumpAndSettle();
    expect(started, ['Optimize database']);
  });

  testWidgets('the log filters by level, newest first', (tester) async {
    await pump(tester, tiles());
    await tester.tap(find.text('Server log'));
    await tester.pumpAndSettle();
    // Info and above by default.
    expect(find.text('Scan failed'), findsOneWidget);
    expect(find.text('Scan started'), findsOneWidget);
    expect(find.text('Reading config'), findsNothing);
    expect(tester.getTopLeft(find.text('Scan failed')).dy, lessThan(tester.getTopLeft(find.text('Scan started')).dy));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Error'));
    await tester.pumpAndSettle();
    expect(find.text('Scan started'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Debug'));
    await tester.pumpAndSettle();
    expect(find.text('Reading config'), findsOneWidget);
  });

  testWidgets('a database that needs migrating gets a banner that migrates it', (tester) async {
    await pump(tester, const ConnectionBannerScope(child: Text('tab content')));
    expect(find.text('The database needs migrating'), findsNothing);

    repo.status = const ServerStatus(state: ServerState.needsMigration, databaseSchema: 75, appSchema: 76);
    final container = ProviderScope.containerOf(tester.element(find.text('tab content')));
    container.invalidate(serverStatusProvider);
    await tester.pumpAndSettle();
    expect(find.text('The database needs migrating'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Migrate'));
    await tester.pumpAndSettle();
    expect(find.textContaining('from schema 75 to 76'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Migrate').last);
    await tester.pump();
    expect(repo.migrations, 1);
    // The dialog waits for the server to be ready again.
    expect(find.text('Migrating the database\u2026'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Database migrated'), findsOneWidget);
    expect(find.text('The database needs migrating'), findsNothing);
  });

  testWidgets('a failed migration is reported instead of waiting forever', (tester) async {
    await startMigration(tester);
    repo.jobs = [const ServerJob(id: '1', state: JobState.failed, description: 'Migrating', error: 'disk full')];
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Migrating the database\u2026'), findsNothing);
    expect(find.textContaining('disk full'), findsOneWidget);
  });

  testWidgets('the migration dialog can be closed when the server stays away', (tester) async {
    await startMigration(tester);
    repo.statusError = const StashApiException('gone', isNetworkError: true);
    await tester.pump(const Duration(seconds: 10));
    expect(find.widgetWithText(TextButton, 'Close'), findsNothing);
    await tester.pump(const Duration(seconds: 11));
    await tester.tap(find.widgetWithText(TextButton, 'Close'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Migrating the database\u2026'), findsNothing);
    expect(find.text('The migration may still be running on the server.'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  test('the quiet status check reports no error', () async {
    expect(await _Repository().systemStatusQuietly(), isNotNull);
  });
}
