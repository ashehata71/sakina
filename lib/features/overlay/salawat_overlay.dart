import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/motion.dart';
import '../../widgets/geometry.dart';
import '../../widgets/sakina_icon.dart';
import 'salawat_card.dart';

/// Shows the salawat reminder over the current screen.
///
/// This is the in-app host of the floating reminder. On Android the same
/// [SalawatOverlayView] is also shown over other apps (see `system_overlay_app.dart`).
abstract final class SalawatOverlay {
  static OverlayEntry? _entry;

  static void show(BuildContext context, {OverlayStyle? style}) {
    _entry?.remove();
    final app = AppScope.read(context);
    final overlay = Overlay.of(context, rootOverlay: true);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => SalawatOverlayView(
        style: style ?? app.overlayStyle,
        onDone: () {
          if (_entry == entry) _entry = null;
          entry.remove();
        },
      ),
    );
    _entry = entry;
    overlay.insert(entry);
  }
}

enum _Phase { entering, bubble, card, waiting, leaving }

class SalawatOverlayView extends StatefulWidget {
  const SalawatOverlayView({super.key, required this.style, required this.onDone, this.onHitRegion});
  final OverlayStyle style;
  final VoidCallback onDone;

  /// Called with the part of the screen that needs touches whenever it
  /// changes, or null for the whole screen. A system overlay window shrinks
  /// to it so the app underneath stays usable.
  final ValueChanged<Rect?>? onHitRegion;

  @override
  State<SalawatOverlayView> createState() => _SalawatOverlayViewState();
}

class _SalawatOverlayViewState extends State<SalawatOverlayView> with TickerProviderStateMixin {
  static const _bubble = 56.0;
  static const _edge = 12.0;
  static const _countdown = Motion.autoDismiss;
  static const _bubbleWait = Duration(seconds: 6);

  _Phase _phase = _Phase.entering;
  late final _enter = AnimationController.unbounded(vsync: this, value: 0);
  // 0 bubble → 1 card: bounds morph over 0–360 ms, content fades in 140–300 ms.
  late final _morph = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final _remaining = AnimationController(vsync: this, value: 1);
  late final _textIn = AnimationController(vsync: this);
  late final _pop = AnimationController.unbounded(vsync: this, value: 1);
  late final _exit = AnimationController(vsync: this);
  late final _snapX = AnimationController.unbounded(vsync: this);
  bool _snoozing = false;

  double? _cardH;
  final _measureKey = GlobalKey();
  double _bubbleY = 0;
  bool _dragging = false;
  bool _overTarget = false;
  Timer? _waitTimer;
  bool _initialised = false;
  final _bodyKey = GlobalKey();
  Rect? _hit;
  bool _hitSent = false;

  AppState get _app => AppScope.read(context);
  bool get _reduced => Motion.reducedOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    final size = MediaQuery.sizeOf(context);
    _bubbleY = size.height * .42;
    _snapX.value = size.width - _bubble - _edge;
    _textIn.duration = GlowInText.durationFor(S.of(context).salawatText);
    _remaining.addStatusListener((s) {
      // animateTo(0) ends as `completed`, not `dismissed`, so check the value.
      if (!s.isAnimating && _remaining.value <= 0 && _phase == _Phase.card && !_dragging) _onTimeout();
    });
    _exit.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
    if (widget.onHitRegion != null) {
      _morph.addStatusListener((_) => _syncHitRegion());
      _snapX.addStatusListener((_) => _syncHitRegion());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    _runEnter();
  }

