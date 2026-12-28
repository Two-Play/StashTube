import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quick_actions/quick_actions.dart';

/// An entry of the app icon's long-press menu.
typedef QuickActionEntry = ({String type, String title, String icon});

/// The home screen's quick actions; replaced in tests.
abstract interface class QuickActionService {
  /// Calls [onAction] with the type of a picked action, also the one the app
  /// was started with.
  void listen(void Function(String type) onAction);

  /// Replaces the menu.
  Future<void> set(List<QuickActionEntry> entries);

  Future<void> clear();

  /// Puts back what [set] last showed, after a [clear] that shouldn't have
  /// been.
  Future<void> restore();
}

class PlatformQuickActionService implements QuickActionService {
  PlatformQuickActionService();

  final _plugin = const QuickActions();
  List<QuickActionEntry> _entries = const [];

  bool get _supported =>
      defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android;

  Future<void> _call(Future<void> Function() action) async {
    if (!_supported) return;
    try {
      await action();
    } on MissingPluginException {
      // Tests without the plugin.
    } on PlatformException catch (e) {
      // E.g. Android's limit of shortcut changes: the menu is a convenience.
      debugPrint('Quick actions failed: $e');
    }
  }

  @override
  void listen(void Function(String type) onAction) => unawaited(_call(() => _plugin.initialize(onAction)));

  @override
  Future<void> set(List<QuickActionEntry> entries) {
    _entries = entries;
    return _call(() => _plugin.setShortcutItems([
          for (final e in entries) ShortcutItem(type: e.type, localizedTitle: e.title, icon: e.icon),
        ]));
  }

  @override
  Future<void> clear() => _call(_plugin.clearShortcutItems);

  @override
  Future<void> restore() => _entries.isEmpty ? Future.value() : set(_entries);
}

final quickActionServiceProvider = Provider<QuickActionService>((ref) => PlatformQuickActionService());
