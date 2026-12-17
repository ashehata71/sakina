import 'package:flutter/widgets.dart';

/// Motion tokens from "Animation · motion tokens". One set of names keeps the
/// app feeling like a single hand.
abstract final class Motion {
  // durations
  static const short2 = Duration(milliseconds: 100);
  static const short4 = Duration(milliseconds: 200);
  static const medium2 = Duration(milliseconds: 300);
  static const medium4 = Duration(milliseconds: 400);
  static const long2 = Duration(milliseconds: 500);
  static const extraLong1 = Duration(milliseconds: 900);
  static const extraLong4 = Duration(milliseconds: 1200);
  static const breathe = Duration(milliseconds: 2400);
  static const autoDismiss = Duration(seconds: 12);
  static const reduced = Duration(milliseconds: 120);

  // curves
  static const standard = Cubic(0.2, 0.0, 0.0, 1.0);
  static const decelerate = Cubic(0.05, 0.7, 0.1, 1.0);
  static const accelerate = Cubic(0.3, 0.0, 0.8, 0.15);
  static const easeOutCubic = Curves.easeOutCubic;
  static const easeInOutSine = Curves.easeInOutSine;
  static const easeInOutCubic = Cubic(0.65, 0, 0.35, 1);
  static const easeIn = Cubic(0.42, 0, 1, 1);
  static const easeInOut = Cubic(0.42, 0, 0.58, 1);

  /// Bead slide: settles with a soft ~4 dp overshoot over a 56 dp pitch.
  static const beadSlide = Cubic(0.22, 1.18, 0.36, 1);

  // springs
  static const overlaySpring = SpringDescription(mass: 1, stiffness: 380, damping: 24);
  static const tapSpring = SpringDescription(mass: 1, stiffness: 500, damping: 28);

  /// Reduced motion replaces movement with a 120 ms fade.
  static bool reducedOf(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}
