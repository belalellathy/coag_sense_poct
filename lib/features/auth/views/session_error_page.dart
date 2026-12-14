import 'package:auto_route/auto_route.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/failure_messages.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../injection_container.dart';
import '../controllers/auth_session_controller.dart';
import '../controllers/auth_session_state.dart';

@RoutePage()
class SessionErrorPage extends StatelessWidget {
  const SessionErrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final controller = getIt<AuthSessionController>();
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AuthSessionController, AuthSessionState>(
          bloc: controller,
          builder: (context, state) {
            final message = state is AuthSessionError
                ? failureMessage(state.failure)
                : AppStrings.networkError;
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(AppDimensions.pageMargin.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: AppDimensions.buttonHeight.r,
                        height: AppDimensions.buttonHeight.r,
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.cloud_off_outlined,
                          size: AppDimensions.iconLg.r,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    SizedBox(height: AppDimensions.space16.h),
                    Text(
                      AppStrings.appName,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headlineMd(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: AppDimensions.space8.h),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMd(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: AppDimensions.space24.h),
                    FilledButton(
                      onPressed: () => controller.retryResolveSession(),
                      child: const Text(AppStrings.retryAction),
                    ),
                    SizedBox(height: AppDimensions.space8.h),
                    TextButton(
                      onPressed: () => controller.signOut(),
                      child: const Text(AppStrings.signOutAction),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
