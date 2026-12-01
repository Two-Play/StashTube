import '../../core/api/documents/system.graphql.dart';
import '../../core/api/stash_schema.graphql.dart';
import 'json.dart';

/// Whether the server is set up and its database matches its version.
enum ServerState {
  /// Not set up yet (Stash's first-run wizard).
  setup,

  /// Updated to a version with a newer database schema: the database must
  /// be migrated before the server works again.
  needsMigration,
  ok,
}

/// The server's status (`systemStatus`).
class ServerStatus {
  const ServerStatus({required this.state, this.databaseSchema, this.appSchema});

  final ServerState state;

  /// The schema the database is at; null before setup.
  final int? databaseSchema;

  /// The schema this Stash version needs.
  final int? appSchema;

  factory ServerStatus.fromGraphql(Query$SystemStatus$systemStatus s) => ServerStatus(
    state: switch (s.status) {
      Enum$SystemStatusEnum.SETUP => ServerState.setup,
      Enum$SystemStatusEnum.NEEDS_MIGRATION => ServerState.needsMigration,
      _ => ServerState.ok,
    },
    databaseSchema: s.databaseSchema,
    appSchema: s.appSchema,
  );
}

/// The newest Stash release, as the server learns it from GitHub.
class StashRelease {
  const StashRelease({required this.version, this.releaseDate});

  /// E.g. "v0.31.1".
  final String version;
  final DateTime? releaseDate;

  factory StashRelease.fromGraphql(Query$LatestVersion$latestversion v) =>
      StashRelease(version: v.version, releaseDate: parseDate(v.release_date));

  /// The release's page on GitHub, with its notes. Not the server's `url`:
  /// that downloads the release's file for the server's platform.
  String get pageUrl => _parts(version) == null
      ? 'https://github.com/stashapp/stash/releases/latest'
      : 'https://github.com/stashapp/stash/releases/tag/${version.startsWith('v') ? version : 'v$version'}';

  /// Whether this release is newer than [current] (e.g. "v0.31.0" or
  /// "0.31.0-12-gabc"); false when either can't be read.
  bool isNewerThan(String? current) {
    final a = _parts(version), b = _parts(current);
    if (a == null || b == null) return false;
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i] > b[i];
    }
    return false;
  }

  static List<int>? _parts(String? version) {
    final match = RegExp(r'(\d+)\.(\d+)\.(\d+)').firstMatch(version ?? '');
    return match == null ? null : [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
  }
}

enum LogLevel { trace, debug, info, progress, warning, error }

/// One line of the server's log.
class ServerLogEntry {
  const ServerLogEntry({required this.time, required this.level, required this.message});

  final DateTime? time;
  final LogLevel level;
  final String message;

  factory ServerLogEntry.fromGraphql(Query$ServerLogs$logs e) => ServerLogEntry(
    time: parseDate(e.time)?.toLocal(),
    level: switch (e.level) {
      Enum$LogLevel.Trace => LogLevel.trace,
      Enum$LogLevel.Debug => LogLevel.debug,
      Enum$LogLevel.Progress => LogLevel.progress,
      Enum$LogLevel.Warning => LogLevel.warning,
      Enum$LogLevel.Error => LogLevel.error,
      _ => LogLevel.info,
    },
    message: e.message,
  );
}
