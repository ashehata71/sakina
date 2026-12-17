import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/motion.dart';
import 'adhkar/adhkar_empty.dart';
import 'adhkar/adhkar_reader.dart';
import 'salawat/salawat_settings.dart';
import 'tasbeeh/tasbeeh_history.dart';
import 'tasbeeh/tasbeeh_screen.dart';

/// Fade-through page route: enter slow and soft, exit fast and quiet.
Route<T> sakinaRoute<T>(WidgetBuilder builder) {
  return PageRouteBuilder<T>(
    transitionDuration: Motion.medium4,
    reverseTransitionDuration: Motion.medium2,
    pageBuilder: (context, _, _) => builder(context),
    transitionsBuilder: (context, anim, _, child) {
      if (Motion.reducedOf(context)) return FadeTransition(opacity: anim, child: child);
      final curved = CurvedAnimation(parent: anim, curve: Motion.decelerate, reverseCurve: Motion.accelerate);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(scale: Tween(begin: .96, end: 1.0).animate(curved), child: child),
      );
    },
  );
}

void openAdhkar(BuildContext context, AdhkarSession session) {
  final app = AppScope.read(context);
  final notYet = session == AdhkarSession.evening && !app.isEveningNow;
  Navigator.of(context).push(sakinaRoute(
    (_) => notYet ? const AdhkarEveningNotYet() : AdhkarReader(session: session),
  ));
}

void openTasbeeh(BuildContext context) => Navigator.of(context).push(sakinaRoute((_) => const TasbeehScreen()));

void openTasbeehHistory(BuildContext context) =>
    Navigator.of(context).push(sakinaRoute((_) => const TasbeehHistoryScreen()));

void openSalawat(BuildContext context) => Navigator.of(context).push(sakinaRoute((_) => const SalawatSettingsScreen()));
