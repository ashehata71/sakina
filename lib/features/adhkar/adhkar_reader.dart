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
import 'adhkar_complete.dart';
import 'adhkar_data.dart';

/// One calm gesture at a time: counting fills a ring, finishing a dhikr glows
/// once, the next card arrives from the end side.
class AdhkarReader extends StatefulWidget {
  const AdhkarReader({super.key, required this.session});
  final AdhkarSession session;

  @override
  State<AdhkarReader> createState() => _AdhkarReaderState();
}

class _AdhkarReaderState extends State<AdhkarReader> with TickerProviderStateMixin {
  late int _index;
  int? _leaving;
  int _dir = 1; // +1 next, -1 previous

  // Exit 280 ms, enter 420 ms starting 120 ms later: 540 ms in all.
  late final _swap = AnimationController(vsync: this, duration: const Duration(milliseconds: 540));
  late final _glow = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final _press = AnimationController.unbounded(vsync: this, value: 1);
  late final _ripple = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  Offset? _rippleAt;

  AppState get _app => AppScope.read(context);
  List<Dhikr> get _list => _app.adhkarFor(widget.session);

  @override
  void initState() {
    super.initState();
    _index = AppScope.read(context).resumeIndex(widget.session);
    _swap.addStatusListener((s) {
      if (s == AnimationStatus.completed) setState(() => _leaving = null);
    });
    _syncGlow();
  }

  @override
  void dispose() {
    _swap.dispose();
    _glow.dispose();
    _press.dispose();
    _ripple.dispose();
    super.dispose();
  }

  bool _complete(int i) => _app.adhkarCount(widget.session, i) >= _list[i].repeat;

  void _syncGlow() => _glow.value = _complete(_index) ? 1 : 0;

  void _goTo(int i) {
    if (i < 0 || i >= _list.length || i == _index) return;
    setState(() {
      _dir = i > _index ? 1 : -1;
      _leaving = _index;
      _index = i;
    });
    _swap.forward(from: 0);
    _syncGlow();
  }

  void _count({Offset? at}) {
    final i = _index;
    final repeat = _list[i].repeat;
    final current = _app.adhkarCount(widget.session, i);
    if (current >= repeat) return;
    final reduced = Motion.reducedOf(context);
    if (_app.hapticsOn) HapticFeedback.selectionClick();
    _app.setAdhkarCount(widget.session, i, current + 1);
    if (!reduced) {
      _press.value = .96;
      _press.animateWith(SpringSimulation(Motion.tapSpring, .96, 1, 0));
      if (at != null) {
        _rippleAt = at;
        _ripple.forward(from: 0);
      }
    }
    if (current + 1 >= repeat) {
      if (_app.hapticsOn) HapticFeedback.mediumImpact();
      reduced ? _glow.value = 1 : _glow.forward(from: 0);
    }
  }

