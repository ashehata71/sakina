import 'package:flutter/material.dart';

import 'colors.dart';

/// Font families: Plex for UI, Amiri for adhkar text, Aref Ruqaa for the
/// salawat and short display titles.
abstract final class Fonts {
  static const ui = 'IBMPlexSansArabic';
  static const naskh = 'Amiri';
  static const ruqaa = 'ArefRuqaa';
}

/// Shape tokens (dp).
abstract final class Radii {
  static const xs = 12.0;
  static const sm = 16.0;
  static const md = 24.0;
  static const lg = 28.0;
  static const xl = 36.0;
}

/// UI type scale (sp). Line heights are expressed as multipliers.
abstract final class TypeScale {
  static const display = TextStyle(fontSize: 32, height: 40 / 32, fontWeight: FontWeight.w700);
  static const headline = TextStyle(fontSize: 24, height: 32 / 24, fontWeight: FontWeight.w600);
  static const appBar = TextStyle(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w600);
  static const title = TextStyle(fontSize: 18, height: 26 / 18, fontWeight: FontWeight.w600);
  static const cardTitle = TextStyle(fontSize: 17, height: 26 / 17, fontWeight: FontWeight.w600);
  static const body = TextStyle(fontSize: 16, height: 26 / 16, fontWeight: FontWeight.w400);
  static const bodySmall = TextStyle(fontSize: 14, height: 22 / 14, fontWeight: FontWeight.w400);
  static const label = TextStyle(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600);
  static const support = TextStyle(fontSize: 13, height: 20 / 13, fontWeight: FontWeight.w400);
  static const caption = TextStyle(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w500);
}

/// Adhkar text size steps (settings slider): size / line height.
abstract final class AdhkarSteps {
  static const sizes = [22.0, 26.0, 30.0, 36.0];
  static const lineHeights = [40.0, 48.0, 58.0, 66.0];

  static TextStyle style(int step, Color color) => TextStyle(
        fontFamily: Fonts.naskh,
        fontSize: sizes[step],
        height: lineHeights[step] / sizes[step],
        color: color,
      );
}

ThemeData buildTheme(SakinaColors c) {
  final brightness = c.isDark ? Brightness.dark : Brightness.light;
  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF0B5D56), brightness: brightness).copyWith(
    primary: c.pri,
    onPrimary: c.onPri,
    primaryContainer: c.pric,
    onPrimaryContainer: c.onPric,
    tertiary: c.gold,
    tertiaryContainer: c.goldc,
    onTertiaryContainer: c.onGoldc,
    surface: c.bg,
    onSurface: c.on,
    onSurfaceVariant: c.onv,
    surfaceContainerLowest: c.surf,
    surfaceContainer: c.sc,
    surfaceContainerHigh: c.sch,
    outline: c.out,
    outlineVariant: c.outv,
    error: c.err,
  );
  final text = Typography.material2021(platform: TargetPlatform.android)
      .englishLike
      .apply(fontFamily: Fonts.ui, bodyColor: c.on, displayColor: c.on);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: Fonts.ui,
    textTheme: text.copyWith(
      displaySmall: TypeScale.display.copyWith(color: c.on),
      headlineSmall: TypeScale.headline.copyWith(color: c.on),
      titleMedium: TypeScale.title.copyWith(color: c.on),
      bodyLarge: TypeScale.body.copyWith(color: c.on),
      bodyMedium: TypeScale.bodySmall.copyWith(color: c.on),
      labelLarge: TypeScale.label.copyWith(color: c.on),
      labelSmall: TypeScale.caption.copyWith(color: c.onv),
    ),
    scaffoldBackgroundColor: c.bg,
    splashFactory: InkSparkle.splashFactory,
    extensions: [c],
  );
}
