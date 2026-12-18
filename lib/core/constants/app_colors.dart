import 'package:material_ui/material_ui.dart';

/// Design-system color tokens.
///
/// This is the only place raw color values live. Everything else (theme,
/// widgets, semantic status extension) references these tokens.
abstract final class AppColors {
  // Brand / primary
  static const Color primary = Color(0xFF005C55);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFCCFBF1);
  static const Color onPrimaryContainer = Color(0xFF134E4A);

  // Secondary
  static const Color secondary = Color(0xFF0369A1);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFE0F2FE);
  static const Color onSecondaryContainer = Color(0xFF0C4A6E);

  // Tertiary
  static const Color tertiary = Color(0xFF475569);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFE2E8F0);
  static const Color onTertiaryContainer = Color(0xFF1E293B);

  // Error
  static const Color error = Color(0xFFB91C1C);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onErrorContainer = Color(0xFF7F1D1D);

  // Surfaces / backgrounds
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF8FAFC);
  static const Color surfaceContainer = Color(0xFFF1F5F9);
  static const Color surfaceContainerHigh = Color(0xFFE2E8F0);
  static const Color surfaceContainerHighest = Color(0xFFCBD5E1);
  static const Color surfaceDim = Color(0xFFE2E8F0);

  // Content
  static const Color onBackground = Color(0xFF0F172A);
  static const Color onSurface = Color(0xFF0F172A);
  static const Color onSurfaceVariant = Color(0xFF475569);

  // Lines
  static const Color outline = Color(0xFF64748B);
  static const Color outlineVariant = Color(0xFFCBD5E1);

  // Inverse
  static const Color inverseSurface = Color(0xFF0F172A);
  static const Color onInverseSurface = Color(0xFFF8FAFC);
  static const Color inversePrimary = Color(0xFF5EEAD4);

  // Elevation artifacts
  static const Color shadow = Color(0xFF0F172A);
  static const Color scrim = Color(0xFF0F172A);
  static const double subtleShadowOpacity = 0.08;
  static const double gridLineOpacity = 0.5;

  // Semantic status colors — reserved exclusively for coagulation status and
  // therapeutic-range indicators. Never use these for generic UI states.
  static const Color statusNormal = Color(0xFF15803D);
  static const Color statusNormalContainer = Color(0xFFDCFCE7);
  static const Color onStatusNormalContainer = Color(0xFF14532D);

  static const Color statusWarning = Color(0xFFB45309);
  static const Color statusWarningContainer = Color(0xFFFEF3C7);
  static const Color onStatusWarningContainer = Color(0xFF78350F);

  static const Color statusCritical = Color(0xFFB91C1C);
  static const Color statusCriticalContainer = Color(0xFFFEE2E2);
  static const Color onStatusCriticalContainer = Color(0xFF7F1D1D);
}
