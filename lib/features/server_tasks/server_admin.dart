import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/haptics.dart';
import '../../core/config/theme.dart';
import '../../core/utils/external_links.dart';
import '../../core/utils/format.dart';
import '../../data/models/server_info.dart';
import '../../data/models/server_task.dart';
import '../../data/providers.dart';
import '../../data/repositories/stash_repository.dart';
import '../../l10n/l10n.dart';
import '../../widgets/connection_banner.dart';
import '../../widgets/status_views.dart';

/// Whether the server is set up and its database is current; null when it
/// can't be told (the connection banner covers an unreachable server).
final serverStatusProvider = FutureProvider.autoDispose<ServerStatus?>(
  (ref) => ref.watch(stashRepositoryProvider).systemStatusQuietly(),
);

/// The newest Stash release (null when the server can't tell).
final latestReleaseProvider = FutureProvider.autoDispose<StashRelease?>(
  (ref) => ref.watch(stashRepositoryProvider).latestRelease(),
);

final serverLogsProvider = FutureProvider.autoDispose<List<ServerLogEntry>>(
  (ref) => ref.watch(stashRepositoryProvider).serverLogs(),
);

/// Asks, then migrates the database after a Stash update: Stash backs it up
/// first, then migrates it, while a dialog waits until the server reports
/// it is ready again; then the lists reload.
Future<void> migrateDatabaseAsked(BuildContext context, WidgetRef ref, ServerStatus status) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final ok = await showDialog<bool>(
    context: context,
    useRootNavigator: true,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.upgrade),
      title: Text(l.migrateTitle),
      content: Text(
        status.databaseSchema != null && status.appSchema != null
            ? l.migrateMessageSchemas(status.databaseSchema!, status.appSchema!)
            : l.migrateMessage,
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l.migrateAction)),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  final repo = ref.read(stashRepositoryProvider);
  final String jobId;
  try {
    jobId = await repo.migrateDatabase();
  } catch (e) {
    Haptics.error();
    messenger?.showSnackBar(SnackBar(content: Text(l.migrateFailed(errorText(l, e)))));
    return;
  }
  if (!context.mounted) return;
  final done = await showDialog<Object?>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (_) => _MigrationProgress(repo: repo, jobId: jobId),
  );
  if (!context.mounted) return;
  ref.invalidate(serverStatusProvider);
  if (done == _leftRunning) {
    messenger?.showSnackBar(SnackBar(content: Text(l.migrateLeft)));
  } else if (done == true) {
    Haptics.medium();
    reloadLists(ref);
    messenger?.showSnackBar(SnackBar(content: Text(l.migrateDone)));
  } else {
    Haptics.error();
    messenger?.showSnackBar(SnackBar(content: Text(l.migrateFailed(done == null ? '' : errorText(l, done)))));
  }
}

/// [_MigrationProgress] was closed by the user; the migration may go on.
const _leftRunning = 'left running';

/// Waits for the migration: polls the server's status until it is ready
/// (pops true), or the server reports an error or the job failed (pops the
/// error). After [exitAfter] it can be closed (pops [_leftRunning]): the
/// server may never come back.
class _MigrationProgress extends StatefulWidget {
  const _MigrationProgress({required this.repo, required this.jobId});

  final StashRepository repo;
  final String jobId;

  static const exitAfter = Duration(seconds: 20);

  @override
  State<_MigrationProgress> createState() => _MigrationProgressState();
}

class _MigrationProgressState extends State<_MigrationProgress> {
  Timer? _timer;
  Timer? _exitTimer;
  bool _checking = false;
  bool _canLeave = false;

  /// Polls in a row that found the job over but the database not migrated.
  int _ended = 0;

  @override
  void initState() {
    super.initState();
    _exitTimer = Timer(_MigrationProgress.exitAfter, () => setState(() => _canLeave = true));
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _exitTimer?.cancel();
    super.dispose();
  }

