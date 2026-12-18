import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sakina/features/overlay/salawat_overlay.dart';
import 'package:sakina/state/app_state.dart';

void main() {
  Future<List<Rect?>> pumpOverlay(WidgetTester tester, OverlayStyle style, {VoidCallback? onDone}) async {
    final regions = <Rect?>[];
    await tester.pumpWidget(AppScope(
      state: AppState(clock: () => DateTime(2026, 12, 18, 10, 6)),
      child: MaterialApp(
        home: SalawatOverlayView(style: style, onDone: onDone ?? () {}, onHitRegion: regions.add),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    return regions;
  }

  testWidgets('card reports its own region, not the whole screen', (tester) async {
    final regions = await pumpOverlay(tester, OverlayStyle.card);
    final screen = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
    final region = regions.last!;
    expect(region.bottom, screen.bottom);
    expect(region.height, lessThan(screen.height));
  });

  testWidgets('bubble uses the whole screen while open and shrinks once it rests', (tester) async {
    var done = false;
    final regions = await pumpOverlay(tester, OverlayStyle.bubble, onDone: () => done = true);
    expect(regions.last, isNull);

    // The card times out and folds back into the waiting bubble.
    await tester.pump(const Duration(seconds: 13));
    await tester.pump(const Duration(seconds: 1));
    final bubble = regions.last!;
    expect(bubble.width, lessThan(120));
    expect(bubble.height, lessThan(120));

    await tester.pump(const Duration(seconds: 7));
    await tester.pump(const Duration(seconds: 1));
    expect(done, isTrue);
  });

  test('display over other apps is Android only', () {
    expect(AppState().overlaySupported, isTrue);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      expect(AppState().overlaySupported, isFalse);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
