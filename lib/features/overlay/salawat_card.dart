import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../l10n/strings.dart';
import '../../theme/colors.dart';
import '../../theme/motion.dart';
import '../../theme/theme.dart';
import '../../widgets/geometry.dart';
import '../../widgets/sakina_icon.dart';

const overlayCardGradient = LinearGradient(
  begin: Alignment(-.5, -1),
  end: Alignment(.5, 1),
  colors: [Brand.tealHeroStart, Brand.tealMid, Brand.tealHeroEnd],
  stops: [0, .55, 1],
);

/// The expanded reminder card: header, glowing salawat, snooze and count
/// buttons, and the auto-dismiss hairline. Purely presentational so the
/// settings preview can show the same card.
class SalawatCardContent extends StatelessWidget {
  const SalawatCardContent({
    super.key,
    required this.count,
    required this.remaining,
    required this.textIn,
    required this.countPop,
    this.onClose,
    this.onSnooze,
    this.onCount,
    this.fontSize = 30,
    this.showHandle = false,
    this.particles = true,
  });

  final int count;

  /// Hairline fraction, 1 → 0 over the countdown.
  final Animation<double> remaining;

  /// 0 → 1 drives the word-by-word glow-in.
  final Animation<double> textIn;

  /// Count chip scale, springs 1 → 1.12 → 1 on each tap.
  final Animation<double> countPop;
  final VoidCallback? onClose;
  final VoidCallback? onSnooze;
  final VoidCallback? onCount;
  final double fontSize;
  final bool showHandle;
  final bool particles;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final reduced = Motion.reducedOf(context);
    return Stack(
      children: [
        const Positioned.fill(child: StarPattern(tile: 44, opacity: .15)),
        if (particles && !reduced) const Positioned.fill(child: RisingSparks(count: 9)),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showHandle)
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 8),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: .35), borderRadius: BorderRadius.circular(2)),
                ),
              ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 0),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .12)),
                    child: const Center(child: StarMark(size: 18)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.prayOnProphet,
                      style: const TextStyle(fontSize: 13, height: 20 / 13, fontWeight: FontWeight.w600, color: Brand.goldLeafLight),
                    ),
                  ),
                  _RoundGhostButton(icon: SIcon.close, label: s.close, onTap: onClose),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 0),
              child: GlowInText(text: s.salawatText, progress: textIn, fontSize: fontSize),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
              child: Row(
                children: [
                  Expanded(child: _CountButton(label: s.iSentSalawat, count: s.n(count), pop: countPop, onTap: onCount)),
                  const SizedBox(width: 10),
                  _SnoozeButton(label: s.snoozeMinutes(10), onTap: onSnooze),
                ],
              ),
            ),
          ],
        ),
        Positioned(left: 0, right: 0, bottom: 0, child: CountdownHairline(remaining: remaining)),
      ],
    );
  }
}