  /// Closes the dialog, once: a poll may still be under way.
  void _close(Object result) {
    if (!mounted || !(ModalRoute.of(context)?.isActive ?? false)) return;
    _timer?.cancel();
    Navigator.pop(context, result);
  }

  Future<void> _check() async {
    if (_checking) return;
    _checking = true;
    try {
      // The job first: a status read after it ended is final.
      final job = (await widget.repo.jobQueue()).where((j) => j.id == widget.jobId).firstOrNull;
      final status = await widget.repo.systemStatus();
      if (status.state == ServerState.ok) return _close(true);
      final running = job != null && (job.isActive || job.state == JobState.stopping);
      // Twice, as Stash may list a job only a moment after starting it.
      _ended = running ? 0 : _ended + 1;
      if (job?.state == JobState.failed || _ended >= 2) {
        _close(StashApiException(job?.error ?? 'The database still needs migrating; see the server log.'));
      }
    } on StashApiException catch (e) {
      // Busy migrating, the server may not answer for a moment.
      if (!e.isNetworkError) _close(e);
    } finally {
      _checking = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(l.migrateRunning),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LinearProgressIndicator(),
            const SizedBox(height: AppSpacing.l),
            Text(_canLeave ? '${l.migrateRunningHint}\n\n${l.migrateLeaveHint}' : l.migrateRunningHint),
          ],
        ),
        actions: [
          if (_canLeave) TextButton(onPressed: () => _close(_leftRunning), child: Text(l.close)),
        ],
      ),
    );
  }
}

/// A banner over the app while the server's database needs migrating
/// (after a Stash update nothing else works until then), with the button
/// that does it.
class MigrationBanner extends ConsumerWidget {
  const MigrationBanner({super.key, required this.status});

  final ServerStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return StatusBanner(
      icon: Icons.upgrade,
      title: l.migrateBannerTitle,
      body: l.migrateBannerBody,
      liveRegion: true,
      actions: [
        FilledButton.tonal(
          onPressed: () => migrateDatabaseAsked(context, ref, status),
          child: Text(l.migrateAction),
        ),
      ],
    );
  }
}

/// The server's section of the tasks page: version and updates, the
/// database (migrate, back up, optimize) and the log.
class ServerAdminTiles extends ConsumerWidget {
  const ServerAdminTiles({super.key, required this.startJob});

  /// Starts a job and reports it like the other tasks.
  final Future<void> Function(String name, Future<String> Function(StashRepository repo) task) startJob;

  Future<void> _backup(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await _confirm(context, l.backupDatabase, l.backupDatabaseConfirm, l.backupAction);
    if (!ok) return;
    try {
      await ref.read(stashRepositoryProvider).backupDatabase();
      Haptics.medium();
      messenger.showSnackBar(SnackBar(content: Text(l.backupDone)));
    } catch (e) {
      Haptics.error();
      messenger.showSnackBar(SnackBar(content: Text(errorText(l, e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final version = ref.watch(serverVersionProvider).value;
    final release = ref.watch(latestReleaseProvider).value;
    final status = ref.watch(serverStatusProvider).value;
    final update = release != null && release.isNewerThan(version);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        ListTile(
          leading: Icon(update ? Icons.system_update_outlined : Icons.dns_outlined, color: update ? scheme.primary : null),
          title: Text(version == null ? l.serverVersionUnknown : l.serverVersionLabel(version)),
          subtitle: Text(switch (release) {
            null => l.updateUnknown,
            _ when update => l.updateAvailable(release.version),
            _ => l.updateNone,
          }),
          trailing: update ? const Icon(Icons.open_in_new) : null,
          onTap: update ? () => openExternalUrl(context, release.pageUrl) : null,
        ),
        if (status?.state == ServerState.needsMigration)
          ListTile(
            leading: Icon(Icons.upgrade, color: scheme.error),
            title: Text(l.migrateBannerTitle),
            subtitle: Text(l.migrateBannerBody),
            trailing: FilledButton(
              onPressed: () => migrateDatabaseAsked(context, ref, status!),
              child: Text(l.migrateAction),
            ),
          )
        else
          ListTile(
            leading: const Icon(Icons.storage_outlined),
            title: Text(l.databaseLabel),
            subtitle: Text(status?.databaseSchema == null ? '\u2014' : l.databaseSchema(status!.databaseSchema!)),
          ),
        ListTile(
          leading: const Icon(Icons.backup_outlined),
          title: Text(l.backupDatabase),
          subtitle: Text(l.backupDatabaseSubtitle),
          onTap: () => _backup(context, ref),
        ),
        ListTile(
          leading: const Icon(Icons.speed_outlined),
          title: Text(l.optimiseDatabase),
          subtitle: Text(l.optimiseDatabaseSubtitle),
          onTap: () async {
            if (await _confirm(context, l.optimiseDatabase, l.optimiseDatabaseConfirm, l.startTask)) {
              await startJob(l.optimiseDatabase, (repo) => repo.optimiseDatabase());
            }
          },
        ),
        ListTile(
          leading: const Icon(Icons.receipt_long_outlined),
          title: Text(l.serverLog),
          subtitle: Text(l.serverLogSubtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ServerLogPage())),
        ),
      ],
    );
  }
}

Future<bool> _confirm(BuildContext context, String title, String body, String action) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
        ],
      ),
    ) ??
    false;

