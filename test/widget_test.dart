import 'package:flutter_test/flutter_test.dart';

import 'package:sakina/app.dart';
import 'package:sakina/state/app_state.dart';

void main() {
  testWidgets('onboarding leads to home', (tester) async {
    final state = AppState(clock: () => DateTime(2026, 12, 18, 10, 6));
    await tester.pumpWidget(SakinaApp(state: state));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('ابدأ'), findsOneWidget);

    state.finishOnboarding();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('ورد اليوم'), findsOneWidget);
    expect(find.text('أذكار الصباح'), findsOneWidget);
  });

  testWidgets('next reminder card follows the clock and the settings', (tester) async {
    var clock = DateTime(2026, 12, 18, 10, 6); // Friday
    final state = AppState(clock: () => clock)
      ..languageCode = 'en'
      ..onboarded = true
      ..salawatConfigured = true
      ..salawatEnabled = true;
    await tester.pumpWidget(SakinaApp(state: state));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('10:30'), findsOneWidget);
    expect(find.text('In 24 min'), findsOneWidget);

    // A minute passes: the countdown moves on its own.
    clock = DateTime(2026, 12, 18, 10, 7);
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('In 23 min'), findsOneWidget);

    // The slot passes: the card moves to the following one.
    clock = DateTime(2026, 12, 18, 10, 31);
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('11:00'), findsOneWidget);
    expect(find.text('In 29 min'), findsOneWidget);

    // Changing the active hours updates the card straight away.
    state.setActiveHours(8 * 60 + 15, 22 * 60);
    await tester.pump();
    expect(find.text('10:45'), findsOneWidget);
    expect(find.text('In 14 min'), findsOneWidget);
  });
}
