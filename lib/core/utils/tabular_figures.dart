import 'package:material_ui/material_ui.dart';

/// Adds OpenType tabular figures so digit columns line up in metric readouts
/// and timestamps.
///
/// Source Code Pro is monospaced already, so the feature is a no-op there; the
/// sans-serif faces (Alata, Instrument Sans) apply it when the platform font
/// supports it.
extension TabularFiguresX on TextStyle {
  TextStyle withTabularFigures() {
    final existing = fontFeatures ?? const <FontFeature>[];
    if (existing.contains(const FontFeature.tabularFigures())) {
      return this;
    }
    return copyWith(
      fontFeatures: [...existing, const FontFeature.tabularFigures()],
    );
  }
}
