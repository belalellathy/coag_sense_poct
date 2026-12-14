import 'package:auto_route/auto_route.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';

@RoutePage()
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppDimensions.pageMargin.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.historyTitle,
                style: theme.textTheme.headlineMedium,
              ),
              SizedBox(height: AppDimensions.space4.h),
              Text(
                AppStrings.phase1Placeholder,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: AppDimensions.space24.h),
              // PHASE 1: Trends card goes here.
              SizedBox(height: AppDimensions.space24.h),

              // Reserved slot for the future insights card between Trends and
              // Measurement Logs. Intentionally empty in Phase 1.

              SizedBox(height: AppDimensions.space24.h),
              // PHASE 1: Measurement Logs go here.
            ],
          ),
        ),
      ),
    );
  }
}
