import 'package:flutter/material.dart';

import '../../theme/motion.dart';

/// Prayer beads on a gold thread. Each tap slides the string one bead pitch
/// (56 dp) toward the start side. Beads past the centre on the start side are
/// gold, the rest teal; at the target every bead turns gold.
class BeadString extends StatelessWidget {
  const BeadString({super.key, required this.slide, required this.allGold});

  /// 0 → 1 per tap; drive with [Motion.beadSlide] over 280 ms.
  final Animation<double> slide;
  final bool allGold;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return RepaintBoundary(
      child: CustomPaint(
        size: const Size(double.infinity, 104),
        painter: _BeadPainter(slide: slide, startSign: rtl ? 1 : -1, allGold: allGold),
      ),
    );
  }
}

class _BeadPainter extends CustomPainter {
  _BeadPainter({required this.slide, required this.startSign, required this.allGold}) : super(repaint: slide);

  final Animation<double> slide;
  final double startSign;
  final bool allGold;

  static const pitch = 56.0;

  // Quadratic thread: M-10 30 Q mid 102 (w+10) 30 on a 390 × 104 frame.
  double _y(double x, double w) {
    final t = ((x + 10) / (w + 20)).clamp(-.5, 1.5);
    return (1 - t) * (1 - t) * 30 + 2 * (1 - t) * t * 102 + t * t * 30;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final mid = w / 2;
    final thread = Path()
      ..moveTo(-10, 30)
      ..quadraticBezierTo(mid, 102, w + 10, 30);
    canvas.drawPath(
      thread,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFE8C468).withValues(alpha: .6),
    );

    final t = slide.value;
    final shift = startSign * pitch * (t - 1); // from one pitch on the end side → 0
    final n = (w / pitch / 2).ceil() + 2;
    for (var i = -n; i <= n; i++) {
      final x = mid + i * pitch + shift;
      final isCentre = i == 0;
      final onStartSide = i * startSign > 0;
      final gold = allGold || onStartSide;
      final r = isCentre ? 24.0 : 17.0;
      final c = Offset(x, _y(x, w));
      if (isCentre) {
        canvas.drawCircle(
          c,
          38,
          Paint()
            ..shader = RadialGradient(colors: [
              const Color(0xFFE8C468).withValues(alpha: .55),
              const Color(0xFFE8C468).withValues(alpha: 0),
            ]).createShader(Rect.fromCircle(center: c, radius: 38)),
        );
      }
      final colors = allGold
          ? const [Color(0xFFFFF3C4), Color(0xFFE8C468), Color(0x8C08162B)]
          : gold
              ? const [Color(0xFFF6DE9B), Color(0xFFC9972B), Color(0x8C08162B)]
              : const [Color(0xFF7FE0D2), Color(0xFF1F7A78), Color(0x8C08162B)];
      final rect = Rect.fromCircle(center: c, radius: r);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-.3, -.4),
            radius: .75,
            colors: colors,
            stops: const [0, .55, 1],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_BeadPainter old) => old.allGold != allGold || old.startSign != startSign;
}
