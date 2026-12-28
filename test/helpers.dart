import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/features/library/library_menu_tip.dart';
import 'package:stash_app_mobile/features/security/app_lock.dart';
import 'package:stash_app_mobile/features/settings/scene_card_config.dart';
import 'package:stash_app_mobile/features/whats_new/whats_new.dart';

/// A server in use, for tests that don't care which one: per-server state
/// (watch later, caches) and the lists depend on it. Scene cards get the
/// default card settings, so these tests don't need SharedPreferences.
final List<Override> testServer = [
  ...testServerOnly,
  sceneCardConfigProvider.overrideWith(_DefaultCardConfig.new),
];

/// [testServer] with the one-time tips as for a new user.
final List<Override> testServerShowingTips = [
  ...testServerWithTips,
  sceneCardConfigProvider.overrideWith(_DefaultCardConfig.new),
];

/// [testServer] without the card settings, for tests that set their own.
final List<Override> testServerOnly = [
  ...testServerWithTips,
  // Nor the library's one-time tip, which would cover the page.
  libraryMenuTipSeenProvider.overrideWith(_TipSeen.new),
];

/// [testServerOnly] with the one-time tips as for a new user (from
/// SharedPreferences), for the tests of those tips.
final List<Override> testServerWithTips = [
  activeServerIdProvider.overrideWithValue('test-server'),
  serverConfigProvider.overrideWithValue(const ServerConfig(baseUrl: 'http://test')),
  // Not locked: the lock state would otherwise need SharedPreferences.
  appLockedProvider.overrideWith(_Unlocked.new),
  // Nothing new to announce: the shell would show "What's new" first.
  whatsNewSeenProvider.overrideWith(_AllSeen.new),
];

class _TipSeen extends LibraryMenuTipSeenNotifier {
  @override
  bool build() => true;
}

class _AllSeen extends WhatsNewSeenNotifier {
  @override
  int? build() => 1 << 30;
}

class _Unlocked extends AppLockStateNotifier {
  @override
  bool build() => false;
}

class _DefaultCardConfig extends SceneCardConfigNotifier {
  @override
  SceneCardConfig build() => const SceneCardConfig();
}