  void _next() {
    if (_index == _list.length - 1) {
      if (_app.adhkarDone(widget.session) >= _list.length) {
        Navigator.of(context).pushReplacement(sakinaRoute((_) => AdhkarComplete(session: widget.session)));
      } else {
        _goTo(_app.resumeIndex(widget.session));
      }
      return;
    }
    _goTo(_index + 1);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    final list = app.adhkarFor(widget.session);
    final count = app.adhkarCount(widget.session, _index);
    final repeat = list[_index].repeat;
    final complete = count >= repeat;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: c.headerWash))),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const AlignmentDirectional(.6, -.92).resolve(Directionality.of(context)),
                  radius: .9,
                  colors: c.isDark
                      ? const [Color(0x38E8C468), Color(0x00E8C468)]
                      : const [Color(0xB3FFC46E), Color(0x00FFC46E)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                SakinaAppBar(
                  title: widget.session == AdhkarSession.morning ? s.morningAdhkar : s.eveningAdhkar,
                  leading: SakinaIconButton(icon: SIcon.close, tooltip: s.close, onPressed: () => Navigator.of(context).maybePop()),
                  actions: [
                    SakinaIconButton(
                      icon: SIcon.text,
                      tooltip: s.textSize,
                      onPressed: () => app.setTextStep((app.textStep + 1) % 4),
                    ),
                    SakinaIconButton(
                      icon: SIcon.globe,
                      tooltip: s.translation,
                      onPressed: () => app.setShowTranslation(!app.showTranslation),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: SegmentProgress(
                    fill: c.pri,
                    track: c.isDark ? const Color(0xFF17406A) : c.outv,
                    fractions: [
                      for (var i = 0; i < list.length; i++) app.adhkarCount(widget.session, i) / list[i].repeat,
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GestureDetector(
                      onHorizontalDragEnd: (d) {
                        final v = d.primaryVelocity ?? 0;
                        if (v.abs() < 200) return;
                        // Dragging toward the start edge brings the next card.
                        final towardStart = rtl ? v > 0 : v < 0;
                        towardStart ? _next() : _goTo(_index - 1);
                      },
                      child: _CardStack(
                        swap: _swap,
                        dir: _dir,
                        leaving: _leaving,
                        index: _index,
                        showGhosts: _index < list.length - 1,
                        builder: (i, active) => _DhikrCard(
                          session: widget.session,
                          index: i,
                          glow: active ? _glow : null,
                          ripple: active ? _ripple : null,
                          rippleAt: _rippleAt,
                          onTapAt: active ? (p) => _count(at: p) : null,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 136,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (!complete) ...[
                        PositionedDirectional(
                          start: 24,
                          child: SakinaIconButton(
                            icon: SIcon.back,
                            tooltip: s.previous,
                            background: c.sc,
                            border: c.outv,
                            foreground: c.onv,
                            onPressed: _index == 0 ? null : () => _goTo(_index - 1),
                          ),
                        ),
                        PositionedDirectional(
                          end: 24,
                          child: SakinaIconButton(
                            icon: SIcon.forward,
                            tooltip: s.next,
                            background: c.sc,
                            border: c.outv,
                            foreground: c.onv,
                            onPressed: _next,
                          ),
                        ),
                      ],
                      _Counter(
                        count: count,
                        repeat: repeat,
                        press: _press,
                        glow: _glow,
                        onTap: () => _count(),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 76,
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: Motion.medium2,
                      switchInCurve: Motion.decelerate,
                      switchOutCurve: Motion.accelerate,
                      child: complete
                          ? SakinaButton(
                              key: const ValueKey('next'),
                              label: _index == list.length - 1 && app.adhkarDone(widget.session) >= list.length ? s.finish : s.nextDhikr,
                              trailingIcon: SIcon.forward,
                              height: 52,
                              width: 220,
                              fontSize: 17,
                              onPressed: _next,
                            )
                          : Text(
                              s.readerHint,
                              key: const ValueKey('hint'),
                              style: TextStyle(fontSize: 14, height: 20 / 14, color: c.onv),
                            ),
                    ),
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

/// Stacks the leaving and arriving cards during a swap, plus two faint
/// ghost cards behind to hint that more follow.
class _CardStack extends StatelessWidget {
  const _CardStack({
    required this.swap,
    required this.dir,
    required this.leaving,
    required this.index,
    required this.showGhosts,
    required this.builder,
  });

  final AnimationController swap;
  final int dir;
  final int? leaving;
  final int index;
  final bool showGhosts;
  final Widget Function(int index, bool active) builder;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduced = Motion.reducedOf(context);
    final startSign = Directionality.of(context) == TextDirection.rtl ? 1.0 : -1.0;
    Widget ghost(double inset, double drop, double opacity) => Positioned(
          left: inset,
          right: inset,
          top: drop,
          bottom: -drop,
          child: Opacity(
            opacity: opacity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.surf,
                borderRadius: BorderRadius.circular(Radii.xl),
                border: Border.all(color: c.outv),
              ),
            ),
          ),
        );

    return AnimatedBuilder(
      animation: swap,
      builder: (context, _) {
        final t = swap.value;
        final animating = leaving != null && swap.isAnimating;
        final children = <Widget>[
          if (showGhosts) ...[ghost(28, 28, .34), ghost(14, 16, .62)],
        ];
        if (animating) {
          final tOut = reduced ? t : Motion.accelerate.transform((t / (280 / 540)).clamp(0, 1));
          children.add(Positioned.fill(
            child: Opacity(
              opacity: 1 - tOut,
              child: Transform.translate(
                offset: Offset(reduced ? 0 : startSign * dir * 48 * tOut, 0),
                child: builder(leaving!, false),
              ),
            ),
          ));
        }
        final tIn = !animating ? 1.0 : reduced ? t : Motion.decelerate.transform(((t - 120 / 540) / (420 / 540)).clamp(0, 1));
        children.add(Positioned.fill(
          child: Opacity(
            opacity: tIn,
            child: Transform.translate(
              offset: Offset(reduced ? 0 : -startSign * dir * 48 * (1 - tIn), 0),
              child: Transform.scale(scale: reduced ? 1 : .96 + .04 * tIn, child: builder(index, true)),
            ),
          ),
        ));
        return Stack(clipBehavior: Clip.none, children: children);
      },
    );
  }
}

class _DhikrCard extends StatelessWidget {
  const _DhikrCard({
    required this.session,
    required this.index,
    required this.glow,
    required this.ripple,
    required this.rippleAt,
    required this.onTapAt,
  });

  final AdhkarSession session;
  final int index;
  final Animation<double>? glow;
  final Animation<double>? ripple;
  final Offset? rippleAt;
  final ValueChanged<Offset>? onTapAt;

  /// Completion glow: 0 → 1 → .35 with easeInOutCubic.
  static double glowCurve(double t) {
    if (t <= .5) return Motion.easeInOutCubic.transform(t / .5);
    return 1 - .65 * Motion.easeInOutCubic.transform((t - .5) / .5);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    final list = app.adhkarFor(session);
    final dhikr = list[index];
    final complete = app.adhkarCount(session, index) >= dhikr.repeat;
    final reduced = Motion.reducedOf(context);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(s.dhikrOf(index + 1, list.length), style: TextStyle(fontSize: 13, height: 20 / 13, fontWeight: FontWeight.w500, color: c.onv)),
            AnimatedSwitcher(
              duration: Motion.short4,
              child: complete
                  ? StatusPill(key: const ValueKey(1), label: s.mashaAllah, icon: SIcon.check, background: c.goldc, foreground: c.onGoldc, height: 30)
                  : StatusPill(key: const ValueKey(0), label: s.repeatTimes(dhikr.repeat), background: c.goldc, foreground: c.onGoldc),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 6),
          child: StarDivider(line: c.outv, star: c.gold),
        ),
        Expanded(
          child: LayoutBuilder(builder: (context, box) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: Center(
                  child: Text(
                    dhikr.text,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: AdhkarSteps.style(app.textStep, c.on),
                  ),
                ),
              ),
            );
          }),
        ),
        if (app.showTranslation)
          Container(
            padding: const EdgeInsets.only(top: 14),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: c.outv))),
            child: Text(
              dhikr.translation,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: TextStyle(fontSize: 14, height: 22 / 14, color: c.onv),
            ),
          ),
      ],
    );

    final card = Container(
      decoration: BoxDecoration(
        color: c.surf,
        borderRadius: BorderRadius.circular(Radii.xl),
        border: Border.all(color: c.outv),
        boxShadow: [BoxShadow(color: c.shadow, blurRadius: 28, offset: const Offset(0, 12))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 120,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.white, Colors.transparent],
              ).createShader(r),
              child: StarPattern(tile: 44, color: c.gold, opacity: .24),
            ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(24, 22, 24, 24), child: content),
          if (ripple != null && rippleAt != null && !reduced)
            AnimatedBuilder(
              animation: ripple!,
              builder: (_, _) {
                if (!ripple!.isAnimating) return const SizedBox.shrink();
                final t = Motion.easeOutCubic.transform(ripple!.value);
                final d = 48 + 72 * t;
                return Positioned(
                  left: rippleAt!.dx - d / 2,
                  top: rippleAt!.dy - d / 2,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: .6 * (1 - t),
                      child: Container(
                        width: d,
                        height: d,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: c.gold, width: 2),
                          gradient: RadialGradient(colors: [c.gold.withValues(alpha: .28), c.gold.withValues(alpha: 0)], stops: const [0, .7]),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );

    Widget result = card;
    if (glow != null) {
      result = AnimatedBuilder(
        animation: glow!,
        builder: (context, child) {
          final g = reduced ? (complete ? 1.0 : 0.0) : (complete ? glowCurve(glow!.value) : 0.0);
          final border = complete ? 1.0 : 0.0;
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Radii.xl),
              boxShadow: [
                if (border > 0) BoxShadow(color: c.gold, spreadRadius: 2 * border),
                if (g > 0) BoxShadow(color: c.gold.withValues(alpha: .5 * g), blurRadius: 56),
              ],
            ),
            child: child,
          );
        },
        child: card,
      );
    }
    if (onTapAt != null) {
      result = GestureDetector(onTapUp: (d) => onTapAt!(d.localPosition), child: result);
    }
    return result;
  }
}

