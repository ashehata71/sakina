import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/motion.dart';
import '../../theme/theme.dart';
import '../../widgets/controls.dart';
import '../../widgets/geometry.dart';
import '../../widgets/layout.dart';
import '../../widgets/sakina_icon.dart';
import '../navigation.dart';
import 'bead_string.dart';
import 'target_sheet.dart';

/// Every tap should feel like a bead moving. The counter always uses the
/// night palette.
class TasbeehScreen extends StatelessWidget {
  const TasbeehScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(data: buildTheme(SakinaColors.dark), child: const _TasbeehBody());
  }
}

class _TasbeehBody extends StatefulWidget {
  const _TasbeehBody();

  @override
  State<_TasbeehBody> createState() => _TasbeehBodyState();
}

class _TasbeehBodyState extends State<_TasbeehBody> with TickerProviderStateMixin {
  late final _press = AnimationController.unbounded(vsync: this, value: 1);
  late final _ripple = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final _bead = AnimationController(vsync: this, duration: const Duration(milliseconds: 280), value: 1);
  late final _beadCurve = CurvedAnimation(parent: _bead, curve: Motion.beadSlide);
  late final _plusOne = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final _hapticPulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  // Target: 0–300 ms flash, 300–1200 ms glow settles; burst runs 900 ms + 11 × 40 ms stagger.
  late final _celebrate = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  late final _results = AnimationController.unbounded(vsync: this, value: 0);
  Offset? _tapAt;
  final _discKey = GlobalKey();

