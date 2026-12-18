import 'package:material_ui/material_ui.dart';

/// Motion tokens for the whole app (120ms state changes, 220ms enter,
/// 150ms exit). Only transform, opacity, and color may be animated.
abstract final class AppMotion {
  /// State changes such as selected pill colours or pressed states.
  static const Duration stateChange = Duration(milliseconds: 120);
  static const Curve stateChangeCurve = Curves.easeOut;

  /// Surfaces entering the viewport.
  static const Duration surfaceEnter = Duration(milliseconds: 220);
  static const Curve surfaceEnterCurve = Cubic(0.2, 0, 0, 1);

  /// Surfaces leaving the viewport.
  static const Duration surfaceExit = Duration(milliseconds: 150);
  static const Curve surfaceExitCurve = Cubic(0.3, 0, 1, 1);

  /// Gentle opacity pulse for the live sync dot.
  static const Duration livePulse = Duration(seconds: 2);
}