/// 136 dp counter: ring fills per tap, number crossfades into a drawn check.
class _Counter extends StatelessWidget {
  const _Counter({required this.count, required this.repeat, required this.press, required this.glow, required this.onTap});

  final int count;
  final int repeat;
  final Animation<double> press;
  final Animation<double> glow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final complete = count >= repeat;
    final reduced = Motion.reducedOf(context);
    return Semantics(
      button: true,
      label: '${s.tapToCount} ${s.n(count)}/${s.n(repeat)}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 136,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (complete) _Breathing(color: c.gold, inset: -14, reduced: reduced),
              ProgressRing(
                size: 136,
                value: count / repeat,
                color: complete ? c.gold : c.pri,
                track: c.isDark ? const Color(0xFF17406A) : c.pric,
                stroke: 10,
              ),
              AnimatedBuilder(
                animation: press,
                builder: (_, child) => Transform.scale(scale: press.value, child: child),
                child: Container(
                  width: 108,
                  height: 108,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: c.surf, border: Border.all(color: c.outv)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: reduced ? Motion.reduced : const Duration(milliseconds: 320),
                        transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
                        child: complete
                            ? TweenAnimationBuilder<double>(
                                key: const ValueKey('check'),
                                tween: Tween(begin: reduced ? 1 : 0, end: 1),
                                duration: const Duration(milliseconds: 320),
                                curve: Motion.easeOutCubic,
                                builder: (_, v, _) => CustomPaint(
                                  size: const Size.square(44),
                                  painter: CheckPainter(progress: v, color: c.gold),
                                ),
                              )
                            : _PopNumber(
                                key: const ValueKey('num'),
                                text: s.n(count),
                                style: TextStyle(fontSize: 48, height: 52 / 48, fontWeight: FontWeight.w600, color: c.on),
                              ),
                      ),
                      Text(
                        complete ? '${s.n(count)} / ${s.n(repeat)}' : s.ofN(repeat),
                        style: TextStyle(fontSize: 14, height: 18 / 14, color: c.onv),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Number change: the old value rises 8 dp and fades, the new one pops
/// 100% → 107% → 100%.
class _PopNumber extends StatelessWidget {
  const _PopNumber({super.key, required this.text, required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reducedOf(context);
    return AnimatedSwitcher(
      duration: reduced ? Motion.reduced : const Duration(milliseconds: 180),
      transitionBuilder: (child, anim) {
        if (reduced) return FadeTransition(opacity: anim, child: child);
        final incoming = child.key == ValueKey(text);
        if (!incoming) {
          return FadeTransition(
            opacity: anim,
            child: AnimatedBuilder(
              animation: anim,
              builder: (_, c) => Transform.translate(offset: Offset(0, -8 * (1 - anim.value)), child: c),
              child: child,
            ),
          );
        }
        final pop = TweenSequence([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.07).chain(CurveTween(curve: Motion.standard)), weight: 50),
          TweenSequenceItem(tween: Tween(begin: 1.07, end: 1.0).chain(CurveTween(curve: Motion.standard)), weight: 50),
        ]).animate(anim);
        return FadeTransition(opacity: anim, child: ScaleTransition(scale: pop, child: child));
      },
      layoutBuilder: (current, previous) => Stack(alignment: Alignment.center, children: [...previous, ?current]),
      child: Text(text, key: ValueKey(text), style: style),
    );
  }
}

/// Gold halo that breathes (opacity .55 ↔ .95, scale 1 ↔ 1.16, 2.4 s).
class _Breathing extends StatefulWidget {
  const _Breathing({required this.color, required this.inset, required this.reduced});
  final Color color;
  final double inset;
  final bool reduced;

  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Motion.breathe);

  @override
  void initState() {
    super.initState();
    if (!widget.reduced) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      left: widget.inset,
      right: widget.inset,
      top: widget.inset,
      bottom: widget.inset,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final t = widget.reduced ? .5 : Motion.easeInOutSine.transform(_c.value);
          return Opacity(
            opacity: .55 + .4 * t,
            child: Transform.scale(
              scale: 1 + .16 * t,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [widget.color.withValues(alpha: .5), widget.color.withValues(alpha: 0)],
                    stops: const [0, .7],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
