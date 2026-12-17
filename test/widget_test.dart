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
}