  void _measure() {
    final box = _measureKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) setState(() => _cardH = box.size.height);
  }

  @override
  void dispose() {
    _waitTimer?.cancel();
    for (final c in [_enter, _morph, _remaining, _textIn, _pop, _exit, _snapX]) {
      c.dispose();
    }
    super.dispose();
  }

  // ---- flow ---------------------------------------------------------------------

  Future<void> _runEnter() async {
    if (_app.salawatVibrationOn) HapticFeedback.lightImpact();
    if (_reduced) {
      await _enter.animateTo(1, duration: Motion.reduced);
    } else {
      // Slides 24 dp in from the docked edge, 80% → 100%, ≈450 ms spring.
      runSpring(_enter, Motion.overlaySpring, 0, 1);
      await Future.delayed(const Duration(milliseconds: 450));
    }
    if (!mounted || _phase == _Phase.leaving) return;
    if (widget.style == OverlayStyle.bubble) {
      setState(() => _phase = _Phase.bubble);
      await Future.delayed(const Duration(milliseconds: 300));
      if (mounted && _phase == _Phase.bubble) _openCard();
    } else {
      setState(() => _phase = _Phase.card);
      _startText();
      _startCountdown(from: 1);
    }
  }

  void _openCard() {
    _waitTimer?.cancel();
    setState(() => _phase = _Phase.card);
    _morph.duration = _reduced ? Motion.reduced : const Duration(milliseconds: 520);
    _morph.forward();
    _startText();
    _startCountdown(from: 1);
  }

  void _startText() {
    if (_reduced) {
      _textIn.value = 1;
    } else {
      _textIn.forward(from: 0);
    }
  }

  void _startCountdown({double? from}) {
    if (from != null) _remaining.value = from;
    if (_remaining.value <= 0) return;
    _remaining.animateTo(0, duration: _countdown * _remaining.value, curve: Curves.linear);
  }

  void _pauseCountdown() => _remaining.stop();

  void _onTimeout() {
    if (widget.style == OverlayStyle.bubble) {
      // Card folds back into the bubble, which dims and waits.
      setState(() => _phase = _Phase.waiting);
      _morph.reverse();
      _waitTimer = Timer(_bubbleWait, () => _leave());
    } else {
      _leave();
    }
  }

  void _count() {
    _app.countSalawat();
    if (_app.hapticsOn) HapticFeedback.selectionClick();
    if (!_reduced) runSpring(_pop, Motion.tapSpring, 1, 1, velocity: 5.5);
    // A run of taps never cuts off: each one buys 4 s.
    _remaining.value = math.min(1, _remaining.value + 4 / 12);
    _startCountdown();
  }

  void _leave({bool snooze = false}) {
    if (_phase == _Phase.leaving) return;
    _waitTimer?.cancel();
    _remaining.stop();
    setState(() {
      _phase = _Phase.leaving;
      _snoozing = snooze && !_reduced;
    });
    if (_reduced) {
      _exit.duration = Motion.reduced;
      _exit.forward();
    } else {
      _exit.duration = snooze ? const Duration(milliseconds: 220) : const Duration(milliseconds: 320);
      _exit.forward();
    }
  }

  // ---- bubble drag ------------------------------------------------------------------

  Offset _targetCentre(Size size, EdgeInsets pad) => Offset(size.width / 2, size.height - pad.bottom - 96);

  void _dragStart(DragStartDetails _) {
    _waitTimer?.cancel();
    _snapX.stop();
    _pauseCountdown();
    setState(() => _dragging = true);
  }

  void _dragUpdate(DragUpdateDetails d, Size size, EdgeInsets pad) {
    _snapX.value += d.delta.dx;
    final centre = Offset(_snapX.value + _bubble / 2, _bubbleY + d.delta.dy + _bubble / 2);
    setState(() {
      _bubbleY = (_bubbleY + d.delta.dy).clamp(pad.top + 8, size.height - pad.bottom - _bubble - 8);
      final over = (centre - _targetCentre(size, pad)).distance < 64;
      if (over && !_overTarget) HapticFeedback.mediumImpact();
      _overTarget = over;
    });
  }

  void _dragEnd(DragEndDetails d, Size size) {
    setState(() => _dragging = false);
    if (_overTarget) {
      _overTarget = false;
      _leave();
      return;
    }
    // Snap to the nearest edge.
    final toRight = _snapX.value + _bubble / 2 > size.width / 2;
    final target = toRight ? size.width - _bubble - _edge : _edge;
    if (_reduced) {
      _snapX.value = target;
    } else {
      runSpring(_snapX, Motion.overlaySpring, _snapX.value, target, velocity: d.velocity.pixelsPerSecond.dx / 400);
    }
    if (_phase == _Phase.waiting) {
      _waitTimer = Timer(_bubbleWait, () => _leave());
    } else if (_phase == _Phase.card) {
      _startCountdown();
    }
  }

  // ---- hit region ----------------------------------------------------------------------

  /// The part of the screen the reminder needs touches for, or null for all of it.
  Rect? _hitRegion() {
    final size = MediaQuery.sizeOf(context);
    final Rect region;
    if (widget.style == OverlayStyle.bubble) {
      // Only the resting bubble is small; dragging, snapping and the card use the whole screen.
      final resting = _phase == _Phase.waiting || (_phase == _Phase.leaving && _morph.isDismissed);
      if (!resting || _dragging || !_morph.isDismissed || _snapX.isAnimating) return null;
      region = Rect.fromLTWH(_snapX.value, _bubbleY, _bubble, _bubble).inflate(24);
    } else {
      // The laid-out box, before the enter transform; the margin covers that and the shadow.
      final box = _bodyKey.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return null;
      region = (box.localToGlobal(Offset.zero) & box.size).inflate(48);
    }
    return region.intersect(Offset.zero & size);
  }

  void _syncHitRegion() {
    final report = widget.onHitRegion;
    if (report == null || !mounted) return;
    final region = _hitRegion();
    if (_hitSent && region == _hit) return;
    _hitSent = true;
    _hit = region;
    report(region);
  }

  // ---- build -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final cardW = math.min(342.0, size.width - 48);
    final s = S.of(context);
    final app = AppScope.of(context);

    Widget card({Key? key, bool handle = false}) => SalawatCardContent(
          key: key,
          count: app.salawatToday,
          remaining: _remaining,
          textIn: _textIn,
          countPop: _pop,
          showHandle: handle,
          onClose: () => _leave(),
          onSnooze: () => _leave(snooze: true),
          onCount: _count,
        );

    if (widget.onHitRegion != null) WidgetsBinding.instance.addPostFrameCallback((_) => _syncHitRegion());

    final body = switch (widget.style) {
      OverlayStyle.bubble => _buildBubbleStyle(size, pad, cardW, card),
      OverlayStyle.card => _buildCardStyle(size, pad, card),
      OverlayStyle.banner => _buildBannerStyle(size, pad, s, app),
    };

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // Measure the card's natural height once, off screen.
          if (_cardH == null)
            Offstage(
              child: Center(
                child: SizedBox(width: cardW, child: card(key: _measureKey)),
              ),
            ),
          // Exit: fade with a slight shrink, or (snooze) slide 24 dp toward the edge.
          AnimatedBuilder(
            animation: _exit,
            builder: (_, child) {
              final t = _snoozing ? Motion.accelerate.transform(_exit.value) : Motion.easeIn.transform(_exit.value);
              final slide = _snoozing ? 24 * t : 0.0;
              final dir = switch (widget.style) {
                OverlayStyle.bubble => Offset(_snapX.value + _bubble / 2 > size.width / 2 ? 1 : -1, 0),
                OverlayStyle.card => const Offset(0, 1),
                OverlayStyle.banner => const Offset(0, -1),
              };
              return IgnorePointer(
                ignoring: _phase == _Phase.leaving,
                child: Opacity(
                  opacity: 1 - t,
                  child: Transform.translate(
                    offset: dir * slide,
                    child: Transform.scale(scale: _snoozing ? 1 : 1 - .04 * t, child: child),
                  ),
                ),
              );
            },
            child: body,
          ),
        ],
      ),
    );
  }

  /// Applies the spring enter: 24 dp in from [from], 80% → 100%, fade in.
  Widget _entering(Offset from, Widget child) {
    return AnimatedBuilder(
      animation: _enter,
      builder: (_, c) {
        final e = _enter.value;
        return Opacity(
          opacity: e.clamp(0, 1),
          child: Transform.translate(
            offset: from * 24 * (1 - e),
            child: Transform.scale(scale: _reduced ? 1 : .8 + .2 * e, child: c),
          ),
        );
      },
      child: child,
    );
  }

  Widget _buildBubbleStyle(Size size, EdgeInsets pad, double cardW, Widget Function({Key? key, bool handle}) card) {
    final cardH = _cardH ?? 260;
    final s = S.of(context);
    return AnimatedBuilder(
      animation: Listenable.merge([_morph, _snapX]),
      builder: (context, _) {
        final m = _morph.value;
        final onRight = _snapX.value + _bubble / 2 > size.width / 2;
        final bubbleRect = Rect.fromLTWH(_snapX.value, _bubbleY, _bubble, _bubble);
        final cardTop = (_bubbleY + _bubble / 2 - cardH / 2).clamp(pad.top + 12, size.height - pad.bottom - cardH - 12);
        final cardRect = Rect.fromLTWH((size.width - cardW) / 2, cardTop, cardW, cardH);
        final geo = Curves.easeInOutCubicEmphasized.transform((m / (360 / 520)).clamp(0, 1));
        final content = ((m - 140 / 520) / (160 / 520)).clamp(0.0, 1.0);
        final rect = Rect.lerp(bubbleRect, cardRect, geo)!;
        final dim = _phase == _Phase.waiting ? .7 : 1.0;

        final children = <Widget>[];

        // Dismiss target while dragging.
        children.add(_DismissTarget(
          visible: _dragging,
          active: _overTarget,
          centre: _targetCentre(size, pad),
          label: s.dismissHere,
        ));

        if (m == 0) {
          children.add(Positioned.fromRect(
            rect: bubbleRect,
            child: _entering(
              Offset(onRight ? 1 : -1, 0),
              Semantics(
                button: true,
                label: s.prayOnProphet,
                child: GestureDetector(
                  onTap: _phase == _Phase.entering ? null : _openCard,
                  onPanStart: _dragStart,
                  onPanUpdate: (d) => _dragUpdate(d, size, pad),
                  onPanEnd: (d) => _dragEnd(d, size),
                  child: AnimatedOpacity(
                    duration: Motion.medium2,
                    opacity: dim,
                    child: SalawatBubble(breathing: !_dragging),
                  ),
                ),
              ),
            ),
          ));
        } else {
          children.add(Positioned.fromRect(
            rect: rect,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: overlayCardGradient,
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: .42 * geo), blurRadius: 40, offset: const Offset(0, 18)),
                  BoxShadow(color: Brand.goldLeafLight.withValues(alpha: .4 + .3 * (1 - geo)), spreadRadius: 1.5 + .5 * (1 - geo)),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  OverflowBox(
                    alignment: Alignment.center,
                    minWidth: cardW,
                    maxWidth: cardW,
                    minHeight: cardH,
                    maxHeight: cardH,
                    child: Opacity(opacity: content, child: IgnorePointer(ignoring: content < 1, child: card())),
                  ),
                  if (geo < 1)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: (1 - geo * 2).clamp(0, 1),
                          child: Center(child: SizedBox.square(dimension: _bubble, child: const BubbleFace())),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ));
        }
        return Stack(children: children);
      },
    );
  }

  Widget _buildCardStyle(Size size, EdgeInsets pad, Widget Function({Key? key, bool handle}) card) {
    return Stack(
      children: [
        Positioned(
          left: 14,
          right: 14,
          bottom: pad.bottom + 14,
          child: KeyedSubtree(
            key: _bodyKey,
            child: _entering(
              const Offset(0, 1),
              GestureDetector(
                onVerticalDragStart: (_) {
                  _pauseCountdown();
                  _dragging = true;
                },
                onVerticalDragEnd: (d) {
                  _dragging = false;
                  if ((d.primaryVelocity ?? 0) > 300) {
                    _leave(snooze: true);
                  } else {
                    _startCountdown();
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: overlayCardGradient,
                    boxShadow: [
                      const BoxShadow(color: Color(0x6B000000), blurRadius: 40, offset: Offset(0, 18)),
                      BoxShadow(color: Brand.goldLeafLight.withValues(alpha: .4), spreadRadius: 1.5),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: card(handle: true),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBannerStyle(Size size, EdgeInsets pad, S s, AppState app) {
    return Stack(
      children: [
        Positioned(
          left: 12,
          right: 12,
          top: pad.top + 8,
          child: KeyedSubtree(
            key: _bodyKey,
            child: _entering(
              const Offset(0, -1),
              Semantics(
                container: true,
                label: s.prayOnProphet,
                child: Container(
                  height: 68,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(34),
                    gradient: overlayCardGradient,
                    boxShadow: [
                      const BoxShadow(color: Color(0x6B000000), blurRadius: 30, offset: Offset(0, 12)),
                      BoxShadow(color: Brand.goldLeafLight.withValues(alpha: .4), spreadRadius: 1.5),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(10, 0, 10, 0),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => _leave(),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .12)),
                                child: const Center(child: StarMark(size: 24)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: GlowInText(text: s.salawatText, progress: _textIn, fontSize: 21, maxLines: 1),
                            ),
                            const SizedBox(width: 8),
                            Semantics(
                              button: true,
                              label: s.iSentSalawat,
                              child: GestureDetector(
                                onTap: _count,
                                child: AnimatedBuilder(
                                  animation: _pop,
                                  builder: (_, child) => Transform.scale(scale: _pop.value, child: child),
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: const BoxDecoration(shape: BoxShape.circle, gradient: Brand.goldLeafBright),
                                    child: Center(
                                      child: Text(
                                        s.n(app.salawatToday),
                                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Brand.onGoldLeaf),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(left: 0, right: 0, bottom: 0, child: CountdownHairline(remaining: _remaining)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DismissTarget extends StatelessWidget {
  const _DismissTarget({required this.visible, required this.active, required this.centre, required this.label});
  final bool visible;
  final bool active;
  final Offset centre;
  final String label;

  @override
  Widget build(BuildContext context) {
    const err = Color(0xFFFFB4AB);
    return Positioned(
      left: centre.dx - 32,
      top: centre.dy - 32,
      child: IgnorePointer(
        child: AnimatedOpacity(
          duration: Motion.short4,
          opacity: visible ? 1 : 0,
          child: AnimatedScale(
            duration: Motion.short4,
            curve: Motion.standard,
            scale: active ? 1.18 : 1,
            child: Semantics(
              label: label,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(colors: [Color(0xFF3A1F26), Color(0xFF1B0E14)]),
                  border: Border.all(color: err, width: 2),
                  boxShadow: [BoxShadow(color: err.withValues(alpha: active ? .6 : .35), blurRadius: 24)],
                ),
                child: const Center(child: SakinaIcon(SIcon.close, size: 30, color: err)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
