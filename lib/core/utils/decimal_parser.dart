/// Parses decimal input that may use `.` or `,` as the decimal separator.
///
/// Returns `null` for empty input, non-numeric text, NaN, infinity and
/// non-Latin digits.
abstract final class DecimalParser {
  static final RegExp _validPattern = RegExp(r'^\d+(?:\.\d+)?$');

  static double? parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final normalized = trimmed.replaceAll(',', '.');
    if (!_validPattern.hasMatch(normalized)) {
      return null;
    }
    final value = double.tryParse(normalized);
    if (value == null || !value.isFinite) {
      return null;
    }
    return value;
  }
}
