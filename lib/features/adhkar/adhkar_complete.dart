import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/motion.dart';
import '../../theme/theme.dart';
import '../../widgets/controls.dart';
import '../../widgets/geometry.dart';
import '../../widgets/sakina_icon.dart';
import '../navigation.dart';
import '../tasbeeh/tasbeeh_screen.dart';

/// "تقبّل الله منك": the medallion strokes draw in (1200 ms), then the title
/// and chips fade up 12 dp (400 ms, delayed 600 ms).
class AdhkarComplete extends StatefulWidget {
  const AdhkarComplete({super.key, required this.session});
  final AdhkarSession session;

  @override
  State<AdhkarComplete> createState() => _AdhkarCompleteState();
}

class _AdhkarCompleteState extends State<AdhkarComplete> with SingleTickerProviderStateMixin {
  // 0–1200 ms medallion, 600–1000 ms text.
  late final _c = AnimationController(vsync: this, duration: Motion.extraLong4);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reducedOf(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final app = AppScope.of(context);
    final total = app.adhkarFor(widget.session).length;
    final morning = widget.session == AdhkarSession.morning;
    final text = CurvedAnimation(parent: _c, curve: const Interval(.5, .833, curve: Motion.easeInOutCubic));
    Widget fadeUp(Widget child) => AnimatedBuilder(
          animation: text,
          builder: (_, c) => Opacity(
            opacity: text.value,
            child: Transform.translate(offset: Offset(0, 12 * (1 - text.value)), child: c),
          ),
          child: child,
        );

    return Theme(
      data: buildTheme(SakinaColors.dark),
      child: Scaffold(
        backgroundColor: const Color(0xFF0B5D56),
        body: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Brand.tealHeroEnd, Color(0xFF0B5D56), Brand.tealHeroStart],
                    stops: [0, .58, 1],
                  ),
                ),
              ),
            ),
            const Positioned.fill(child: StarPattern(tile: 44, opacity: .1)),
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  SizedBox(
                    width: 380,
                    height: 300,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 380,
                          height: 380,
                          decoration: BoxDecoration(shape: BoxShape.circle, gradient: Brand.halo(.38, stop: .66)),
                        ),
                        AnimatedBuilder(
                          animation: _c,
                          builder: (_, _) => Medallion(
                            size: 240,
                            outer: Brand.goldLeafLight,
                            inner: Colors.white,
                            progress: Motion.easeInOutCubic.transform(_c.value),
                          ),
                        ),
                      ],
                    ),
                  ),
                  fadeUp(Column(
                    children: [
                      Text(s.accepted, style: const TextStyle(fontFamily: Fonts.ruqaa, fontSize: 56, height: 1.4, color: Colors.white)),
                      const SizedBox(height: 6),
                      Text(s.finishedAdhkar(morning), style: const TextStyle(fontSize: 18, height: 28 / 18, color: Color(0xFFD5EDE8))),
                      const SizedBox(height: 14),
                      Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), borderRadius: BorderRadius.circular(18)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SakinaIcon(SIcon.check, size: 18, color: Brand.goldLeafLight, strokeWidth: 2),
                            const SizedBox(width: 8),
                            Text(s.adhkarCountChip(total, total), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white)),
                          ],
                        ),
                      ),
                    ],
                  )),
                  const Spacer(flex: 2),
                  if (morning)
                    fadeUp(Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0x8C062826),
                          borderRadius: BorderRadius.circular(Radii.md),
                          border: Border.all(color: Brand.goldLeafLight.withValues(alpha: .3)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .12)),
                              child: const Center(child: SakinaIcon(SIcon.moon, size: 22, color: Brand.goldLeafLight)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.eveningAfterAsr, style: const TextStyle(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w600, color: Colors.white)),
                                  Text(s.calmReminderAt(app.asrMinutes), style: const TextStyle(fontSize: 13, height: 20 / 13, color: Color(0xFFD5EDE8))),
                                ],
                              ),
                            ),
                            SakinaSwitch(value: app.remindAtAsr, onChanged: app.setRemindAtAsr),
                          ],
                        ),
                      ),
                    )),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 36),
                    child: Column(
                      children: [
                        SakinaButton(
                          label: s.backHome,
                          kind: ButtonKind.gold,
                          height: 56,
                          expand: true,
                          fontSize: 17,
                          onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                        ),
                        const SizedBox(height: 6),
                        SakinaButton(
                          label: s.startTasbeeh,
                          kind: ButtonKind.text,
                          foreground: Brand.goldLeafLight,
                          height: 44,
                          fontSize: 15,
                          onPressed: () => Navigator.of(context).pushReplacement(sakinaRoute((_) => const TasbeehScreen())),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
