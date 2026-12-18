import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Calm inline error banner that keeps last good History data visible.
class HistoryErrorBanner extends StatelessWidget {
  const HistoryErrorBanner({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(AppDimensions.space12.w),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
        border: Border.all(
          color: colorScheme.error,
          width: AppDimensions.borderWidth.w,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            size: AppDimensions.iconSm.r,
            color: colorScheme.onErrorContainer,
          ),
          SizedBox(width: AppDimensions.space8.w),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySm(color: colorScheme.onErrorContainer),
            ),
          ),
          SizedBox(width: AppDimensions.space8.w),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.error,
              minimumSize: Size(
                AppDimensions.space4.w,
                AppDimensions.buttonHeight.h,
              ),
              padding: EdgeInsets.symmetric(horizontal: AppDimensions.space8.w),
            ),
            child: const Text(AppStrings.retryAction),
          ),
        ],
      ),
    );
  }
}
