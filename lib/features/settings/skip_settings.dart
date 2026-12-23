import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/server_config.dart';
import '../../data/models/tag.dart';

/// Which marked parts the player offers to skip (19.4).
class SkipSettings {
  const SkipSettings({this.tags = const [], this.automatic = false});

  /// Markers with one of these tags can be skipped.
  final List<Tag> tags;

  /// Skip them without asking; off unless the user turns it on.
  final bool automatic;

  Set<String> get tagIds => {for (final t in tags) t.id};

  SkipSettings copyWith({List<Tag>? tags, bool? automatic}) =>
      SkipSettings(tags: tags ?? this.tags, automatic: automatic ?? this.automatic);

  Map<String, dynamic> toJson() => {
        'tags': [for (final t in tags) {'id': t.id, 'name': t.name}],
        'automatic': automatic,
      };

  factory SkipSettings.fromJson(Map<String, dynamic> json) {
    final tags = json['tags'];
    return SkipSettings(
      tags: [
        if (tags is List)
          for (final t in tags)
            if (t is Map && t['id'] is String) Tag(id: t['id'] as String, name: t['name'] as String? ?? ''),
      ],
      automatic: json['automatic'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SkipSettings && other.automatic == automatic && setEquals(other.tagIds, tagIds);

  @override
  int get hashCode => Object.hash(automatic, Object.hashAllUnordered(tagIds));
}

/// Stored per server, as tag ids belong to one server.
class SkipSettingsNotifier extends Notifier<SkipSettings> {
  static const _key = 'skip_settings';

  String? get _serverKey {
    final server = ref.read(activeServerIdProvider);
    return server == null ? null : '$_key:$server';
  }

  @override
  SkipSettings build() {
    try {
      final prefs = ref.watch(sharedPreferencesProvider);
      ref.watch(activeServerIdProvider);
      final key = _serverKey;
      final raw = key == null ? null : prefs.getString(key);
      return raw == null ? const SkipSettings() : SkipSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Unreadable, or a test of a single widget without preferences.
      return const SkipSettings();
    }
  }

  Future<void> set(SkipSettings settings) async {
    state = settings;
    final key = _serverKey;
    if (key != null) await ref.read(sharedPreferencesProvider).setString(key, jsonEncode(settings.toJson()));
  }
}

final skipSettingsProvider = NotifierProvider<SkipSettingsNotifier, SkipSettings>(SkipSettingsNotifier.new);
