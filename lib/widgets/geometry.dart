import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// An n-point star centred on [c], first point straight up, optionally
/// rotated by [rotation] radians.
Path starPath(Offset c, double outer, double inner, {int points = 8, double rotation = 0}) {
  final p = Path();
  for (var k = 0; k < points * 2; k++) {
    final a = -math.pi / 2 + rotation + k * math.pi / points;
    final r = k.isEven ? outer : inner;
    final v = c + Offset(math.cos(a) * r, math.sin(a) * r);
    k == 0 ? p.moveTo(v.dx, v.dy) : p.lineTo(v.dx, v.dy);
  }
  return p..close();
}

/// Four-point sparkle used by the tasbeeh star burst.
Path sparklePath(Offset c, double r) => starPath(c, r, r * .32, points: 4);

/// Eight-point star tiling. Tile sizes from the design: dense 28, standard 44,
/// airy 64. Draw it at 15 to 30% opacity.
class StarPattern extends StatelessWidget {
  const StarPattern({super.key, this.tile = 44, this.color = const Color(0xFFF1D58A), this.opacity = .2});

  final double tile;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: Opacity(
          opacity: opacity,
          child: CustomPaint(painter: _StarPatternPainter(tile, color), size: Size.infinite),
        ),
      ),
    );
  }
}

class _StarPatternPainter extends CustomPainter {
  _StarPatternPainter(this.s, this.color);
  final double s;
  final Color color;

  static final _cache = <String, ui.Picture>{};

  ui.Picture _tile() {
    return _cache.putIfAbsent('$s-${color.toARGB32()}', () {
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec);
      final c = Offset(s / 2, s / 2);
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color;
      final fill = Paint()..color = color;
      canvas.drawPath(starPath(c, s * .4, s * .25), line);
      canvas.drawPath(starPath(c, s * .4, s * .25, rotation: math.pi / 8), line..color = color.withValues(alpha: .55));
      canvas.drawCircle(c, s * .07, fill);
      final d = s * .06;
      for (final o in [Offset.zero, Offset(s, 0), Offset(0, s), Offset(s, s)]) {
        canvas.drawPath(
          Path()
            ..moveTo(o.dx, o.dy - d)
            ..lineTo(o.dx + d, o.dy)
            ..lineTo(o.dx, o.dy + d)
            ..lineTo(o.dx - d, o.dy)
            ..close(),
          fill,
        );
      }
      return rec.endRecording();
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pic = _tile();
    canvas.clipRect(Offset.zero & size);
    for (var y = 0.0; y < size.height; y += s) {
      for (var x = 0.0; x < size.width; x += s) {
        canvas.save();
        canvas.translate(x, y);
        canvas.drawPicture(pic);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_StarPatternPainter old) => old.s != s || old.color != color;
}

/// A filled eight-point star (logo mark, ornaments, overlay bubble).
class StarMark extends StatelessWidget {
  const StarMark({super.key, this.size = 24, this.color = const Color(0xFFF1D58A), this.innerRatio = .6, this.points = 8});

  final double size;
  final Color color;
  final double innerRatio;
  final int points;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _FilledStar(color, innerRatio, points),
    );
  }
}

class _FilledStar extends CustomPainter {
  _FilledStar(this.color, this.ratio, this.points);
  final Color color;
  final double ratio;
  final int points;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2 * .98;
    canvas.drawPath(starPath(size.center(Offset.zero), r, r * ratio, points: points), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_FilledStar old) => old.color != color || old.ratio != ratio;
}

/// Gold hairline with a star in the middle.
class StarDivider extends StatelessWidget {
  const StarDivider({super.key, required this.line, required this.star, this.starSize = 16});
  final Color line;
  final Color star;
  final double starSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: line)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: StarMark(size: starSize, color: star),
        ),
        Expanded(child: Container(height: 1, color: line)),
      ],
    );
  }
}

/// Completion medallion. [progress] draws the strokes in (0 to 1).
class Medallion extends StatelessWidget {
  const Medallion({
    super.key,
    required this.size,
    required this.outer,
    required this.inner,
    this.progress = 1,
    this.showDashedRing = true,
  });

  final double size;
  final Color outer; // 16-point star, rotated star, dashed ring
  final Color inner; // 8-point star, circle, centre star
  final double progress;
  final bool showDashedRing;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MedallionPainter(outer, inner, progress, showDashedRing),
    );
  }
}

class _MedallionPainter extends CustomPainter {
  _MedallionPainter(this.outer, this.inner, this.progress, this.dashed);
  final Color outer, inner;
  final double progress;
  final bool dashed;

  Path _partial(Path p, double t) {
    if (t >= 1) return p;
    final out = Path();
    for (final m in p.computeMetrics()) {
      out.addPath(m.extractPath(0, m.length * t), Offset.zero);
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.width / 2;
    final c = Offset(h, h);
    final k = size.width / 176;
    final t = progress.clamp(0.0, 1.0);
    Paint stroke(Color col, double w, [double o = 1]) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * k
      ..strokeJoin = StrokeJoin.round
      ..color = col.withValues(alpha: col.a * o);

    if (dashed) {
      final ring = Path()..addOval(Rect.fromCircle(center: c, radius: h * .977));
      final dash = Path();
      for (final m in ring.computeMetrics()) {
        for (var d = 0.0; d < m.length * t; d += 8 * k) {
          dash.addPath(m.extractPath(d, d + 2 * k), Offset.zero);
        }
      }
      canvas.drawPath(dash, stroke(outer, 1.3, .8)..strokeCap = StrokeCap.round);
    }
    canvas.drawPath(_partial(starPath(c, h * .92, h * .74, points: 16), t), stroke(outer, 1.3));
    canvas.drawPath(_partial(starPath(c, h * .7, h * .44), t), stroke(inner, 1.69));
    canvas.drawPath(_partial(starPath(c, h * .7, h * .44, rotation: math.pi / 8), t), stroke(outer, 1.3, .7));
    canvas.drawPath(_partial(Path()..addOval(Rect.fromCircle(center: c, radius: h * .27)), t), stroke(inner, 1.3));
    final centre = Paint()..color = inner.withValues(alpha: inner.a * Curves.easeIn.transform(t));
    canvas.drawPath(starPath(c, h * .2, h * .1), centre);
  }

  @override
  bool shouldRepaint(_MedallionPainter old) =>
      old.progress != progress || old.outer != outer || old.inner != inner || old.dashed != dashed;
}

/// Circular progress ring, starting at the top and sweeping clockwise.
class RingPainter extends CustomPainter {
  RingPainter({required this.value, required this.track, required this.color, required this.stroke});

  final double value;
  final Color track;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (size.shortestSide - stroke) / 2;
    final c = size.center(Offset.zero);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawCircle(c, r, base);
    final v = value.clamp(0.0, 1.0);
    if (v <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      math.pi * 2 * v,
      false,
      base
        ..color = color
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(RingPainter old) =>
      old.value != value || old.color != color || old.track != track || old.stroke != stroke;
}

/// Check mark whose stroke draws from 0 to 100%.
class CheckPainter extends CustomPainter {
  CheckPainter({required this.progress, required this.color, this.strokeWidth = 2.8});
  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    final p = Path()
      ..moveTo(5 * k, 12.5 * k)
      ..lineTo(9.6 * k, 17.1 * k)
      ..lineTo(19 * k, 7.6 * k);
    final m = p.computeMetrics().first;
    canvas.drawPath(
      m.extractPath(0, m.length * progress.clamp(0.0, 1.0)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * k
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(CheckPainter old) => old.progress != progress || old.color != color;
}
