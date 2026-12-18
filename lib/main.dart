import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'features/overlay/system_overlay_app.dart';
import 'services/prayer_times.dart';
import 'services/reminder_scheduler.dart';
import 'state/app_state.dart';
import 'state/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final scheduler = ReminderScheduler();
  final (store, _) = await (SettingsStore.open(), scheduler.init()).wait;
  final state = AppState(store: store, scheduler: scheduler, location: const LocationService())..load();
  runApp(SakinaApp(state: state));
  // Not awaited: the first frame shouldn't wait on scheduling or a location fix.
  state.syncReminders();
  state.refreshLocation();
}

/// Entry point of the Android "display over other apps" reminder, run in its
/// own engine by `SalawatOverlayWindow.kt`. It reads the saved settings but
/// never schedules or writes anything.
@pragma('vm:entry-point')
Future<void> salawatOverlayMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(store: await SettingsStore.open())..load();
  runApp(SystemOverlayApp(state: state));
}
