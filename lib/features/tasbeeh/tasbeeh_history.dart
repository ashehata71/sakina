import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/theme.dart';
import '../../widgets/controls.dart';
import '../../widgets/layout.dart';
import '../../widgets/sakina_icon.dart';

class TasbeehHistoryScreen extends StatelessWidget {
  const TasbeehHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    final empty = app.sessions.isEmpty && app.weekCounts.every((x) => x == 0);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SakinaAppBar(
              title: s.history,
              leading: SakinaIconButton(icon: SIcon.back, tooltip: s.back, onPressed: () => Navigator.of(context).maybePop()),
              actions: [
                if (!empty)
                  PopupMenuButton<int>(
                    tooltip: s.more,
                    color: c.surf,
                    icon: SakinaIcon(SIcon.dots, color: c.on),
                    onSelected: (_) {
                      app.clearHistory();
                      app.weekCounts.fillRange(0, 7, 0);
                    },
                    itemBuilder: (_) => [PopupMenuItem(value: 0, child: Text(s.clearHistory))],
                  ),
              ],
            ),
            Expanded(child: empty ? const _Empty() : const _History()),
          ],
        ),
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    final week = app.weekCounts;
    final maxCount = math.max(1, week.reduce(math.max));
    final today = app.todayWeekIndex;
    final now = app.now;
    final todaySessions = app.sessions.where((x) => DateUtils.isSameDay(x.at, now)).toList();
    final yesterday = now.subtract(const Duration(days: 1));
    final ySessions = app.sessions.where((x) => DateUtils.isSameDay(x.at, yesterday)).toList();
    // The live, unsaved session counts as today's first row.
    final live = app.tasbeehCount > 0
        ? TasbeehSession(dhikr: tasbeehAdhkar[app.tasbeehDhikr].text, count: app.tasbeehCount, target: app.tasbeehTarget, at: now)
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        SectionCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(s.thisWeek, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.on)),
                  Text(s.weekTotal(week.fold(0, (a, b) => a + b)), style: TextStyle(fontSize: 14, color: c.onv)),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Column(
                        children: [
                          SizedBox(
                            height: 96,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: week[i] / maxCount),
                                duration: const Duration(milliseconds: 600),
                                curve: Curves.easeOutCubic,
                                builder: (_, v, _) => Container(
                                  width: 24,
                                  height: math.max(6, 92 * v),
                                  decoration: BoxDecoration(
                                    color: i == today ? c.pri : c.pric,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            s.dayInitials[i],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: i == today ? FontWeight.w600 : FontWeight.w500,
                              color: i == today ? c.on : c.onv,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (live != null || todaySessions.isNotEmpty) ...[
                _GroupLabel(s.today),
                for (final (i, x) in [?live, ...todaySessions].indexed) ...[
                  if (i > 0) Divider(height: 1, color: c.outv),
                  _SessionRow(session: x, live: identical(x, live)),
                ],
              ],
              if (ySessions.isNotEmpty) ...[
                const SizedBox(height: 10),
                _GroupLabel(s.yesterday),
                for (final (i, x) in ySessions.indexed) ...[
                  if (i > 0) Divider(height: 1, color: c.outv),
                  _SessionRow(session: x),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.colors.goldText, letterSpacing: .26),
      );
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, this.live = false});
  final TasbeehSession session;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final complete = session.complete;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          ProgressRing(
            size: 48,
            value: session.count / session.target,
            color: c.gold,
            track: c.outv,
            stroke: 5,
            child: complete ? Center(child: SakinaIcon(SIcon.check, size: 20, color: c.gold, strokeWidth: 2.6)) : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session.dhikr, textDirection: TextDirection.rtl, style: TextStyle(fontFamily: Fonts.naskh, fontSize: 21, height: 30 / 21, color: c.on)),
                Text(
                  complete ? s.time(session.at.hour * 60 + session.at.minute) : s.incompleteSession,
                  style: TypeScale.support.copyWith(color: c.onv),
                ),
              ],
            ),
          ),
          Text(
            '${s.n(session.count)} / ${s.n(session.target)}',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: complete ? c.on : c.goldText),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(40, 0, 40, 80),
        child: Column(
          children: [
            Container(
              width: 240,
              height: 240,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(shape: BoxShape.circle, color: c.sc),
              child: CustomPaint(painter: _BeadRing(c)),
            ),
            Text(s.noHistory, style: TextStyle(fontSize: 24, height: 34 / 24, fontWeight: FontWeight.w700, color: c.on)),
            const SizedBox(height: 8),
            Text(s.noHistoryBody, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 26 / 16, color: c.onv)),
            const SizedBox(height: 24),
            SakinaButton(
              label: s.startTasbeeh,
              icon: SIcon.play,
              height: 52,
              fontSize: 17,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// A loop of beads, the last one gold.
class _BeadRing extends CustomPainter {
  _BeadRing(this.c);
  final SakinaColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    const n = 14;
    final r = size.width * .32;
    canvas.drawCircle(centre, r, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = c.gold.withValues(alpha: .6));
    for (var i = 0; i < n; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / n;
      final p = centre + Offset(math.cos(a), math.sin(a)) * r;
      canvas.drawCircle(p, i == 0 ? 13 : 9, Paint()..color = i == 0 ? c.gold : c.pri.withValues(alpha: .35 + .5 * (i / n)));
    }
  }

  @override
  bool shouldRepaint(_BeadRing old) => old.c != c;
}