class CountdownHairline extends StatelessWidget {
  const CountdownHairline({super.key, required this.remaining, this.height = 4});
  final Animation<double> remaining;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      color: Colors.white.withValues(alpha: .14),
      child: AnimatedBuilder(
        animation: remaining,
        builder: (_, _) => FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: remaining.value.clamp(0, 1),
          child: Container(
            decoration: const BoxDecoration(
              color: Brand.goldLeafLight,
              borderRadius: BorderRadiusDirectional.horizontal(end: Radius.circular(2)),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundGhostButton extends StatelessWidget {
  const _RoundGhostButton({required this.icon, required this.label, required this.onTap});
  final SIcon icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: SizedBox.square(
        dimension: 40,
        child: Material(
          color: Colors.white.withValues(alpha: .1),
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: Center(child: SakinaIcon(icon, size: 20, color: Colors.white, strokeWidth: 1.9))),
        ),
      ),
    );
  }
}

class _SnoozeButton extends StatelessWidget {
  const _SnoozeButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Material(
        color: Colors.white.withValues(alpha: .12),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SakinaIcon(SIcon.clock, size: 20, color: Colors.white),
                const SizedBox(width: 6),
                Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountButton extends StatelessWidget {
  const _CountButton({required this.label, required this.count, required this.pop, required this.onTap});
  final String label;
  final String count;
  final Animation<double> pop;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        gradient: Brand.goldLeafBright,
        shadows: [BoxShadow(color: Color(0x47000000), blurRadius: 16, offset: Offset(0, 6))],
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Brand.onGoldLeaf),
                ),
              ),
              const SizedBox(width: 10),
              AnimatedBuilder(
                animation: pop,
                builder: (_, child) {
                  final glow = ((pop.value - 1) / .12).clamp(0.0, 1.0);
                  return Transform.scale(
                    scale: pop.value,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 30),
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: const Color(0x293A2600),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [if (glow > 0) BoxShadow(color: Colors.white.withValues(alpha: .6 * glow), blurRadius: 12)],
                      ),
                      child: child,
                    ),
                  );
                },
                child: Center(
                  child: Text(count, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Brand.onGoldLeaf)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Salawat text blooming in word by word: opacity 0 → 1 and blur 8 → 0,
/// words 60 ms apart; the gold glow swells to 22 px then rests at 8 px.
class GlowInText extends StatelessWidget {
  const GlowInText({super.key, required this.text, required this.progress, this.fontSize = 30, this.maxLines});

  final String text;

  /// 0 → 1 over 900 ms + word stagger.
  final Animation<double> progress;
  final double fontSize;
  final int? maxLines;

  static Duration durationFor(String text) => Duration(milliseconds: 900 + 60 * (text.split(' ').length - 1));

  @override
  Widget build(BuildContext context) {
    final words = text.split(' ');
    final total = 900 + 60 * (words.length - 1);
    final reduced = Motion.reducedOf(context);
    final base = TextStyle(fontFamily: Fonts.ruqaa, fontSize: fontSize, height: 52 / 30, color: Colors.white);

    List<Shadow> glow(double g) {
      // Radius 0 → 22 → 8 px, gold at 85% → 55%.
      final radius = g < .33 ? 22 * (g / .33) : 22 - 14 * ((g - .33) / .67);
      final alpha = g < .33 ? .85 : .85 - .30 * ((g - .33) / .67);
      return [
        Shadow(color: Brand.goldLeafLight.withValues(alpha: alpha), blurRadius: radius),
        const Shadow(color: Color(0x99FFF6D6), blurRadius: 3),
      ];
    }

    if (maxLines != null) {
      return AnimatedBuilder(
        animation: progress,
        builder: (_, _) {
          final g = reduced ? 1.0 : Motion.easeInOutSine.transform(progress.value);
          return Opacity(
            opacity: reduced ? 1 : Motion.easeOutCubic.transform(progress.value),
            child: Text(
              text,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.rtl,
              style: base.copyWith(shadows: glow(g)),
            ),
          );
        },
      );
    }

    return AnimatedBuilder(
      animation: progress,
      builder: (_, _) {
        final ms = progress.value * total;
        final g = reduced ? 1.0 : Motion.easeInOutSine.transform(progress.value);
        return Wrap(
          alignment: WrapAlignment.center,
          textDirection: TextDirection.rtl,
          spacing: fontSize * .28,
          children: [
            for (var i = 0; i < words.length; i++)
              Builder(builder: (_) {
                final t = reduced ? 1.0 : Motion.easeOutCubic.transform(((ms - i * 60) / 900).clamp(0, 1));
                final blur = 8 * (1 - t) / 2;
                Widget w = Text(words[i], textDirection: TextDirection.rtl, style: base.copyWith(shadows: glow(g)));
                if (blur > .05) w = ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur), child: w);
                return Opacity(opacity: t, child: w);
              }),
          ],
        );
      },
    );
  }
}

/// 10 to 14 gold dots (3 to 6 px) drift up 40 to 80 dp, fading 0 → .9 → 0,
/// each on its own 3 to 6 s loop.
class RisingSparks extends StatefulWidget {
  const RisingSparks({super.key, this.count = 12, this.seed = 3});
  final int count;
  final int seed;

