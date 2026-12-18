import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/theme.dart';
import '../../widgets/controls.dart';
import '../../widgets/geometry.dart';
import '../../widgets/sakina_icon.dart';
import '../navigation.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    final evening = app.isEveningNow;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SizedBox(
            height: 72,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.gregorian(app.now), maxLines: 1, overflow: TextOverflow.ellipsis, style: TypeScale.support.copyWith(color: c.onv)),
                        Text(
                          s.hijri(app.now),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 26, height: 34 / 26, fontWeight: FontWeight.w700, color: c.on),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: c.sch, borderRadius: BorderRadius.circular(18)),
                    child: Row(
                      children: [
                        SakinaIcon(evening ? SIcon.moon : SIcon.sun, size: 18, color: c.isDark ? c.goldText : c.goldText),
                        const SizedBox(width: 6),
                        Text(evening ? s.goodEvening : s.goodMorning, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.on)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: app.salawatConfigured ? const _NextReminderHero() : const _NoReminderCard(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text(s.todaysWird, style: TypeScale.title.copyWith(color: c.on)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _MorningCard(app: app)),
                    const SizedBox(width: 12),
                    Expanded(child: _EveningCard(app: app)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _TasbeehCard(app: app)),
                    const SizedBox(width: 12),
                    Expanded(child: _SalawatCard(app: app)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rebuilds itself on every minute change so the time and countdown stay
/// live; settings changes reach it through [AppScope].
class _NextReminderHero extends StatefulWidget {
  const _NextReminderHero();

  @override
  State<_NextReminderHero> createState() => _NextReminderHeroState();
}

class _NextReminderHeroState extends State<_NextReminderHero> {
  Timer? _tick;

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  /// Wakes up just after the next minute boundary, by the app's clock.
  void _scheduleTick(DateTime now) {
    _tick?.cancel();
    final wait = Duration(seconds: 60 - now.second, milliseconds: -now.millisecond);
    _tick = Timer(wait, () {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    _scheduleTick(app.now);
    final next = app.nextReminder;
    final span = (app.activeEnd - app.activeStart).clamp(1, 24 * 60);
    final frac = ((app.minutesNow - app.activeStart) / span).clamp(0.0, 1.0);
    final h24 = next == null ? 0 : (next ~/ 60) % 24;
    return GestureDetector(
      onTap: () => openSalawat(context),
      child: Container(
        height: 196,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: c.isDark ? const [Color(0xFF062A2D), Color(0xFF0B4A4B)] : const [Brand.tealHeroEnd, Brand.tealHeroStart],
          ),
          boxShadow: [BoxShadow(color: c.shadow, blurRadius: 28, offset: const Offset(0, 10))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            const Positioned.fill(child: StarPattern(tile: 44, opacity: .17)),
            const PositionedDirectional(
              end: -34,
              top: -34,
              child: Opacity(
                opacity: .9,
                child: Medallion(size: 150, outer: Brand.goldLeafLight, inner: Brand.goldLeafLight),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.nextReminder, style: const TextStyle(fontSize: 13, height: 20 / 13, fontWeight: FontWeight.w500, color: Brand.goldLeafLight)),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        next == null ? '—' : s.time(next, withPeriod: false),
                        style: const TextStyle(fontSize: 60, height: 66 / 60, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: -.6),
                      ),
                      const SizedBox(width: 8),
                      if (next != null)
                        Text(s.period(h24), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Brand.goldLeafLight)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        next == null ? s.paused : s.inDuration(app.minutesToNextReminder!),
                        style: const TextStyle(fontSize: 15, height: 22 / 15, color: Colors.white),
                      ),
                      Container(
                        width: 4,
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Brand.goldLeafLight),
                      ),
                      Text(s.interval(app.intervalMinutes), style: const TextStyle(fontSize: 15, height: 22 / 15, color: Color(0xFFD5EDE8))),
                    ],
                  ),
                  const Spacer(),
                  LayoutBuilder(builder: (context, box) {
                    return SizedBox(
                      height: 14,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 4,
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), borderRadius: BorderRadius.circular(3)),
                            ),
                          ),
                          PositionedDirectional(
                            start: 0,
                            top: 4,
                            child: Container(
                              width: box.maxWidth * frac,
                              height: 6,
                              decoration: BoxDecoration(color: Brand.goldLeafLight, borderRadius: BorderRadius.circular(3)),
                            ),
                          ),
                          PositionedDirectional(
                            start: box.maxWidth * frac - 7,
                            top: 0,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Brand.goldLeafLight,
                                boxShadow: [BoxShadow(color: Brand.goldLeafLight.withValues(alpha: .3), spreadRadius: 4)],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  DefaultTextStyle(
                    style: const TextStyle(fontFamily: Fonts.ui, fontSize: 12, height: 18 / 12, color: Color(0xFFD5EDE8)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [Text(s.time(app.activeStart)), Text(s.activeHours), Text(s.time(app.activeEnd))],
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

class _NoReminderCard extends StatelessWidget {
  const _NoReminderCard();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    return CustomPaint(
      foregroundPainter: _DashedBorder(color: c.out, radius: 32),
      child: Container(
        height: 196,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(color: c.sc, borderRadius: BorderRadius.circular(32)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(shape: BoxShape.circle, color: c.pric),
              child: Center(child: SakinaIcon(SIcon.bell, size: 28, color: c.onPric)),
            ),
            const SizedBox(height: 6),
            Text(s.noReminderTitle, textAlign: TextAlign.center, style: TypeScale.title.copyWith(color: c.on)),
            Text(s.noReminderBody, textAlign: TextAlign.center, style: TypeScale.bodySmall.copyWith(color: c.onv)),
            const SizedBox(height: 12),
            SakinaButton(
              label: s.setReminder,
              icon: SIcon.plus,
              height: 44,
              fontSize: 15,
              onPressed: () {
                AppScope.read(context).setSalawatEnabled(true);
                openSalawat(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color, required this.radius});
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(.75));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = color;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

/// Shared shape for the four "today's wird" cards.
class _WirdCard extends StatelessWidget {
  const _WirdCard({
    required this.onTap,
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    required this.titleColor,
    required this.subtitleColor,
    this.background,
    this.gradient,
    this.badge,
    this.glow = false,
  });

  final VoidCallback onTap;
  final SIcon icon;
  final Color iconBg, iconFg;
  final String title, subtitle;
  final Color titleColor, subtitleColor;
  final Color? background;
  final Gradient? gradient;
  final Widget? badge;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(Radii.lg);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      height: 164,
      decoration: BoxDecoration(
        color: background,
        gradient: gradient,
        borderRadius: radius,
        boxShadow: glow
            ? [const BoxShadow(color: Brand.goldLeafLight, spreadRadius: 2), BoxShadow(color: Brand.goldLeafLight.withValues(alpha: .35), blurRadius: 30)]
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: iconBg),
                      child: Center(child: SakinaIcon(icon, color: iconFg)),
                    ),
                    ?badge,
                  ],
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(title, maxLines: 2, style: TypeScale.title.copyWith(color: titleColor)),
                    ),
                  ],
                ),
                Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TypeScale.support.copyWith(color: subtitleColor)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MorningCard extends StatelessWidget {
  const _MorningCard({required this.app});
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final total = app.adhkarFor(AdhkarSession.morning).length;
    final done = app.adhkarDone(AdhkarSession.morning);
    final complete = done >= total;
    final dark = c.isDark;
    final title = dark ? const Color(0xFFFBE7B0) : Brand.onGoldLeaf;
    final sub = dark ? const Color(0xFFE0C98F) : const Color(0xFF5C3F10);
    return _WirdCard(
      onTap: () => openAdhkar(context, AdhkarSession.morning),
      gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: dark ? const [Color(0xFF4A3A1C), Color(0xFF2E2412)] : const [Color(0xFFFFE3B0), Color(0xFFFFC98F)],
      ),
      icon: SIcon.sun,
      iconBg: Colors.white.withValues(alpha: dark ? .10 : .55),
      iconFg: dark ? Brand.goldLeafLight : sub,
      title: s.morningAdhkar,
      subtitle: complete ? s.ofToday(done, total) : s.adhkarMeta(total, 5),
      titleColor: title,
      subtitleColor: sub,
      badge: complete
          ? StatusPill(
              label: s.completed,
              icon: SIcon.check,
              background: (dark ? Brand.goldLeafLight : const Color(0xFF8A5A00)).withValues(alpha: .2),
              foreground: dark ? Brand.goldLeafLight : const Color(0xFF5C3F10),
            )
          : ProgressRing(
              size: 44,
              value: done / total,
              color: const Color(0xFF8A5A00),
              track: const Color(0x405C3F10),
              stroke: 5,
              child: Center(
                child: Text('${s.n(done)}/${s.n(total)}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: title)),
              ),
            ),
    );
  }
}

class _EveningCard extends StatelessWidget {
  const _EveningCard({required this.app});
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final total = app.adhkarFor(AdhkarSession.evening).length;
    final done = app.adhkarDone(AdhkarSession.evening);
    final due = app.isEveningNow;
    final complete = done >= total;
    const fg = Color(0xFFF3F6FB);
    return _WirdCard(
      onTap: () => openAdhkar(context, AdhkarSession.evening),
      gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: due && !complete ? const [Color(0xFF256080), Color(0xFF123552)] : const [Color(0xFF1E3A68), Color(0xFF0C1C38)],
      ),
      glow: due && !complete,
      icon: SIcon.moon,
      iconBg: Colors.white.withValues(alpha: .14),
      iconFg: Brand.goldLeafLight,
      title: s.eveningAdhkar,
      subtitle: complete ? s.ofToday(done, total) : due ? s.adhkarMeta(total, 5) : s.startsAt(app.asrMinutes),
      titleColor: fg,
      subtitleColor: due ? const Color(0xFFCFE0EE) : const Color(0xFFC5D0E3),
      badge: complete
          ? StatusPill(label: s.completed, icon: SIcon.check, background: Brand.goldLeafLight.withValues(alpha: .2), foreground: Brand.goldLeafLight)
          : due
              ? StatusPill(label: s.startNow, background: Brand.goldLeafLight, foreground: Brand.onGoldLeaf)
              : StatusPill(label: s.afterAsr, icon: SIcon.clock, background: Colors.white.withValues(alpha: .16), foreground: fg),
    );
  }
}

class _TasbeehCard extends StatelessWidget {
  const _TasbeehCard({required this.app});
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final dark = c.isDark;
    final fg = dark ? c.onPric : c.onPric;
    return _WirdCard(
      onTap: () => openTasbeeh(context),
      background: c.pric,
      icon: SIcon.beads,
      iconBg: Colors.white.withValues(alpha: dark ? .1 : .5),
      iconFg: fg,
      title: s.tasbeeh,
      subtitle: app.tasbeehTodayTotal == 0
          ? s.notStarted
          : s.tasbeehToday(app.tasbeehTodayTotal, 'سبحان الله'),
      titleColor: fg,
      subtitleColor: fg,
    );
  }
}

class _SalawatCard extends StatelessWidget {
  const _SalawatCard({required this.app});
  final AppState app;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final dark = c.isDark;
    final on = app.salawatEnabled;
    return _WirdCard(
      onTap: () => openSalawat(context),
      background: c.goldc,
      icon: SIcon.star,
      iconBg: Colors.white.withValues(alpha: dark ? .1 : .5),
      iconFg: c.onGoldc,
      title: s.salawatTitle,
      subtitle: on ? s.interval(app.intervalMinutes) : s.pausedTapToSet,
      titleColor: c.onGoldc,
      subtitleColor: c.onGoldc,
      badge: on
          ? StatusPill(label: s.active, background: dark ? c.pri : c.pri, foreground: c.onPri)
          : StatusPill(label: s.paused, background: c.sch, foreground: c.onv),
    );
  }
}
