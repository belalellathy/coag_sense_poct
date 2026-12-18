/// Raw design-pixel values from the design system.
///
/// Apply `.w` (horizontal), `.h` (vertical), `.r` (radii / square icon sizes) or
/// `.sp` (font sizes) at the usage site; never store scaled values here.
abstract final class AppDimensions {
  /// Design canvas the layouts were drawn on.
  static const double designWidth = 390;
  static const double designHeight = 844;

  // Spacing scale
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;

  // Page margin
  static const double pageMargin = 16;

  // Corner radii
  static const double radius6 = 6;
  static const double radius10 = 10;
  static const double radius12 = 12;
  static const double radius16 = 16;
  static const double radius20 = 20;
  static const double radiusPill = 9999;

  // Icon sizes
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;

  // Strokes
  static const double borderWidth = 1;

  // Component sizing
  static const double buttonHeight = 48;
  static const double navItemHeight = 48;
  static const double bottomNavVerticalPadding = 8;

  // Chart
  static const double chartHeight = 160;
  static const double chartAxisLabelReservedSize = 24;
  static const double historyChartHeight = 200;
  static const double chartLeftAxisReservedWidth = 36;
  static const double historyTooltipMaxWidth = 170;
  static const double historyChartLabelHeight = 20;
}
