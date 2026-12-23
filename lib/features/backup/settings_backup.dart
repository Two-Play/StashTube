import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/server_config.dart';
import '../shorts/shorts_settings.dart';
import '../settings/skip_settings.dart';

/// The settings backup (19.5): the app's settings and the "Watch later"
/// lists as a JSON file.
///
/// Only the keys in [backupSettings] are read or written. Secrets (API keys,
/// passwords, cookies, the PIN), the app lock, the app icon, the search
/// history and what the app remembers on its own (tips seen, last visit)
/// are not among them, so nothing else can get into a file or in from one.
const backupFormat = 'stashtube-backup';
const backupVersion = 1;

/// A larger file is no backup of this app.
const maxBackupBytes = 1024 * 1024;

/// The type a stored setting has in SharedPreferences.
enum BackupType { boolean, integer, text, textList }

/// The stored settings that go into a backup, with their types. A value of
/// null stands for the default (nothing stored).
const backupSettings = <String, BackupType>{
  'theme_mode': BackupType.text,
  'accent_color': BackupType.integer,
  'locale': BackupType.text,
  'haptics': BackupType.text,
  'paging_mode': BackupType.text,
  'nav_bar_order': BackupType.textList,
  'nav_bar_hidden': BackupType.textList,
  'library_section': BackupType.text,
  'scroll_to_top_button': BackupType.boolean,
  'scene_card_channel': BackupType.text,
  'scene_card_plays': BackupType.boolean,
  'scene_card_rating': BackupType.boolean,
  'thumbnail_fit': BackupType.text,
  'animated_previews': BackupType.boolean,
  'feed_previews': BackupType.boolean,
  'marker_previews': BackupType.boolean,
  'feed_preview_delay_ms': BackupType.integer,
  'previews_wifi_only': BackupType.boolean,
  'preview_source': BackupType.text,
  'preferred_stream': BackupType.text,
  'caption_language': BackupType.text,
  'auto_pip': BackupType.boolean,
  'background_playback': BackupType.boolean,
  'lock_screen_controls': BackupType.boolean,
  'buffer_fully': BackupType.boolean,
  'seek_double_tap': BackupType.boolean,
  'seek_step_seconds': BackupType.integer,
  'seek_cumulative': BackupType.boolean,
  'shorts_mode': BackupType.text,
  'notifications_discreet': BackupType.boolean,
  'lock_hide_in_switcher': BackupType.boolean,
};

const _watchLaterKey = 'watch_later';
const _shortsKey = 'shorts_settings';
const _skipKey = 'skip_settings';

/// The address two devices can know a server by: without user info, which is
/// a secret, and normalized.
String backupAddress(String url) {
  final plain = ServerConfig.withoutUserInfo(url);
  return ServerConfig.normalizeUrl(plain) ?? plain;
}

/// The backup of what [prefs] holds for [servers].
String exportBackup(SharedPreferences prefs, List<ServerProfile> servers, {DateTime? now}) {
  final entries = <Map<String, Object?>>[];
  for (final server in servers) {
    final watchLater = prefs.getStringList('$_watchLaterKey:${server.id}');
    final shorts = _decodeShorts(prefs.getString('$_shortsKey:${server.id}'));
    final skip = _decodeSkip(prefs.getString('$_skipKey:${server.id}'));
    if ((watchLater == null || watchLater.isEmpty) && shorts == null && skip == null) continue;
    entries.add({
      'name': server.name,
      'url': backupAddress(server.baseUrl),
      'watchLater': watchLater ?? const <String>[],
      'shorts': ?shorts,
      'skip': ?skip,
    });
  }
  return const JsonEncoder.withIndent('  ').convert({
    'format': backupFormat,
    'version': backupVersion,
    'createdAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
    'settings': {for (final key in backupSettings.keys) key: prefs.get(key)},
    'servers': entries,
  });
}

/// The stored shorts settings in their own format, which drops anything that
/// format doesn't know; null when there are none or they can't be read.
Map<String, dynamic>? _decodeShorts(String? raw) {
  if (raw == null) return null;
  try {
    return ShortsSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>).toJson();
  } catch (_) {
    return null;
  }
}

