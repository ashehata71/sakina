import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'services/reminder_scheduler.dart';
import 'state/app_state.dart';
import 'state/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final scheduler = ReminderScheduler();
  final (store, _) = await (SettingsStore.open(), scheduler.init()).wait;
  final state = AppState(store: store, scheduler: scheduler)..load();
  runApp(SakinaApp(state: state));
  // Not awaited: the first frame shouldn't wait on scheduling.
  state.syncReminders();
}
