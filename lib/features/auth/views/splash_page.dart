import 'package:auto_route/auto_route.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import 'widgets/brand_badge.dart';

@RoutePage()
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandBadge(size: 80),
              SizedBox(height: AppDimensions.space16.h),
              Text(
                AppStrings.appName,
                style: AppTextStyles.headlineLg(color: colorScheme.onSurface),
              ),
              SizedBox(height: AppDimensions.space24.h),
              SizedBox(
                width: AppDimensions.iconLg.r,
                height: AppDimensions.iconLg.r,
                child: CircularProgressIndicator(
                  strokeWidth: AppDimensions.borderWidth.w * 2,
                  color: colorScheme.primary,
                  semanticsLabel: AppStrings.splashSemanticsLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
