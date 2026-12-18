import 'package:flutter/material.dart';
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
import '../overlay/salawat_card.dart';
import '../overlay/salawat_overlay.dart';
import 'interval_picker.dart';

class SalawatSettingsScreen extends StatelessWidget {
  const SalawatSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    final on = app.salawatEnabled;
    final next = app.nextReminder;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SakinaAppBar(
              title: s.salawatTitle,
              leading: SakinaIconButton(icon: SIcon.back, tooltip: s.back, onPressed: () => Navigator.of(context).maybePop()),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 40 + MediaQuery.paddingOf(context).bottom),
                children: [
                  SectionCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        IconTile(icon: SIcon.star, background: on ? c.goldc : c.sch, foreground: on ? c.onGoldc : c.onv),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.salawatReminder, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, height: 24 / 17, color: c.on)),
                              Text(
                                on && next != null ? s.salawatOnNext(next) : s.stopped,
                                style: TypeScale.support.copyWith(color: c.onv),
                              ),
                            ],
                          ),
                        ),
                        SakinaSwitch(value: on, onChanged: app.setSalawatEnabled, label: s.salawatReminder),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AnimatedSwitcher(
                    duration: Motion.medium2,
                    switchInCurve: Motion.decelerate,
                    switchOutCurve: Motion.accelerate,
                    child: on ? const _Enabled(key: ValueKey('on')) : const _Disabled(key: ValueKey('off')),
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

class _Disabled extends StatelessWidget {
  const _Disabled({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    final styleName = switch (app.overlayStyle) {
      OverlayStyle.bubble => s.styleBubbleLong,
      OverlayStyle.card => s.styleCard,
      OverlayStyle.banner => s.styleBanner,
    };
    Widget row(SIcon icon, String title, String value, bool divider) => Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(border: divider ? Border(top: BorderSide(color: c.outv)) : null),
          child: Row(
            children: [
              SakinaIcon(icon, color: c.out),
              const SizedBox(width: 14),
              Expanded(child: Text(title, style: TextStyle(fontSize: 16, height: 24 / 16, color: c.on))),
              Text(value, style: TextStyle(fontSize: 14, color: c.onv)),
            ],
          ),
        );
    return Column(
      children: [
        Opacity(
          opacity: .5,
          child: IgnorePointer(
            child: SectionCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Column(
                children: [
                  row(SIcon.clock, s.frequency, s.interval(app.intervalMinutes), false),
                  row(SIcon.sun, s.activeHours, '${s.hourShort(app.activeStart ~/ 60)} – ${s.hourShort(app.activeEnd ~/ 60)}', true),
                  row(SIcon.cal, s.days, s.daysShort(app.days.length), true),
                  row(SIcon.vol, s.sound, s.calmTone, true),
                  row(SIcon.layers, s.appearance, styleName, true),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(shape: BoxShape.circle, color: c.sc),
                child: Center(child: SakinaIcon(SIcon.bell, size: 30, color: c.onv)),
              ),
              const SizedBox(height: 14),
              Text(s.reminderStopped, style: TextStyle(fontSize: 20, height: 30 / 20, fontWeight: FontWeight.w600, color: c.on)),
              const SizedBox(height: 8),
              Text(s.reminderStoppedBody, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 24 / 15, color: c.onv)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Enabled extends StatelessWidget {
  const _Enabled({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    final hoursMode = app.intervalMinutes >= 60 && app.intervalMinutes % 60 == 0;
    final shown = hoursMode ? app.intervalMinutes ~/ 60 : app.intervalMinutes;
    const presets = [15, 30, 60, 120];

    return Column(
      children: [
        // Live preview.
        SectionCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.livePreview, style: TypeScale.cardTitle.copyWith(color: c.on)),
                        Text(s.livePreviewBody, style: TypeScale.support.copyWith(color: c.onv)),
                      ],
                    ),
                  ),
                  SakinaButton(
                    label: s.tryNow,
                    icon: SIcon.play,
                    kind: ButtonKind.tonal,
                    height: 44,
                    fontSize: 14,
                    onPressed: () => SalawatOverlay.show(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const _PreviewFrame(),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Frequency.
        SectionCard(
          child: Column(
            children: [
              SectionHeading(s.frequency, subtitle: s.frequencyBody),
              SakinaSegmented(
                selected: hoursMode ? 1 : 0,
                options: [SegmentOption(s.minutes), SegmentOption(s.hours)],
                onChanged: (i) => app.setInterval(i == 1 ? 60 : 30),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SakinaIconButton(
                      icon: SIcon.minus,
                      tooltip: s.decrease,
                      size: 52,
                      background: c.pric,
                      foreground: c.onPric,
                      onPressed: () => app.setInterval(app.intervalMinutes - (hoursMode ? 60 : 5)),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () async {
                        final v = await showIntervalPicker(context, app.intervalMinutes);
                        if (v != null) app.setInterval(v);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: Column(
                          children: [
                            Text(s.every, style: TextStyle(fontSize: 14, height: 20 / 14, color: c.onv)),
                            Text(s.n(shown), style: TextStyle(fontSize: 54, height: 60 / 54, fontWeight: FontWeight.w600, color: c.pri)),
                            Text(
                              hoursMode ? s.hoursWord(shown) : s.minutesWord(shown),
                              style: TextStyle(fontSize: 15, height: 20 / 15, fontWeight: FontWeight.w500, color: c.on),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SakinaIconButton(
                      icon: SIcon.plus,
                      tooltip: s.increase,
                      size: 52,
                      background: c.pric,
                      foreground: c.onPric,
                      onPressed: () => app.setInterval(app.intervalMinutes + (hoursMode ? 60 : 5)),
                    ),
                  ],
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in presets)
                    SakinaChip(
                      label: p == 60 ? s.oneHour : p == 120 ? s.twoHours : s.minutesShort(p),
                      selected: app.intervalMinutes == p,
                      height: 40,
                      onTap: () => app.setInterval(p),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Active hours.
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeading(s.activeHours, subtitle: s.activeHoursBody),
              Row(
                children: [
                  Expanded(child: _TimeTile(label: s.from, minutes: app.activeStart, onPick: (m) => app.setActiveHours(m, app.activeEnd))),
                  const SizedBox(width: 10),
                  Expanded(child: _TimeTile(label: s.to, minutes: app.activeEnd, onPick: (m) => app.setActiveHours(app.activeStart, m))),
                ],
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: HourRangeSlider(start: app.activeStart, end: app.activeEnd, onChanged: app.setActiveHours),
              ),
              const SizedBox(height: 8),
              DefaultTextStyle(
                style: TextStyle(fontFamily: Fonts.ui, fontSize: 12, height: 18 / 12, color: c.onv),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [for (final h in [0, 6, 12, 18, 24]) Text(s.hourShort(h))],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                s.activeSummary((app.activeEnd - app.activeStart) ~/ 60, app.remindersPerDay),
                style: TextStyle(fontSize: 13, height: 20 / 13, fontWeight: FontWeight.w500, color: c.goldText),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Days.
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeading(s.days),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 7; i++) _DayToggle(index: i, selected: app.days.contains(i), onTap: () => app.toggleDay(i)),
                ],
              ),
              const SizedBox(height: 12),
              Text(s.daysSummary(app.days.length), style: TypeScale.support.copyWith(color: c.onv)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Sound and vibration.
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeading(s.soundAndVibration),
              Transform.translate(
                offset: const Offset(0, -6),
                child: Column(
                  children: [
                    SettingRow(
                      title: s.reminderSound,
                      subtitle: s.soundLevel((app.reminderVolume * 100).round()),
                      trailing: SakinaSwitch(value: app.salawatSoundOn, onChanged: app.setSalawatSound, label: s.reminderSound),
                    ),
                    SettingRow(
                      title: s.tone,
                      subtitle: s.softBell,
                      divider: true,
                      trailing: SakinaIcon(SIcon.chevEnd, size: 22, color: c.onv),
                      onTap: () => SystemSound.play(SystemSoundType.alert),
                    ),
                    SettingRow(
                      title: s.vibration,
                      subtitle: s.vibrationTwice,
                      divider: true,
                      trailing: SakinaSwitch(value: app.salawatVibrationOn, onChanged: app.setSalawatVibration, label: s.vibration),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Appearance.
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeading(s.appearance, subtitle: s.appearanceBody),
              Row(
                children: [
                  for (final (i, st) in OverlayStyle.values.indexed) ...[
                    if (i > 0) const SizedBox(width: 11),
                    Expanded(
                      child: _StyleOption(
                        style: st,
                        selected: app.overlayStyle == st,
                        onTap: () => app.setOverlayStyle(st),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (app.overlaySupported) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: c.pric, borderRadius: BorderRadius.circular(22)),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(text: app.overlayGranted ? s.overlayOnNote : s.overlayOffNote, style: const TextStyle(fontWeight: FontWeight.w600)),
                      TextSpan(text: app.overlayGranted ? s.overlayOnNoteBody : s.overlayOffNoteBody),
                    ]),
                    style: TextStyle(fontSize: 14, height: 22 / 14, color: c.onPric),
                  ),
                ),
                SakinaButton(
                  label: s.manage,
                  kind: ButtonKind.text,
                  height: 40,
                  fontSize: 14,
                  // Android has no API to revoke it, so this opens the same settings page either way.
                  onPressed: app.requestOverlay,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({required this.label, required this.minutes, required this.onPick});
  final String label;
  final int minutes;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    return Material(
      color: c.sc,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: (minutes ~/ 60) % 24, minute: minutes % 60));
          if (t != null) onPick(t.hour * 60 + t.minute);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, height: 18 / 12, color: c.onv)),
              Text(s.time(minutes), style: TextStyle(fontSize: 20, height: 28 / 20, fontWeight: FontWeight.w600, color: c.on)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two-thumb range over the day, 30-minute steps. Fills from the start edge.
class HourRangeSlider extends StatelessWidget {
  const HourRangeSlider({super.key, required this.start, required this.end, required this.onChanged});
  final int start;
  final int end;
  final void Function(int start, int end) onChanged;

  static const _day = 24 * 60;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      int toMinutes(double dx) {
        var f = (dx / w).clamp(0.0, 1.0);
        if (rtl) f = 1 - f;
        return ((f * _day) / 30).round() * 30;
      }

      void move(double dx, {required bool first}) {
        final m = toMinutes(dx);
        if (first) {
          final ns = m.clamp(0, end - 60);
          if (ns != start) onChanged(ns, end);
        } else {
          final ne = m.clamp(start + 60, _day);
          if (ne != end) onChanged(start, ne);
        }
      }

      bool? dragFirst;
      Widget thumb(int m) => PositionedDirectional(
            start: w * m / _day - 14,
            top: 0,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.pri,
                boxShadow: [BoxShadow(color: c.surf, spreadRadius: 4), BoxShadow(color: c.shadow, blurRadius: 6, offset: const Offset(0, 2))],
              ),
            ),
          );

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (d) {
          final m = toMinutes(d.localPosition.dx);
          dragFirst = (m - start).abs() <= (m - end).abs();
        },
        onHorizontalDragUpdate: (d) => move(d.localPosition.dx, first: dragFirst ?? true),
        onTapDown: (d) {
          final m = toMinutes(d.localPosition.dx);
          move(d.localPosition.dx, first: (m - start).abs() <= (m - end).abs());
        },
        child: SizedBox(
          height: 28,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 10,
                child: Container(height: 8, decoration: BoxDecoration(color: c.pric, borderRadius: BorderRadius.circular(4))),
              ),
              PositionedDirectional(
                start: w * start / _day,
                top: 10,
                child: Container(
                  width: w * (end - start) / _day,
                  height: 8,
                  decoration: BoxDecoration(color: c.pri, borderRadius: BorderRadius.circular(4)),
                ),
              ),
              thumb(start),
              thumb(end),
            ],
          ),
        ),
      );
    });
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({required this.index, required this.selected, required this.onTap});
  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final friday = index == 6;
    return Semantics(
      toggled: selected,
      label: s.dayNames[index],
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 44,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: Motion.short4,
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? c.pri : Colors.transparent,
                  border: selected ? null : Border.all(color: c.out, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    s.dayInitials[index],
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: selected ? c.onPri : c.onv),
                  ),
                ),
              ),
              if (friday) PositionedDirectional(top: -4, end: -2, child: StarMark(size: 16, color: c.gold)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StyleOption extends StatelessWidget {
  const _StyleOption({required this.style, required this.selected, required this.onTap});
  final OverlayStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final (title, sub) = switch (style) {
      OverlayStyle.bubble => (s.styleBubble, s.styleBubbleSub),
      OverlayStyle.card => (s.styleCard, s.styleCardSub),
      OverlayStyle.banner => (s.styleBanner, s.styleBannerSub),
    };
    Widget line(double top, {double? width, double h = 6, double opacity = 1}) => Positioned(
          left: 10,
          right: width == null ? 10 : null,
          top: top,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: width,
            child: Opacity(
              opacity: opacity,
              child: Container(height: h, decoration: BoxDecoration(color: c.outv, borderRadius: BorderRadius.circular(h / 2))),
            ),
          ),
        );
    return Semantics(
      selected: selected,
      button: true,
      label: '$title, $sub',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: Motion.short4,
              height: 100,
              decoration: BoxDecoration(
                color: c.sc,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: selected ? c.pri : c.outv, width: selected ? 2 : 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  line(12),
                  Positioned(
                    left: 10,
                    top: 24,
                    width: 50,
                    child: Container(height: 6, decoration: BoxDecoration(color: c.outv, borderRadius: BorderRadius.circular(3))),
                  ),
                  line(40, h: 22, opacity: .6),
                  ...switch (style) {
                    OverlayStyle.bubble => [
                        PositionedDirectional(
                          end: 8,
                          top: 44,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const RadialGradient(
                                center: Alignment(-.32, -.44),
                                colors: [Brand.tealGlow, Color(0xFF0B5D56), Brand.tealHeroEnd],
                                stops: [0, .6, 1],
                              ),
                              boxShadow: [
                                const BoxShadow(color: Brand.goldLeafLight, spreadRadius: 1.5),
                                BoxShadow(color: Brand.goldLeafLight.withValues(alpha: .7), blurRadius: 12),
                              ],
                            ),
                          ),
                        ),
                      ],
                    OverlayStyle.card => [
                        Positioned(
                          left: 8,
                          right: 8,
                          bottom: 8,
                          height: 36,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: Brand.heroTeal,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [BoxShadow(color: Brand.goldLeafLight.withValues(alpha: .5), spreadRadius: 1)],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 30,
                          right: 30,
                          bottom: 22,
                          child: Container(
                            height: 5,
                            decoration: BoxDecoration(color: Brand.goldLeafLight.withValues(alpha: .9), borderRadius: BorderRadius.circular(3)),
                          ),
                        ),
                      ],
                    OverlayStyle.banner => [
                        Positioned(
                          left: 6,
                          right: 6,
                          top: 6,
                          height: 22,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: Brand.heroTeal,
                              borderRadius: BorderRadius.circular(11),
                              boxShadow: [BoxShadow(color: Brand.goldLeafLight.withValues(alpha: .5), spreadRadius: 1)],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 24,
                          right: 24,
                          top: 15,
                          child: Container(height: 4, decoration: BoxDecoration(color: Brand.goldLeafLight, borderRadius: BorderRadius.circular(2))),
                        ),
                      ],
                  },
                  if (selected)
                    PositionedDirectional(
                      start: 6,
                      bottom: 6,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: c.pri),
                        child: Center(child: SakinaIcon(SIcon.check, size: 14, color: c.onPri, strokeWidth: 2.4)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(fontSize: 13, height: 18 / 13, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: c.on)),
            Text(sub, style: TextStyle(fontSize: 11, height: 16 / 11, color: c.onv)),
          ],
        ),
      ),
    );
  }
}

/// A dark "other app" with the reminder card resting on it at 80%.
class _PreviewFrame extends StatefulWidget {
  const _PreviewFrame();

  @override
  State<_PreviewFrame> createState() => _PreviewFrameState();
}

class _PreviewFrameState extends State<_PreviewFrame> {
  final _full = const AlwaysStoppedAnimation<double>(1);
  final _remaining = const AlwaysStoppedAnimation<double>(.62);

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    Widget fakeRow(double o, double w1, double w2) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFF243044), borderRadius: BorderRadius.circular(18)),
          child: Row(
            children: [
              Opacity(
                opacity: o,
                child: Container(width: 56, height: 56, decoration: BoxDecoration(color: const Color(0xFF4B6A9B), borderRadius: BorderRadius.circular(14))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FractionallySizedBox(widthFactor: w1, child: Container(height: 10, decoration: BoxDecoration(color: const Color(0xFF3A475C), borderRadius: BorderRadius.circular(5)))),
                    const SizedBox(height: 8),
                    FractionallySizedBox(widthFactor: w2, child: Container(height: 8, color: const Color(0x993A475C))),
                  ],
                ),
              ),
            ],
          ),
        );
    return Container(
      height: 214,
      decoration: BoxDecoration(color: const Color(0xFF141B26), borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 30,
            child: Container(
              color: const Color(0xFF1F2937),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Container(width: 24, height: 24, decoration: BoxDecoration(color: const Color(0xFF3A475C), borderRadius: BorderRadius.circular(6))),
                  const SizedBox(width: 12),
                  Container(width: 120, height: 12, decoration: BoxDecoration(color: const Color(0xFF3A475C), borderRadius: BorderRadius.circular(6))),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 40,
            child: Column(children: [fakeRow(1, .7, .9), fakeRow(.88, .64, .82), fakeRow(.76, .58, .74)]),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x0D08162B), Color(0x8C08162B)],
                ),
              ),
            ),
          ),
          Positioned(
            top: 6,
            left: 0,
            right: 0,
            child: Center(
              child: Transform.scale(
                scale: .8,
                alignment: Alignment.topCenter,
                child: IgnorePointer(
                  child: Container(
                    width: 342,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: overlayCardGradient,
                      boxShadow: [
                        const BoxShadow(color: Color(0x6B000000), blurRadius: 40, offset: Offset(0, 18)),
                        BoxShadow(color: Brand.goldLeafLight.withValues(alpha: .4), spreadRadius: 1.5),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SalawatCardContent(
                      count: app.salawatToday,
                      remaining: _remaining,
                      textIn: _full,
                      countPop: _full,
                      fontSize: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
