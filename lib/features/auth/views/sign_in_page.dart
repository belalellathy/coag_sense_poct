import 'package:auto_route/auto_route.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';

@RoutePage()
class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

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
              SizedBox(height: AppDimensions.space24.h),
              Text(AppStrings.appName, style: theme.textTheme.displayLarge),
              SizedBox(height: AppDimensions.space8.h),
              Text(
                AppStrings.appSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: AppDimensions.space24.h),
              Text(
                AppStrings.signInTitle,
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
              // PHASE 1 TEMPORARY: removed in Phase 2 when the auth guard is added
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      context.router.push(const CreateAccountRoute()),
                  child: const Text(AppStrings.goToCreateAccount),
                ),
              ),
              SizedBox(height: AppDimensions.space12.h),
              // PHASE 1 TEMPORARY: removed in Phase 2 when the auth guard is added
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () =>
                      context.router.push(const MainShellRoute()),
                  child: const Text(AppStrings.goToMainShell),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
