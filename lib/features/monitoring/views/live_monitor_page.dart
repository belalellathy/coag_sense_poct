import 'package:auto_route/auto_route.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/status_colors.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../core/widgets/tabular_number_text.dart';
import '../../../injection_container.dart';
import '../../auth/controllers/auth_session_controller.dart';
import 'main_shell_page.dart';

@RoutePage()
class LiveMonitorPage extends StatelessWidget {
  const LiveMonitorPage({super.key});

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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.liveMonitorTitle,
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.tabsRouter.setActiveIndex(
                      MainTab.history.index,
                    ),
                    child: const Text(AppStrings.historyLinkLabel),
                  ),
                  // TEMPORARY: testing sign-out; replace with a Profile/Settings
                  // view.
                  IconButton(
                    onPressed: () => getIt<AuthSessionController>().signOut(),
                    tooltip: AppStrings.signOutAction,
                    icon: const Icon(Icons.logout),
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.space4.h),
              Text(
                AppStrings.phase1Placeholder,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: AppDimensions.space24.h),
              // PHASE 1 TEMPORARY: sample readout used to verify the theme;
              // replaced by the live measurement card in Phase 4.
              Card(
                child: Padding(
                  padding: EdgeInsets.all(AppDimensions.space16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.latestReadingLabel,
                        style: AppTextStyles.labelSm(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: AppDimensions.space8.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          TabularNumberText(
                            '13.2',
                            style: AppTextStyles.displayLgMobile(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          SizedBox(width: AppDimensions.space4.w),
                          Text(
                            AppStrings.secondsUnit,
                            style: AppTextStyles.bodySm(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppDimensions.space4.h),
                      // Sample timestamp; real readings format with `intl`.
                      TabularNumberText(
                        'Dec 7, 2026 • 04:15 PM',
                        style: AppTextStyles.monoSm(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: AppDimensions.space16.h),
                      // Status semantics: warning = clotting risk,
                      // critical = bleeding risk.
                      Wrap(
                        spacing: AppDimensions.space8.w,
                        runSpacing: AppDimensions.space8.h,
                        children: const [
                          StatusPill(
                            status: SemanticStatus.normal,
                            label: AppStrings.statusNormal,
                          ),
                          StatusPill(
                            status: SemanticStatus.warning,
                            label: AppStrings.statusClottingRisk,
                          ),
                          StatusPill(
                            status: SemanticStatus.critical,
                            label: AppStrings.statusBleedingRisk,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