/// The stored skip settings, like [_decodeShorts].
Map<String, dynamic>? _decodeSkip(String? raw) {
  if (raw == null) return null;
  try {
    return SkipSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>).toJson();
  } catch (_) {
    return null;
  }
}

/// Why a file can't be imported.
enum BackupError {
  /// Not a StashTube backup, or a damaged one.
  invalid,

  /// Made by a newer version of the app.
  newer,
}

class BackupException implements Exception {
  const BackupException(this.error);

  final BackupError error;
}

/// One server's part of a backup.
@immutable
class BackupServer {
  const BackupServer({required this.name, required this.url, required this.watchLater, this.shorts, this.skip});

  final String name;
  final String url;
  final List<String> watchLater;
  final Map<String, dynamic>? shorts;
  final Map<String, dynamic>? skip;
}

@immutable
class Backup {
  const Backup({required this.settings, required this.servers});

  /// Only keys of [backupSettings]; null means the default.
  final Map<String, Object?> settings;
  final List<BackupServer> servers;
}

/// Reads and checks a whole file before anything is written: a value of the
/// wrong type in SharedPreferences would break the app at every start.
/// Settings this version doesn't know are ignored.
Backup parseBackup(String content) {
  const invalid = BackupException(BackupError.invalid);
  if (content.length > maxBackupBytes) throw invalid;
  final Object? json;
  try {
    // A byte order mark, as some editors write, isn't JSON.
    json = jsonDecode(content.startsWith('\uFEFF') ? content.substring(1) : content);
  } on FormatException {
    throw invalid;
  }
  if (json is! Map<String, dynamic> || json['format'] != backupFormat) throw invalid;
  final version = json['version'];
  if (version is! int || version < 1) throw invalid;
  if (version > backupVersion) throw const BackupException(BackupError.newer);
  final settings = json['settings'];
  final servers = json['servers'];
  if (settings is! Map<String, dynamic> || servers is! List) throw invalid;

  final values = <String, Object?>{};
  for (final MapEntry(:key, :value) in settings.entries) {
    final type = backupSettings[key];
    if (type == null) continue;
    final Object? checked = switch (type) {
      _ when value == null => null,
      BackupType.boolean when value is bool => value,
      BackupType.integer when value is int => value,
      BackupType.text when value is String => value,
      BackupType.textList when value is List && value.every((v) => v is String) => List<String>.from(value),
      _ => throw invalid,
    };
    values[key] = checked;
  }

  return Backup(settings: values, servers: [
    for (final server in servers) _parseServer(server),
  ]);
}

BackupServer _parseServer(Object? json) {
  const invalid = BackupException(BackupError.invalid);
  if (json is! Map<String, dynamic>) throw invalid;
  final name = json['name'];
  final url = json['url'];
  final watchLater = json['watchLater'];
  final shorts = json['shorts'];
  if (name is! String || url is! String || watchLater is! List) throw invalid;
  if (!watchLater.every((id) => id is String && id.isNotEmpty)) throw invalid;
  Map<String, dynamic>? checkedShorts;
  if (shorts != null) {
    if (shorts is! Map<String, dynamic>) throw invalid;
    try {
      checkedShorts = ShortsSettings.fromJson(shorts).toJson();
    } catch (_) {
      throw invalid;
    }
  }
  final skip = json['skip'];
  Map<String, dynamic>? checkedSkip;
  if (skip != null) {
    if (skip is! Map<String, dynamic>) throw invalid;
    try {
      checkedSkip = SkipSettings.fromJson(skip).toJson();
    } catch (_) {
      throw invalid;
    }
  }
  return BackupServer(
    name: name,
    url: backupAddress(url),
    watchLater: List<String>.from(watchLater),
    shorts: checkedShorts,
    skip: checkedSkip,
  );
}

/// A setting an import changes; [value] null puts it back to the default.
@immutable
class SettingChange {
  const SettingChange(this.key, this.value);

  final String key;
  final Object? value;
}

