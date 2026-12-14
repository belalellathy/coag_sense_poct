import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Design-system typography, exposed by design-system name.
///
/// Sizes are applied in `.sp`. `height` is the design lineHeight divided by its
/// fontSize. Alata ships a single weight (400); the heavier declared weights are
/// synthesized by the platform.
abstract final class AppTextStyles {
  // display-lg: Alata 36 / w700 / lh 42 / ls -0.5
  static TextStyle displayLg({Color? color}) => GoogleFonts.alata(
    fontSize: 36.sp,
    fontWeight: FontWeight.w700,
    height: 42 / 36,
    letterSpacing: -0.5,
    color: color,
  );

  // display-lg-mobile: Alata 28 / w700 / lh 34 / ls -0.25
  static TextStyle displayLgMobile({Color? color}) => GoogleFonts.alata(
    fontSize: 28.sp,
    fontWeight: FontWeight.w700,
    height: 34 / 28,
    letterSpacing: -0.25,
    color: color,
  );

  // headline-lg: Alata 24 / w600 / lh 30 / ls -0.2
  static TextStyle headlineLg({Color? color}) => GoogleFonts.alata(
    fontSize: 24.sp,
    fontWeight: FontWeight.w600,
    height: 30 / 24,
    letterSpacing: -0.2,
    color: color,
  );

  // headline-md: Alata 20 / w600 / lh 26 / ls 0
  static TextStyle headlineMd({Color? color}) => GoogleFonts.alata(
    fontSize: 20.sp,
    fontWeight: FontWeight.w600,
    height: 26 / 20,
    letterSpacing: 0,
    color: color,
  );

  // title-md: Instrument Sans 16 / w600 / lh 22
  static TextStyle titleMd({Color? color}) => GoogleFonts.instrumentSans(
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
    height: 22 / 16,
    color: color,
  );

  // body-md: Instrument Sans 14 / w400 / lh 20
  static TextStyle bodyMd({Color? color}) => GoogleFonts.instrumentSans(
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    color: color,
  );

  // body-sm: Instrument Sans 12 / w400 / lh 18
  static TextStyle bodySm({Color? color}) => GoogleFonts.instrumentSans(
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    height: 18 / 12,
    color: color,
  );

  // label-lg: Instrument Sans 14 / w600 / lh 20 / ls 0.1
  static TextStyle labelLg({Color? color}) => GoogleFonts.instrumentSans(
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
    letterSpacing: 0.1,
    color: color,
  );

  // label-sm: Instrument Sans 11 / w600 / lh 16 / ls 0.3
  static TextStyle labelSm({Color? color}) => GoogleFonts.instrumentSans(
    fontSize: 11.sp,
    fontWeight: FontWeight.w600,
    height: 16 / 11,
    letterSpacing: 0.3,
    color: color,
  );

  // mono-sm: Source Code Pro 12 / w500 / lh 16 / ls 0
  static TextStyle monoSm({Color? color}) => GoogleFonts.sourceCodePro(
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0,
    color: color,
  );

  /// Text theme mapping. The 390px target viewport uses `display-lg-mobile`
  /// for [TextTheme.displayLarge]; `display-lg` stays available by name.
  static TextTheme textTheme() {
    final headlineLgStyle = headlineLg();
    final headlineMdStyle = headlineMd();
    final titleMdStyle = titleMd();
    final bodyMdStyle = bodyMd();
    final bodySmStyle = bodySm();
    final labelLgStyle = labelLg();
    final labelSmStyle = labelSm();
    return TextTheme(
      displayLarge: displayLgMobile(),
      displayMedium: displayLg(),
      displaySmall: headlineLgStyle,
      headlineLarge: headlineLgStyle,
      headlineMedium: headlineMdStyle,
      headlineSmall: titleMdStyle,
      titleLarge: titleMdStyle,
      titleMedium: titleMdStyle,
      titleSmall: labelLgStyle,
      bodyLarge: bodyMdStyle,
      bodyMedium: bodyMdStyle,
      bodySmall: bodySmStyle,
      labelLarge: labelLgStyle,
      labelMedium: labelSmStyle,
      labelSmall: labelSmStyle,
    );
  }
}
