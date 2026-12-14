import 'package:material_ui/material_ui.dart';

import '../utils/tabular_figures.dart';

/// Text that always renders with tabular figures.
///
/// Use for PT/INR values, deltas, and timestamps so digits align in columns.
class TabularNumberText extends StatelessWidget {
  const TabularNumberText(
    this.data, {
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines,
    super.key,
  });

  final String data;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final resolved =
        style ?? Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    return Text(
      data,
      style: resolved.withTabularFigures(),
      textAlign: textAlign,
      maxLines: maxLines,
    );
  }
}
