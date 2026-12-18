import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/motion.dart';
import '../../theme/theme.dart';
import '../../widgets/controls.dart';
import '../../widgets/layout.dart';
import '../../widgets/sakina_icon.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          SakinaAppBar(title: s.navSettings, height: 72),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              children: [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeading(s.language, subtitle: s.languageBody),
                      SakinaSegmented(
                        height: 48,
                        selected: app.isArabic ? 0 : 1,
                        options: const [SegmentOption('العربية'), SegmentOption('English')],
                        onChanged: (i) => app.setLanguage(i == 0 ? 'ar' : 'en'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeading(s.theme),
                      Row(
                        children: [
                          for (final (i, p) in ThemePref.values.indexed) ...[
                            if (i > 0) const SizedBox(width: 11),
                            Expanded(child: _ThemeOption(pref: p, selected: app.themePref == p, onTap: () => app.setThemePref(p))),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(s.themeAutoNote, style: TypeScale.support.copyWith(color: c.onv)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeading(s.sound),
                      Transform.translate(
                        offset: const Offset(0, -6),
                        child: Column(
                          children: [
                            SettingRow(
                              icon: SIcon.vol,
                              title: s.reminderSounds,
                              subtitle: s.reminderSoundsBody,
                              trailing: SakinaSwitch(value: app.reminderSoundsOn, onChanged: app.setReminderSounds, label: s.reminderSounds),
                            ),
                            AnimatedOpacity(
                              duration: Motion.short4,
                              opacity: app.reminderSoundsOn ? 1 : .4,
                              child: IgnorePointer(
                                ignoring: !app.reminderSoundsOn,
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                                  child: SakinaSlider(value: app.reminderVolume, onChanged: app.setReminderVolume, semanticLabel: s.reminderSounds),
                                ),
                              ),
                            ),
                            SettingRow(
                              icon: SIcon.bell,
                              title: s.tone,
                              subtitle: s.softBell,
                              divider: true,
                              trailing: SakinaIcon(SIcon.chevEnd, size: 22, color: c.onv),
                              onTap: () => SystemSound.play(SystemSoundType.alert),
                            ),
                            SettingRow(
                              icon: SIcon.vib,
                              title: s.touchHaptics,
                              subtitle: s.touchHapticsBody,
                              divider: true,
                              trailing: SakinaSwitch(value: app.hapticsOn, onChanged: app.setHaptics, label: s.touchHaptics),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeading(s.adhkarTextSize),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: SakinaSlider(
                          value: app.textStep.toDouble(),
                          steps: 4,
                          onChanged: (v) => app.setTextStep(v.round()),
                          semanticLabel: s.adhkarTextSize,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (var i = 0; i < 4; i++)
                            Text(
                              s.sizeSteps[i],
                              style: TextStyle(
                                fontSize: 12,
                                height: 18 / 12,
                                fontWeight: i == app.textStep ? FontWeight.w600 : FontWeight.w500,
                                color: i == app.textStep ? c.on : c.onv,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AnimatedSize(
                        duration: Motion.short4,
                        curve: Motion.standard,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                          decoration: BoxDecoration(color: c.sc, borderRadius: BorderRadius.circular(20)),
                          child: Text(
                            'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: AdhkarSteps.style(app.textStep, c.on),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      SettingRow(
                        icon: SIcon.globe,
                        title: s.showTranslation,
                        subtitle: s.belowEachDhikr,
                        trailing: SakinaSwitch(value: app.showTranslation, onChanged: app.setShowTranslation, label: s.showTranslation),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  child: SettingRow(
                    icon: SIcon.pin,
                    title: s.prayerTimes,
                    subtitle: app.hasPrayerLocation ? s.fajrAndAsr(app.fajrMinutes, app.asrMinutes) : s.approximateTimes,
                    trailing: SakinaButton(
                      label: app.hasPrayerLocation ? s.updateLocation : s.useMyLocation,
                      kind: ButtonKind.tonal,
                      height: 36,
                      fontSize: 14,
                      onPressed: app.requestLocation,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  child: SettingRow(
                    icon: SIcon.info,
                    title: s.about,
                    trailing: Row(
                      children: [
                        Text(s.version, style: TextStyle(fontSize: 13, color: c.onv)),
                        const SizedBox(width: 8),
                        SakinaIcon(SIcon.chevEnd, size: 22, color: c.onv),
                      ],
                    ),
                    onTap: () => showAboutDialog(context: context, applicationName: s.appName, applicationVersion: '1.0'),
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

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({required this.pref, required this.selected, required this.onTap});
  final ThemePref pref;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    const light = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFE3B0), Color(0xFFFFF8EC)]);
    const dark = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF12294A), Color(0xFF08162B)]);
    final label = switch (pref) {
      ThemePref.light => s.themeLight,
      ThemePref.dark => s.themeDark,
      ThemePref.auto => s.themeAuto,
    };
    final isDark = pref == ThemePref.dark;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: Motion.short4,
              height: 84,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: selected ? c.pri : c.outv, width: selected ? 2 : 1.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: isDark ? dark : light))),
                  if (pref == ThemePref.auto)
                    const Positioned.fill(
                      child: FractionallySizedBox(
                        alignment: AlignmentDirectional.centerEnd,
                        widthFactor: .5,
                        child: DecoratedBox(decoration: BoxDecoration(gradient: dark)),
                      ),
                    ),
                  Positioned(
                    left: 10,
                    right: 10,
                    top: 12,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF6FD6C5) : const Color(0xFF0B5D56).withValues(alpha: pref == ThemePref.auto ? .9 : 1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    top: 26,
                    child: Container(
                      width: 40,
                      height: 6,
                      decoration: BoxDecoration(color: isDark ? const Color(0xFF3A5276) : const Color(0xFFD9C9A8), borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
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
            Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, height: 18 / 13, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: c.on)),
          ],
        ),
      ),
    );
  }
}