  @override
  State<RisingSparks> createState() => _RisingSparksState();
}

class _RisingSparksState extends State<RisingSparks> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 60))..repeat();
  late final List<_Spark> _sparks;

  @override
  void initState() {
    super.initState();
    final r = math.Random(widget.seed);
    _sparks = List.generate(
      widget.count,
      (_) => _Spark(
        x: r.nextDouble(),
        y: .4 + r.nextDouble() * .6,
        size: 3 + r.nextDouble() * 3,
        period: 3 + r.nextDouble() * 3,
        phase: r.nextDouble(),
        rise: 40 + r.nextDouble() * 40,
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: CustomPaint(painter: _SparkPainter(_c, _sparks)));
  }
}

class _Spark {
  const _Spark({required this.x, required this.y, required this.size, required this.period, required this.phase, required this.rise});
  final double x, y, size, period, phase, rise;
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.anim, this.sparks) : super(repaint: anim);
  final Animation<double> anim;
  final List<_Spark> sparks;

  @override
  void paint(Canvas canvas, Size size) {
    final seconds = anim.value * 60;
    for (final s in sparks) {
      final t = (seconds / s.period + s.phase) % 1;
      final e = Motion.easeInOutSine.transform(t);
      final o = t < .25 ? .9 * (t / .25) : .9 * (1 - (t - .25) / .75);
      final p = Offset(s.x * size.width, s.y * size.height - s.rise * e);
      canvas.drawCircle(
        p,
        s.size * 1.6,
        Paint()
          ..color = Brand.goldLeafLight.withValues(alpha: .5 * o)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(p, s.size / 2, Paint()..color = Brand.goldLeafLight.withValues(alpha: o));
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) => false;
}

/// Overlay bubble: 56 dp, teal glass with a gold ring and a breathing halo.
class SalawatBubble extends StatefulWidget {
  const SalawatBubble({super.key, this.breathing = true, this.size = 56});
  final bool breathing;
  final double size;

  @override
  State<SalawatBubble> createState() => _SalawatBubbleState();
}

class _SalawatBubbleState extends State<SalawatBubble> with SingleTickerProviderStateMixin {
  late final _breathe = AnimationController(vsync: this, duration: Motion.breathe);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SalawatBubble old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final on = widget.breathing && !Motion.reducedOf(context);
    if (on && !_breathe.isAnimating) _breathe.repeat(reverse: true);
    if (!on) _breathe.stop();
  }

  @override
  void dispose() {
    _breathe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox.square(
      dimension: s,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (widget.breathing)
            Positioned(
              left: -s * .45,
              right: -s * .45,
              top: -s * .45,
              bottom: -s * .45,
              child: AnimatedBuilder(
                animation: _breathe,
                builder: (_, _) {
                  final t = Motion.easeInOutSine.transform(_breathe.value);
                  return Opacity(
                    opacity: .55 + .4 * t,
                    child: Transform.scale(
                      scale: 1 + .16 * t,
                      child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, gradient: Brand.halo(.55, stop: .68))),
                    ),
                  );
                },
              ),
            ),
          const Positioned.fill(child: BubbleFace()),
        ],
      ),
    );
  }
}

class BubbleFace extends StatelessWidget {
  const BubbleFace({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final s = box.biggest.shortestSide;
      return DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            center: Alignment(-.32, -.44),
            radius: 1,
            colors: [Brand.tealGlow, Color(0xFF0B5D56), Brand.tealHeroEnd],
            stops: [0, .52, 1],
          ),
          boxShadow: [
            BoxShadow(color: Brand.goldLeafLight.withValues(alpha: .7), spreadRadius: 2),
            const BoxShadow(color: Color(0x66000000), blurRadius: 22, offset: Offset(0, 8)),
          ],
        ),
        child: Center(child: StarMark(size: s * .52)),
      );
    });
  }
}

/// Spring-driven value helper: runs [spring] from [from] to [to].
void runSpring(AnimationController c, SpringDescription spring, double from, double to, {double velocity = 0}) {
  c.animateWith(SpringSimulation(spring, from, to, velocity));
}
