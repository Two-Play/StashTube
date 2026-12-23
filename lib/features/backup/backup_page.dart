import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/haptics.dart';
import '../../core/config/locale.dart';
import '../../core/config/server_config.dart';
import '../../core/config/theme.dart';
import '../../core/pagination/paging_mode.dart';
import '../../l10n/l10n.dart';
import '../../widgets/animated_previews.dart';
import '../../widgets/scroll_to_top.dart';
import '../library/library_page.dart';
import '../library/watch_later.dart';
import '../notifications/notifications.dart';
import '../pip/pip.dart';
import '../player/captions.dart';
import '../player/player_providers.dart';
import '../player/seek_settings.dart';
import '../security/app_lock.dart';
import '../settings/scene_card_config.dart';
import '../settings/settings_categories.dart';
import '../shell/nav_bar_config.dart';
import '../shorts/shorts_settings.dart';
import '../settings/skip_settings.dart';
import 'backup_files.dart';
import 'settings_backup.dart';

/// Settings -> Backup (19.5): export the settings and "Watch later" lists
/// to a file, and import one.
class BackupSettingsPage extends ConsumerStatefulWidget {
  const BackupSettingsPage({super.key});

  @override
  ConsumerState<BackupSettingsPage> createState() => _BackupSettingsPageState();
}