/// The server's recent log, newest first, filtered by level (warnings and
/// errors by default).
class ServerLogPage extends ConsumerStatefulWidget {
  const ServerLogPage({super.key});

  @override
  ConsumerState<ServerLogPage> createState() => _ServerLogPageState();
}

class _ServerLogPageState extends ConsumerState<ServerLogPage> {
  LogLevel _minimum = LogLevel.info;

  static const _levels = [LogLevel.debug, LogLevel.info, LogLevel.warning, LogLevel.error];

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final logs = ref.watch(serverLogsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.serverLog),
        actions: [
          IconButton(
            tooltip: l.refresh,
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(serverLogsProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.l, AppSpacing.s, AppSpacing.l, AppSpacing.s),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final level in _levels)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.s),
                      child: ChoiceChip(
                        label: Text(_levelLabel(l, level)),
                        selected: _minimum == level,
                        onSelected: withHaptic((_) => setState(() => _minimum = level)),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: switch (logs) {
              AsyncValue(:final value?) => _LogList(
                entries: [
                  for (final e in value)
                    if (e.level.index >= _minimum.index) e,
                ],
                onRefresh: () => ref.refresh(serverLogsProvider.future),
              ),
              AsyncValue(:final error?) => ErrorView(error: error, onRetry: () => ref.invalidate(serverLogsProvider)),
              _ => const LoadingView(),
            },
          ),
        ],
      ),
    );
  }
}

String _levelLabel(AppLocalizations l, LogLevel level) => switch (level) {
  LogLevel.trace || LogLevel.debug => l.logDebug,
  LogLevel.info || LogLevel.progress => l.logInfo,
  LogLevel.warning => l.logWarning,
  LogLevel.error => l.logError,
};

class _LogList extends StatelessWidget {
  const _LogList({required this.entries, required this.onRefresh});

  final List<ServerLogEntry> entries;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (entries.isEmpty) return EmptyView(icon: Icons.receipt_long_outlined, message: l.serverLogEmpty);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final e = entries[i];
          final color = switch (e.level) {
            LogLevel.error => scheme.error,
            LogLevel.warning => AppColors.of(context).rating,
            _ => scheme.onSurfaceVariant,
          };
          final time = e.time;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: AppSpacing.s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    _levelLabel(l, e.level),
                    if (time != null)
                      '${formatDate(time)} ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:${time.second.toString().padLeft(2, '0')}',
                  ].join(' \u00B7 '),
                  style: theme.textTheme.labelSmall?.copyWith(color: color),
                ),
                SelectableText(e.message, style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace')),
              ],
            ),
          );
        },
      ),
    );
  }
}
