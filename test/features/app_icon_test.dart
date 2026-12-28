import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stash_app_mobile/core/config/server_config.dart';
import 'package:stash_app_mobile/features/quick_actions/quick_action_service.dart';
import 'package:stash_app_mobile/features/security/app_icon.dart';

/// Records what happens to the quick actions, in [log] with the icon switch.
class _FakeActions implements QuickActionService {
  _FakeActions(this.log);

  final List<String> log;

  @override
  void listen(void Function(String type) onAction) {}

  @override
  Future<void> set(List<QuickActionEntry> entries) async => log.add('set');

  @override
  Future<void> clear() async => log.add('clear');

  @override
  Future<void> restore() async => log.add('restore');
}

class FakeSwitcher implements AppIconSwitcher {
  final log = <String>[];
  final applied = <AppIconChoice>[];
  bool fail = false;

  @override
  Future<void> apply(AppIconChoice choice) async {
    if (fail) throw PlatformException(code: 'failed', message: 'not allowed');
    applied.add(choice);
    log.add('icon ${choice.name}');
  }
}

void main() {
  late SharedPreferences prefs;
  late FakeSwitcher switcher;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    switcher = FakeSwitcher();
    container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appIconSwitcherProvider.overrideWithValue(switcher),
      quickActionServiceProvider.overrideWithValue(_FakeActions(switcher.log)),
    ]);
  });
  tearDown(() => container.dispose());

  test('defaults to the regular icon', () {
    expect(container.read(appIconProvider), AppIconChoice.stash);
  });

  test('switching applies natively and is remembered', () async {
    await container.read(appIconProvider.notifier).set(AppIconChoice.notes);
    expect(switcher.applied, [AppIconChoice.notes]);
    expect(container.read(appIconProvider), AppIconChoice.notes);
    expect(prefs.getString('app_icon'), 'notes');

    // Choosing the current icon again does nothing.
    await container.read(appIconProvider.notifier).set(AppIconChoice.notes);
    expect(switcher.applied, hasLength(1));
  });

  test('a refused switch keeps the old icon', () async {
    switcher.fail = true;
    await expectLater(
      container.read(appIconProvider.notifier).set(AppIconChoice.calculator),
      throwsA(isA<PlatformException>()),
    );
    expect(container.read(appIconProvider), AppIconChoice.stash);
    expect(prefs.getString('app_icon'), isNull);
  });

  test('the quick actions are removed before the app is disguised', () async {
    await container.read(appIconProvider.notifier).set(AppIconChoice.notes);
    expect(switcher.log, ['clear', 'icon notes']);

    switcher.log.clear();
    await container.read(appIconProvider.notifier).set(AppIconChoice.stash);
    expect(switcher.log, ['icon stash'], reason: 'the app puts them back itself');
  });

  test('a refused disguise puts the quick actions back', () async {
    switcher.fail = true;
    await expectLater(
      container.read(appIconProvider.notifier).set(AppIconChoice.notes),
      throwsA(isA<PlatformException>()),
    );
    expect(switcher.log, ['clear', 'restore']);
  });

  test('platform names match the native configuration', () {
    expect(AppIconChoice.values.map((c) => c.androidAlias), ['DefaultIcon', 'NotesIcon', 'CalculatorIcon']);
    expect(AppIconChoice.stash.iosIconName, isNull, reason: 'nil restores the regular icon on iOS');
    expect(AppIconChoice.notes.iosIconName, 'AppIcon-Notes');
  });
}
