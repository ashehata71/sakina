import 'package:flutter/material.dart';

/// Colour roles from "Design system · colour". Light is Morning, dark is
/// Evening; both share the same role names so components work in either.
@immutable
class SakinaColors extends ThemeExtension<SakinaColors> {
  const SakinaColors({
    required this.bg,
    required this.surf,
    required this.sc,
    required this.sch,
    required this.pri,
    required this.onPri,
    required this.pric,
    required this.onPric,
    required this.gold,
    required this.goldText,
    required this.goldc,
    required this.onGoldc,
    required this.on,
    required this.onv,
    required this.out,
    required this.outv,
    required this.err,
    required this.shadow,
    required this.headerWash,
    required this.isDark,
  });

  final Color bg; // App canvas
  final Color surf; // Cards, sheets
  final Color sc; // Nav bar, inset areas
  final Color sch; // Switch track, pressed
  final Color pri; // Teal: filled buttons, ring, active
  final Color onPri;
  final Color pric; // Selected chip, tonal button
  final Color onPric;
  final Color gold; // Accents, completion
  final Color goldText; // Gold used as text, darker on light for contrast
  final Color goldc; // Highlight blocks
  final Color onGoldc;
  final Color on; // Body text
  final Color onv; // Secondary text
  final Color out; // Controls, 3:1
  final Color outv; // Hairlines, card borders
  final Color err;
  final Color shadow; // Elevation tint
  final Gradient headerWash; // Sunrise (light) or night (dark)
  final bool isDark;

  static const light = SakinaColors(
    bg: Color(0xFFFFF8EC),
    surf: Color(0xFFFFFBF4),
    sc: Color(0xFFFFF1DA),
    sch: Color(0xFFFBE5C2),
    pri: Color(0xFF0B5D56),
    onPri: Color(0xFFFFFFFF),
    pric: Color(0xFFCBEBE2),
    onPric: Color(0xFF00332D),
    gold: Color(0xFFC9972B),
    goldText: Color(0xFF80570A),
    goldc: Color(0xFFFBE7B0),
    onGoldc: Color(0xFF4A3200),
    on: Color(0xFF1F2B29),
    onv: Color(0xFF4C5B58),
    out: Color(0xFF7A8682),
    outv: Color(0xFFE4D6BC),
    err: Color(0xFFB3261E),
    shadow: Color(0x290B5D56),
    headerWash: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFFFDFA3), Color(0xFFFFEBC8), Color(0xFFFFF6E6), Color(0xFFFFF8EC)],
      stops: [0, .34, .70, 1],
    ),
    isDark: false,
  );

  static const dark = SakinaColors(
    bg: Color(0xFF08162B),
    surf: Color(0xFF0D2039),
    sc: Color(0xFF122946),
    sch: Color(0xFF193456),
    pri: Color(0xFF6FD6C5),
    onPri: Color(0xFF00332D),
    pric: Color(0xFF0E5750),
    onPric: Color(0xFFC3F3EA),
    gold: Color(0xFFE8C468),
    goldText: Color(0xFFEACB78),
    goldc: Color(0xFF4F3B0C),
    onGoldc: Color(0xFFFBE7B0),
    on: Color(0xFFE8EEF6),
    onv: Color(0xFFB4C0D3),
    out: Color(0xFF5A6B86),
    outv: Color(0xFF26405F),
    err: Color(0xFFFFB4AB),
    shadow: Color(0x61000000),
    headerWash: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF0C2447), Color(0xFF0A1B36), Color(0xFF08162B)],
      stops: [0, .46, 1],
    ),
    isDark: true,
  );

  @override
  SakinaColors copyWith() => this;

  @override
  SakinaColors lerp(ThemeExtension<SakinaColors>? other, double t) {
    if (other is! SakinaColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return SakinaColors(
      bg: l(bg, other.bg),
      surf: l(surf, other.surf),
      sc: l(sc, other.sc),
      sch: l(sch, other.sch),
      pri: l(pri, other.pri),
      onPri: l(onPri, other.onPri),
      pric: l(pric, other.pric),
      onPric: l(onPric, other.onPric),
      gold: l(gold, other.gold),
      goldText: l(goldText, other.goldText),
      goldc: l(goldc, other.goldc),
      onGoldc: l(onGoldc, other.onGoldc),
      on: l(on, other.on),
      onv: l(onv, other.onv),
      out: l(out, other.out),
      outv: l(outv, other.outv),
      err: l(err, other.err),
      shadow: l(shadow, other.shadow),
      headerWash: t < .5 ? headerWash : other.headerWash,
      isDark: t < .5 ? isDark : other.isDark,
    );
  }
}

/// Fixed brand colours that don't change with the theme.
abstract final class Brand {
  static const goldLeafLight = Color(0xFFF1D58A);
  static const goldLeafPale = Color(0xFFF6E3A6);
  static const goldLeafDeep = Color(0xFFD8A93C);
  static const onGoldLeaf = Color(0xFF3A2600);
  static const tealHeroStart = Color(0xFF0F6F66);
  static const tealHeroEnd = Color(0xFF06403C);
  static const tealMid = Color(0xFF0A4A45);
  static const tealGlow = Color(0xFF2BA295);
  static const night = Color(0xFF08162B);

  /// "Hero · teal": adhkar header, overlay card.
  static const heroTeal = LinearGradient(
    begin: Alignment(-.5, -1),
    end: Alignment(.5, 1),
    colors: [tealHeroStart, tealHeroEnd],
  );

  /// "Gold leaf": count button, celebration.
  static const goldLeaf = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [goldLeafLight, goldLeafDeep],
  );

  static const goldLeafBright = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [goldLeafPale, goldLeafDeep],
  );

  /// "Halo · gold": bubble glow, completion.
  static RadialGradient halo(double opacity, {double stop = .70}) => RadialGradient(
        colors: [goldLeafLight.withValues(alpha: opacity), goldLeafLight.withValues(alpha: 0)],
        stops: [0, stop],
      );
}

extension SakinaThemeX on BuildContext {
  SakinaColors get colors => Theme.of(this).extension<SakinaColors>()!;
}