  Offset? _discCentre() {
    final box = _discKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  AppState get _app => AppScope.read(context);
  bool get _reached => _app.tasbeehCount >= _app.tasbeehTarget;

  @override
  void initState() {
    super.initState();
    if (AppScope.read(context).tasbeehCount >= AppScope.read(context).tasbeehTarget) {
      _celebrate.value = 1;
      _results.value = 1;
    }
  }

  @override
  void dispose() {
    for (final c in [_press, _ripple, _bead, _plusOne, _hapticPulse, _celebrate, _results]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _reduced => Motion.reducedOf(context);

  void _down(TapDownDetails d) {
    if (_reached) return;
    _tapAt = d.localPosition;
    if (!_reduced) _press.animateTo(.96, duration: const Duration(milliseconds: 90), curve: Motion.standard);
  }

  void _cancel() {
    if (!_reduced) _press.animateWith(SpringSimulation(Motion.tapSpring, _press.value, 1, 0));
  }

  void _up([TapUpDetails? _]) {
    if (_reached) return;
    final app = _app;
    app.tasbeehTap();
    if (app.hapticsOn) HapticFeedback.selectionClick();
    if (app.tasbeehSoundOn) SystemSound.play(SystemSoundType.click);
    if (_reduced) {
      _press.value = 1;
    } else {
      // Release springs 96% → ~102% → 100%.
      _press.animateWith(SpringSimulation(Motion.tapSpring, _press.value, 1, 1.4));
      _ripple.forward(from: 0);
      _bead.forward(from: 0);
      _plusOne.forward(from: 0);
      _hapticPulse.forward(from: 0);
    }
    if (app.tasbeehCount >= app.tasbeehTarget) _onTarget();
  }

  void _onTarget() {
    if (_app.strongHapticAtTarget) HapticFeedback.heavyImpact();
    if (_reduced) {
      _celebrate.value = 1;
      _results.value = 1;
      return;
    }
    _celebrate.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _results.animateWith(SpringSimulation(Motion.overlaySpring, 0, 1, 0));
    });
  }

  void _clearTarget() {
    _celebrate.value = 0;
    _results.value = 0;
  }

  Future<void> _pickCustom() async {
    final result = await showTargetSheet(context);
    if (result != null) {
      _app.setTasbeehTarget(result, custom: true);
      _syncReached();
    }
  }

  void _syncReached() {
    if (!_reached) _clearTarget();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    final reached = app.tasbeehCount >= app.tasbeehTarget;
    final targetIndex = app.tasbeehTarget == 33 && app.customTarget != 33
        ? 0
        : app.tasbeehTarget == 99 && app.customTarget != 99
            ? 1
            : 2;

    return Scaffold(
      backgroundColor: Brand.night,
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0B1D3A), Brand.night],
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -.16),
                  radius: .8,
                  colors: [Color(0x521F7A78), Color(0x001F7A78)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                SakinaAppBar(
                  title: s.tasbeeh,
                  leading: SakinaIconButton(icon: SIcon.back, tooltip: s.back, onPressed: () => Navigator.of(context).maybePop()),
                  actions: [
                    _HapticPill(pulse: _hapticPulse, label: reached ? s.targetHaptic : s.softHaptic),
                    SakinaIconButton(icon: SIcon.history, tooltip: s.history, onPressed: () => openTasbeehHistory(context)),
                  ],
                ),
                _DhikrChips(
                  selected: app.tasbeehDhikr,
                  onSelect: (i) {
                    app.setTasbeehDhikr(i);
                    _clearTarget();
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: SakinaSegmented(
                    height: 44,
                    fontSize: 16,
                    selected: targetIndex,
                    options: [
                      SegmentOption(s.n(33)),
                      SegmentOption(s.n(99)),
                      SegmentOption(targetIndex == 2 ? s.n(app.tasbeehTarget) : s.custom, trailingIcon: SIcon.pencil),
                    ],
                    onChanged: (i) {
                      if (i == 2) {
                        _pickCustom();
                        return;
                      }
                      app.customTarget = null;
                      app.setTasbeehTarget(i == 0 ? 33 : 99);
                      _syncReached();
                    },
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(builder: (context, box) {
                    final disc = math.min(300.0, box.maxHeight - 140).clamp(180.0, 300.0);
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Disc(
                          key: _discKey,
                          size: disc,
                          app: app,
                          press: _press,
                          ripple: _ripple,
                          plusOne: _plusOne,
                          celebrate: _celebrate,
                          tapAt: _tapAt,
                          onDown: _down,
                          onUp: _up,
                          onCancel: _cancel,
                        ),
                        const SizedBox(height: 6),
                        BeadString(slide: _beadCurve, allGold: reached),
                        if (!reached)
                          Text(s.todayTotal(app.tasbeehTodayTotal), style: TextStyle(fontSize: 14, height: 20 / 14, color: c.onv)),
                      ],
                    );
                  }),
                ),
                SizedBox(
                  height: 176,
                  child: reached
                      ? AnimatedBuilder(
                          animation: _results,
                          builder: (_, child) => Opacity(
                            opacity: _results.value.clamp(0, 1),
                            child: Transform.translate(offset: Offset(0, 24 * (1 - _results.value)), child: child),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              children: [
                                Text(s.completedCount(app.tasbeehTarget), style: const TextStyle(fontSize: 15, height: 22 / 15, color: Color(0xFFD5E3F0))),
                                const SizedBox(height: 12),
                                SakinaButton(
                                  label: s.newRound,
                                  kind: ButtonKind.gold,
                                  height: 52,
                                  fontSize: 17,
                                  expand: true,
                                  onPressed: () {
                                    app.tasbeehNewRound();
                                    _clearTarget();
                                  },
                                ),
                                const SizedBox(height: 8),
                                if (app.tasbeehTarget < 99)
                                  SakinaButton(
                                    label: s.continueTo(99),
                                    kind: ButtonKind.tonal,
                                    height: 48,
                                    expand: true,
                                    onPressed: () {
                                      app.tasbeehNewRound(continueTo: 99);
                                      _clearTarget();
                                    },
                                  ),
                              ],
                            ),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _RoundAction(icon: SIcon.reset, label: s.reset, onTap: () {
                              app.tasbeehReset();
                              _clearTarget();
                            }),
                            const SizedBox(width: 36),
                            _RoundAction(icon: SIcon.undo, label: s.undo, onTap: app.tasbeehUndo),
                            const SizedBox(width: 36),
                            _RoundAction(
                              icon: app.tasbeehSoundOn ? SIcon.vol : SIcon.mute,
                              label: s.sound,
                              onTap: () => app.setTasbeehSound(!app.tasbeehSoundOn),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          // Star burst over everything.
          Positioned.fill(child: IgnorePointer(child: _StarBurst(progress: _celebrate, centre: _discCentre))),
        ],
      ),
    );
  }
}

