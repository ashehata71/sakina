import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/controls.dart';
import '../../widgets/layout.dart';
import '../../widgets/sakina_icon.dart';
import '../navigation.dart';
import '../tasbeeh/tasbeeh_screen.dart';
import 'adhkar_reader.dart';

/// "Evening not due yet": the sun's path from Fajr to Asr, with a quiet
/// reminder toggle instead of a locked screen.
class AdhkarEveningNotYet extends StatelessWidget {
  const AdhkarEveningNotYet({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    final span = (app.asrMinutes - app.fajrMinutes).clamp(1, 24 * 60);
    final progress = ((app.minutesNow - app.fajrMinutes) / span).clamp(0.0, 1.0);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: c.isDark
                    ? c.headerWash
                    : const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFE9C4), Color(0xFFFFF3DC), Color(0xFFFFF8EC)],
                        stops: [0, .36, .7],
                      ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                SakinaAppBar(
                  title: s.eveningAdhkar,
                  leading: SakinaIconButton(icon: SIcon.close, tooltip: s.close, onPressed: () => Navigator.of(context).maybePop()),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    children: [
                      const SizedBox(height: 40),
                      Center(
                        child: CustomPaint(
                          size: const Size(320, 172),
                          painter: _SunPathPainter(progress: progress, colors: c),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        s.eveningNotYet,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 26, height: 36 / 26, fontWeight: FontWeight.w700, color: c.on),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.eveningNotYetBody(app.asrMinutes, app.minutesUntil(app.asrMinutes)),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, height: 26 / 16, color: c.onv),
                      ),
                      const SizedBox(height: 22),
                      SectionCard(
                        padding: const EdgeInsets.all(14),
                        radius: 24,
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: c.pric),
                              child: Center(child: SakinaIcon(SIcon.bell, size: 22, color: c.onPric)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.remindAtAsr, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.on)),
                                  Text(s.quietNotification, style: TextStyle(fontSize: 13, height: 20 / 13, color: c.onv)),
                                ],
                              ),
                            ),
                            SakinaSwitch(value: app.remindAtAsr, onChanged: app.setRemindAtAsr, label: s.remindAtAsr),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SakinaButton(
                        label: s.readMorningAgain,
                        kind: ButtonKind.tonal,
                        height: 52,
                        expand: true,
                        onPressed: () {
                          app.resetAdhkar(AdhkarSession.morning);
                          Navigator.of(context).pushReplacement(
                            sakinaRoute((_) => const AdhkarReader(session: AdhkarSession.morning)),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: SakinaButton(
                          label: s.startTasbeeh,
                          kind: ButtonKind.text,
                          height: 44,
                          fontSize: 15,
                          onPressed: () => Navigator.of(context).pushReplacement(sakinaRoute((_) => const TasbeehScreen())),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SunPathPainter extends CustomPainter {
  _SunPathPainter({required this.progress, required this.colors});
  final double progress;
  final SakinaColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final baseY = size.height - 20;
    final left = 12.0, right = size.width - 12;
    final cx = (left + right) / 2;
    final rx = (right - left) / 2;
    final ry = baseY - 12;
    Offset at(double t) {
      final a = math.pi + math.pi * t; // left → over the top → right
      return Offset(cx + rx * math.cos(a), baseY + ry * math.sin(a));
    }

    canvas.drawLine(Offset(0, baseY), Offset(size.width, baseY), Paint()
      ..color = colors.outv
      ..strokeWidth = 2);

    final done = Path()..moveTo(at(0).dx, at(0).dy);
    for (var t = 0.0; t <= progress; t += .01) {
      done.lineTo(at(t).dx, at(t).dy);
    }
    canvas.drawPath(done, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = colors.gold);

    final dash = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = colors.outv;
    for (var t = progress + .04; t < 1; t += .035) {
      canvas.drawCircle(at(t), 1.4, dash);
    }

    final sun = at(progress);
    final ray = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = colors.gold;
    for (var k = 0; k < 8; k++) {
      final a = k * math.pi / 4;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(sun + d * 25, sun + d * 31, ray);
    }
    canvas.drawCircle(sun, 17, Paint()..color = const Color(0xFFF8E3A8));
    canvas.drawCircle(sun, 17, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = colors.gold);

    final moon = Offset(right, baseY);
    canvas.drawCircle(moon, 14, Paint()..color = const Color(0xFF13264A));
    canvas.drawCircle(moon + const Offset(-3, 2), 8, Paint()..color = const Color(0xFFF1D58A));
    canvas.drawCircle(moon + const Offset(1, -1), 7.5, Paint()..color = const Color(0xFF13264A));
  }

  @override
  bool shouldRepaint(_SunPathPainter old) => old.progress != progress || old.colors != colors;
}
