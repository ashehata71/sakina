import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:sakina/state/app_state.dart';
import 'package:sakina/state/settings_store.dart';

void main() {
  setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

  test('salawat settings survive a restart', () async {
    final first = AppState(store: await SettingsStore.open());
    first
      ..setInterval(45)
      ..setActiveHours(6 * 60, 20 * 60)
      ..toggleDay(0)
      ..setSalawatVibration(false)
      ..setLanguage('en');
    await first.setSalawatEnabled(true);
    await first.flush();

    final second = AppState(store: await SettingsStore.open())..load();
    expect(second.salawatEnabled, isTrue);
    expect(second.salawatConfigured, isTrue);
    expect(second.notificationsGranted, isTrue);
    expect(second.intervalMinutes, 45);
    expect((second.activeStart, second.activeEnd), (6 * 60, 20 * 60));
    expect(second.days, {0, 1, 2, 3, 4, 5, 6});
    expect(second.salawatVibrationOn, isFalse);
    expect(second.languageCode, 'en');
  });
}
