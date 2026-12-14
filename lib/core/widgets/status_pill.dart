import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import '../theme/status_colors.dart';

/// Fully rounded pill showing a coagulation status.
///
/// Colours come from [StatusColors] in the theme, so the semantic palette is
/// never hardcoded at the call site.
class StatusPill extends StatelessWidget {
  const StatusPill({required this.status, required this.label, super.key});

  final SemanticStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = StatusColors.of(context).resolve(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.space12.w,
        vertical: AppDimensions.space4.h,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill.r),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSm(color: colors.foreground),
      ),
    );
  }
}
