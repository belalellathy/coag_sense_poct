import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Small rounded badge with optional leading dot.
class MonitorBadge extends StatelessWidget {
  const MonitorBadge({
    required this.label,
    required this.background,
    required this.foreground,
    this.showDot = false,
    super.key,
  });

  final String label;
  final Color background;
  final Color foreground;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.space8.w,
        vertical: AppDimensions.space4.h,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: AppDimensions.space4.w,
              height: AppDimensions.space4.w,
              decoration: BoxDecoration(
                color: foreground,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: AppDimensions.space4.w),
          ],
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.labelSm(color: foreground),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}