/// What an import changes on a saved server.
@immutable
class ServerChange {
  const ServerChange({required this.server, required this.watchLater, this.added = 0, this.shorts, this.skip});

  final ServerProfile server;

  /// The list afterwards: the device's, with the file's new videos appended.
  final List<String> watchLater;

  /// How many videos are new in it.
  final int added;

  /// The new shorts settings, or null if they stay.
  final Map<String, dynamic>? shorts;

  /// The new skip settings, or null if they stay.
  final Map<String, dynamic>? skip;
}

/// What importing [Backup] would do on this device, to show before doing it.
@immutable
class ImportPlan {
  const ImportPlan({required this.settings, required this.servers, required this.unknownServers});

  final List<SettingChange> settings;
  final List<ServerChange> servers;

  /// Names of servers in the file that aren't saved here; their data is
  /// skipped.
  final List<String> unknownServers;

  bool get isEmpty => settings.isEmpty && servers.isEmpty;
}

ImportPlan planImport(Backup backup, SharedPreferences prefs, List<ServerProfile> servers) {
  final settings = [
    for (final MapEntry(:key, :value) in backup.settings.entries)
      if (!_same(prefs.get(key), value)) SettingChange(key, value),
  ];

  // By address, not name: scene and tag ids only mean something on the
  // server they come from.
  final lists = <String, List<String>>{};
  final added = <String, int>{};
  final shortsChanges = <String, Map<String, dynamic>>{};
  final skipChanges = <String, Map<String, dynamic>>{};
  final unknown = <String>[];
  for (final entry in backup.servers) {
    final matches = servers.where((s) => backupAddress(s.baseUrl) == entry.url).toList();
    if (matches.isEmpty) {
      unknown.add(entry.name);
      continue;
    }
    final id = matches.first.id;
    final list = lists[id] ?? prefs.getStringList('$_watchLaterKey:$id') ?? const [];
    final known = list.toSet();
    final fresh = [for (final scene in entry.watchLater) if (known.add(scene)) scene];
    lists[id] = [...list, ...fresh];
    added[id] = (added[id] ?? 0) + fresh.length;
    final shorts = entry.shorts;
    if (shorts != null && jsonEncode(shorts) != jsonEncode(_decodeShorts(prefs.getString('$_shortsKey:$id')))) {
      shortsChanges[id] = shorts;
    }
    final skip = entry.skip;
    if (skip != null && jsonEncode(skip) != jsonEncode(_decodeSkip(prefs.getString('$_skipKey:$id')))) {
      skipChanges[id] = skip;
    }
  }

  return ImportPlan(
    settings: settings,
    servers: [
      for (final server in servers)
        if ((added[server.id] ?? 0) > 0 || shortsChanges.containsKey(server.id) || skipChanges.containsKey(server.id))
          ServerChange(
            server: server,
            watchLater: lists[server.id]!,
            added: added[server.id]!,
            shorts: shortsChanges[server.id],
            skip: skipChanges[server.id],
          ),
    ],
    unknownServers: unknown,
  );
}

bool _same(Object? stored, Object? value) =>
    stored is List && value is List ? listEquals(stored.cast<Object?>(), value.cast<Object?>()) : stored == value;

/// Writes [plan]; the providers that read these values have to be rebuilt.
Future<void> applyImport(ImportPlan plan, SharedPreferences prefs) async {
  for (final SettingChange(:key, :value) in plan.settings) {
    switch (value) {
      case null:
        await prefs.remove(key);
      case final bool value:
        await prefs.setBool(key, value);
      case final int value:
        await prefs.setInt(key, value);
      case final String value:
        await prefs.setString(key, value);
      case final List<Object?> value:
        await prefs.setStringList(key, value.cast<String>());
    }
  }
  for (final change in plan.servers) {
    final id = change.server.id;
    if (change.added > 0) await prefs.setStringList('$_watchLaterKey:$id', change.watchLater);
    if (change.shorts case final shorts?) await prefs.setString('$_shortsKey:$id', jsonEncode(shorts));
    if (change.skip case final skip?) await prefs.setString('$_skipKey:$id', jsonEncode(skip));
  }
}