class _HapticPill extends StatelessWidget {
  const _HapticPill({required this.pulse, required this.label});
  final Animation<double> pulse;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedBuilder(
          animation: pulse,
          builder: (_, _) {
            final t = pulse.value;
            if (t == 0 || t == 1) return const SizedBox.shrink();
            return Positioned(
              left: -6,
              right: -6,
              top: -6,
              bottom: -6,
              child: Opacity(
                opacity: .5 * (1 - Motion.standard.transform(t)),
                child: Transform.scale(
                  scale: .9 + .2 * Motion.standard.transform(t),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: c.gold, width: 1.5),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: c.sc, borderRadius: BorderRadius.circular(18), border: Border.all(color: c.outv)),
          child: Row(
            children: [
              SakinaIcon(SIcon.vib, size: 20, color: c.gold),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.on)),
            ],
          ),
        ),
      ],
    );
  }
}

class _DhikrChips extends StatelessWidget {
  const _DhikrChips({required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      height: 48,
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => LinearGradient(
          begin: rtl ? Alignment.centerLeft : Alignment.centerRight,
          end: rtl ? Alignment.centerRight : Alignment.centerLeft,
          colors: const [Colors.transparent, Colors.white],
          stops: [0, 44 / r.width],
        ).createShader(r),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          itemCount: tasbeehAdhkar.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final sel = i == selected;
            return AnimatedContainer(
              duration: Motion.short4,
              height: 44,
              decoration: BoxDecoration(
                color: sel ? c.pric : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: sel ? Colors.transparent : c.out, width: 1.5),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => onSelect(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Center(
                      child: Text(
                        tasbeehAdhkar[i].text,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(fontFamily: Fonts.naskh, fontSize: 20, height: 1.2, color: sel ? c.onPric : c.onv),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Disc extends StatelessWidget {
  const _Disc({
    super.key,
    required this.size,
    required this.app,
    required this.press,
    required this.ripple,
    required this.plusOne,
    required this.celebrate,
    required this.tapAt,
    required this.onDown,
    required this.onUp,
    required this.onCancel,
  });

  final double size;
  final AppState app;
  final Animation<double> press, ripple, plusOne, celebrate;
  final Offset? tapAt;
  final GestureTapDownCallback onDown;
  final GestureTapUpCallback onUp;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final k = size / 300;
    final count = app.tasbeehCount;
    final target = app.tasbeehTarget;
    final reached = count >= target;
    final inner = 252 * k;
    final reduced = Motion.reducedOf(context);

    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Halo: 0 → .5 → .25 after the flash.
          AnimatedBuilder(
            animation: celebrate,
            builder: (_, _) {
              final t = celebrate.value;
              if (!reached || t == 0) return const SizedBox.shrink();
              final h = t < 300 / 1400
                  ? .5 * Motion.easeInOut.transform(t / (300 / 1400))
                  : .5 - .25 * Motion.easeInOut.transform(((t - 300 / 1400) / (900 / 1400)).clamp(0, 1));
              return Positioned(
                left: -34 * k,
                right: -34 * k,
                top: -34 * k,
                bottom: -34 * k,
                child: Opacity(
                  opacity: (h / .5).clamp(0, 1),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [c.gold.withValues(alpha: .5), c.gold.withValues(alpha: 0)], stops: const [0, .68]),
                    ),
                  ),
                ),
              );
            },
          ),
          Container(
            width: size + 12 * k,
            height: size + 12 * k,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.pri.withValues(alpha: .28), width: 1.5)),
          ),
          ProgressRing(
            size: size,
            value: count / target,
            color: reached ? c.gold : c.pri,
            track: const Color(0xFF17406A),
            stroke: 12 * k,
          ),
          Semantics(
            button: true,
            label: '${s.tapToTasbeeh}. ${s.n(count)} ${s.ofN(target)}',
            excludeSemantics: true,
            child: GestureDetector(
              onTapDown: onDown,
              onTapUp: onUp,
              onTapCancel: onCancel,
              child: AnimatedBuilder(
                animation: press,
                builder: (_, child) => Transform.scale(scale: press.value, child: child),
                child: AnimatedContainer(
                  duration: reduced ? Motion.reduced : Motion.medium2,
                  width: inner,
                  height: inner,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(0, -.44),
                      radius: 1,
                      colors: reached
                          ? const [Color(0xFF5B4A1E), Color(0xFF2D2A22), Color(0xFF10263A)]
                          : const [Color(0xFF256F70), Color(0xFF0F4547), Color(0xFF0A2F34)],
                      stops: const [0, .58, 1],
                    ),
                    border: Border.all(color: Colors.white.withValues(alpha: .14)),
                    boxShadow: const [BoxShadow(color: Color(0x59000000), blurRadius: 30, offset: Offset(0, 10))],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(child: StarPattern(tile: 44 * k, color: c.gold, opacity: .13)),
                      // Inner shadow.
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [Colors.transparent, Colors.black.withValues(alpha: .3)], stops: const [.75, 1]),
                          ),
                        ),
                      ),
                      if (tapAt != null && !reduced)
                        AnimatedBuilder(
                          animation: ripple,
                          builder: (_, _) {
                            if (!ripple.isAnimating) return const SizedBox.shrink();
                            final p = tapAt! - Offset((size - inner) / 2, (size - inner) / 2);
                            return Positioned(
                              left: p.dx - 35 * k,
                              top: p.dy - 35 * k,
                              child: Opacity(
                                opacity: 1 - ripple.value,
                                child: Container(
                                  width: 70 * k,
                                  height: 70 * k,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(colors: [Colors.white.withValues(alpha: .35), Colors.white.withValues(alpha: 0)], stops: const [0, .7]),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            tasbeehAdhkar[app.tasbeehDhikr].text,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(fontFamily: Fonts.naskh, fontSize: 30 * k, height: 40 / 30, color: Brand.goldLeafLight),
                          ),
                          SizedBox(
                            height: 100 * k,
                            child: _CountText(
                              text: s.n(count),
                              style: TextStyle(
                                fontSize: 96 * k,
                                height: 1.04,
                                fontWeight: FontWeight.w600,
                                color: reached ? Brand.goldLeafLight : Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            reached ? s.targetReached : count == 0 ? s.tapToTasbeeh : s.ofN(target),
                            style: TextStyle(
                              fontSize: 18 * k,
                              height: 26 / 18,
                              fontWeight: reached ? FontWeight.w600 : FontWeight.w400,
                              color: reached ? Brand.goldLeafLight : const Color(0xFFC3D6E8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Ripple: 40% → 150% of the disc, opacity .5 → 0, 520 ms easeOutCubic.
          if (!reduced)
            AnimatedBuilder(
              animation: ripple,
              builder: (_, _) {
                if (!ripple.isAnimating) return const SizedBox.shrink();
                final t = Motion.easeOutCubic.transform(ripple.value);
                final d = inner * (.4 + 1.1 * t);
                return IgnorePointer(
                  child: Opacity(
                    opacity: .5 * (1 - t),
                    child: Container(
                      width: d,
                      height: d,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.pri.withValues(alpha: .7), width: 2)),
                    ),
                  ),
                );
              },
            ),
          if (!reduced)
            AnimatedBuilder(
              animation: plusOne,
              builder: (_, _) {
                final t = plusOne.value;
                if (t == 0 || t == 1) return const SizedBox.shrink();
                return PositionedDirectional(
                  start: 58 * k,
                  top: 90 * k - 24 * Motion.decelerate.transform(t),
                  child: Opacity(
                    opacity: t < .2 ? t / .2 : 1 - (t - .2) / .8,
                    child: Text(
                      '+${s.n(1)}',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(fontSize: 22 * k, fontWeight: FontWeight.w700, color: Brand.goldLeafLight),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Old number rises 8 dp and fades; the new one pops 100% → 107% → 100%.
class _CountText extends StatelessWidget {
  const _CountText({required this.text, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reducedOf(context);
    return AnimatedSwitcher(
      duration: reduced ? Motion.reduced : const Duration(milliseconds: 180),
      layoutBuilder: (current, previous) => Stack(alignment: Alignment.center, children: [...previous, ?current]),
      transitionBuilder: (child, anim) {
        if (reduced) return FadeTransition(opacity: anim, child: child);
        if (child.key != ValueKey(text)) {
          return AnimatedBuilder(
            animation: anim,
            builder: (_, c) => Opacity(
              opacity: anim.value,
              child: Transform.translate(offset: Offset(0, -8 * (1 - anim.value)), child: c),
            ),
            child: child,
          );
        }
        final pop = TweenSequence([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.07), weight: 45),
          TweenSequenceItem(tween: Tween(begin: 1.07, end: 1.0).chain(CurveTween(curve: Motion.standard)), weight: 55),
        ]).animate(anim);
        return FadeTransition(opacity: anim, child: ScaleTransition(scale: pop, child: child));
      },
      child: Text(text, key: ValueKey(text), style: style),
    );
  }
}

/// 12 four-point stars (and a few confetti tiles) fly from the ring to 130%
/// radius and fade. 900 ms each, staggered 40 ms, decelerating.
class _StarBurst extends StatelessWidget {
  const _StarBurst({required this.progress, required this.centre});
  final Animation<double> progress;
  final Offset? Function() centre;

  @override
  Widget build(BuildContext context) {
    if (Motion.reducedOf(context)) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        if (progress.value == 0 || progress.value == 1 || !progress.isAnimating) return const SizedBox.shrink();
        final c = centre();
        if (c == null) return const SizedBox.shrink();
        final origin = (context.findRenderObject() as RenderBox?)?.localToGlobal(Offset.zero) ?? Offset.zero;
        return CustomPaint(painter: _BurstPainter(progress.value * 1400, c - origin));
      },
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.ms, this.centre);
  final double ms;
  final Offset centre;

  static const _colors = [Color(0xFFF1D58A), Colors.white, Color(0xFF6FD6C5), Color(0xFFE8C468), Color(0xFFF1D58A), Color(0xFFDCD3C0)];

  @override
  void paint(Canvas canvas, Size size) {
    final r0 = math.min(150.0, size.width * .38);
    final rng = math.Random(7);
    for (var i = 0; i < 12; i++) {
      final start = 300 + i * 40.0;
      final t = ((ms - start) / 900).clamp(0.0, 1.0);
      if (t <= 0 || t >= 1) continue;
      final e = Motion.decelerate.transform(t);
      final angle = -math.pi / 2 + i * math.pi * 2 / 12 + rng.nextDouble() * .3;
      final dist = r0 * (1 + .45 * e);
      final p = centre + Offset(math.cos(angle), math.sin(angle)) * dist;
      final color = _colors[i % _colors.length].withValues(alpha: (1 - t).clamp(0, 1));
      final paint = Paint()..color = color;
      final s = 6.0 + (i % 3) * 5;
      switch (i % 4) {
        case 0 || 2:
          canvas.drawPath(sparklePath(p, s * 1.4), paint);
        case 1:
          canvas.save();
          canvas.translate(p.dx, p.dy);
          canvas.rotate(t * math.pi / 3);
          canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: s * 1.6, height: s * 1.6), paint);
          canvas.restore();
        default:
          canvas.drawCircle(p, s * .6, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.ms != ms;
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.icon, required this.label, required this.onTap});
  final SIcon icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 24),
        SakinaIconButton(icon: icon, tooltip: label, size: 56, background: c.sc, border: c.outv, foreground: c.on, onPressed: onTap),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, height: 16 / 12, color: c.onv)),
      ],
    );
  }
}