class _BackupSettingsPageState extends ConsumerState<BackupSettingsPage> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } on BackupException catch (e) {
      Haptics.error();
      messenger.showSnackBar(SnackBar(
        content: Text(e.error == BackupError.newer ? l.backupNewer : l.backupInvalid),
      ));
    } catch (e) {
      Haptics.error();
      messenger.showSnackBar(SnackBar(content: Text(l.backupFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export(BuildContext tile) => _run(() async {
        final box = tile.findRenderObject()! as RenderBox;
        final origin = box.localToGlobal(Offset.zero) & box.size;
        final now = DateTime.now();
        final content = exportBackup(
          ref.read(sharedPreferencesProvider),
          ref.read(serverProfilesProvider).profiles,
          now: now,
        );
        final date = '${now.year}-${'${now.month}'.padLeft(2, '0')}-${'${now.day}'.padLeft(2, '0')}';
        await ref.read(backupFilesProvider).share(content, 'stashtube-backup-$date.json', origin);
      });

  Future<void> _import() => _run(() async {
        final content = await ref.read(backupFilesProvider).pick();
        if (content == null || !mounted) return;
        final l = context.l10n;
        final messenger = ScaffoldMessenger.of(context);
        final prefs = ref.read(sharedPreferencesProvider);
        final plan = planImport(parseBackup(content), prefs, ref.read(serverProfilesProvider).profiles);
        if (plan.isEmpty && plan.unknownServers.isEmpty) {
          messenger.showSnackBar(SnackBar(content: Text(l.backupNothingToChange)));
          return;
        }
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (_) => ImportDialog(plan: plan),
        );
        if (confirmed != true || !mounted) return;
        await applyImport(plan, prefs);
        if (!mounted) return;
        _reload();
        Haptics.medium();
        messenger.showSnackBar(SnackBar(content: Text(l.backupImported)));
      });

  /// Rebuilds everything that reads an imported value.
  void _reload() {
    for (final provider in [
      themeModeProvider,
      accentColorProvider,
      appLocaleProvider,
      hapticLevelProvider,
      pagingModeProvider,
      navBarConfigProvider,
      libraryViewProvider,
      scrollToTopProvider,
      sceneCardConfigProvider,
      feedPreviewsProvider,
      markerPreviewsProvider,
      feedPreviewDelayProvider,
      previewsWifiOnlyProvider,
      previewSourceProvider,
      preferredStreamProvider,
      preferredCaptionProvider,
      playbackModesProvider,
      seekSettingsProvider,
      shortsModeProvider,
      shortsSettingsProvider,
      skipSettingsProvider,
      notificationSettingsProvider,
      appLockSettingsProvider,
      watchLaterProvider,
    ]) {
      ref.invalidate(provider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return SettingsSubPage(
      title: l.sectionBackup,
      children: [
        Builder(
          builder: (tile) => ListTile(
            leading: const Icon(Icons.ios_share),
            title: Text(l.backupExport),
            subtitle: Text(l.backupExportSubtitle),
            enabled: !_busy,
            onTap: () => _export(tile),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.file_open_outlined),
          title: Text(l.backupImport),
          subtitle: Text(l.backupImportSubtitle),
          enabled: !_busy,
          onTap: _import,
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            l.backupContents,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

/// What the import would change; true to go ahead.
class ImportDialog extends StatelessWidget {
  const ImportDialog({super.key, required this.plan});

  final ImportPlan plan;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);

    // One line per setting title: the bar's order and hidden tabs are one.
    final settings = <String, String?>{};
    for (final change in plan.settings) {
      settings[_settingTitle(l, change.key)] = switch (change.value) {
        null => l.backupDefault,
        true => l.backupOn,
        false => l.backupOff,
        _ => null,
      };
    }

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text(text, style: theme.textTheme.titleSmall),
        );

    return AlertDialog(
      title: Text(l.backupImportTitle),
      scrollable: true,
      content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (settings.isNotEmpty) ...[
              heading(l.backupSettingsChange(settings.length)),
              for (final MapEntry(:key, :value) in settings.entries)
                Text('\u2022 $key${value == null ? '' : ': $value'}'),
            ],
            for (final change in plan.servers) ...[
              heading(change.server.name),
              if (change.added > 0) Text('\u2022 ${l.backupWatchLaterAdded(change.added)}'),
              if (change.shorts != null) Text('\u2022 ${l.backupShortsSettings}'),
              if (change.skip != null) Text('\u2022 ${l.skipSettingsTitle}'),
            ],
            if (plan.unknownServers.isNotEmpty) ...[
              heading(l.backupSkipped),
              Text(l.backupUnknownServers(plan.unknownServers.join(', '))),
            ],
            if (plan.isEmpty) ...[
              const SizedBox(height: 12),
              Text(l.backupNothingToChange),
            ],
          ],
        ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        if (!plan.isEmpty) FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.backupApply)),
      ],
    );
  }
}

String _settingTitle(AppLocalizations l, String key) => switch (key) {
      'theme_mode' => l.backupTheme,
      'accent_color' => l.accentColor,
      'locale' => l.language,
      'haptics' => l.haptics,
      'paging_mode' => l.listPaging,
      'nav_bar_order' || 'nav_bar_hidden' => l.navBarTitle,
      'library_section' => l.backupLibraryView,
      'scroll_to_top_button' => l.scrollToTopSetting,
      'scene_card_channel' => l.cardChannel,
      'scene_card_plays' => l.cardShowPlays,
      'scene_card_rating' => l.cardShowRating,
      'thumbnail_fit' => l.thumbnailFit,
      'animated_previews' || 'feed_previews' => l.feedPreviews,
      'marker_previews' => l.markerPreviews,
      'feed_preview_delay_ms' => l.feedPreviewDelay,
      'previews_wifi_only' => l.previewsWifiOnly,
      'preview_source' => l.previewSource,
      'preferred_stream' => l.preferredQuality,
      'caption_language' => l.backupSubtitleLanguage,
      'auto_pip' => l.autoPip,
      'background_playback' => l.backgroundPlayback,
      'lock_screen_controls' => l.lockScreenControls,
      'buffer_fully' => l.bufferFully,
      'seek_double_tap' => l.doubleTapSeek,
      'seek_step_seconds' => l.seekStep,
      'seek_cumulative' => l.seekCumulative,
      'shorts_mode' => l.backupShortsMode,
      'notifications_discreet' => l.discreetNotifications,
      'lock_hide_in_switcher' => l.hideInSwitcher,
      _ => key,
    };
