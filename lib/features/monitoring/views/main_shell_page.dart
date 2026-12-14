import 'package:auto_route/auto_route.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_motion.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/motion_utils.dart';

/// Tab order for the shell; keep in sync with [MainShellPage]'s routes.
enum MainTab { liveMonitor, history }

@RoutePage()
class MainShellPage extends StatelessWidget {
  const MainShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoTabsScaffold(
      routes: const [LiveMonitorRoute(), HistoryRoute()],
      animationDuration: respectReducedMotion(
        context,
        AppMotion.surfaceEnter,
      ),
      animationCurve: AppMotion.surfaceEnterCurve,
      bottomNavigationBuilder: (context, tabsRouter) {
        return _MainBottomNav(
          activeIndex: tabsRouter.activeIndex,
          onSelected: tabsRouter.setActiveIndex,
        );
      },
    );
  }
}

class _MainBottomNav extends StatelessWidget {
  const _MainBottomNav({required this.activeIndex, required this.onSelected});

  final int activeIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: colorScheme.outlineVariant,
            width: AppDimensions.borderWidth.w,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppDimensions.space12.w,
            vertical: AppDimensions.bottomNavVerticalPadding.h,
          ),
          child: Row(
            children: [
              Expanded(
                child: _NavDestination(
                  icon: Icons.monitor_heart_outlined,
                  label: AppStrings.liveMonitorTabLabel,
                  selected: activeIndex == MainTab.liveMonitor.index,
                  onTap: () => onSelected(MainTab.liveMonitor.index),
                ),
              ),
              SizedBox(width: AppDimensions.space8.w),
              Expanded(
                child: _NavDestination(
                  icon: Icons.history,
                  label: AppStrings.historyTabLabel,
                  selected: activeIndex == MainTab.history.index,
                  onTap: () => onSelected(MainTab.history.index),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavDestination extends StatelessWidget {
  const _NavDestination({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final contentColor = selected
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill.r),
        child: AnimatedContainer(
          duration: stateChangeDuration(context),
          curve: AppMotion.stateChangeCurve,
          height: AppDimensions.navItemHeight.h,
          decoration: BoxDecoration(
            color: selected ? colorScheme.primaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radiusPill.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: AppDimensions.iconMd.r, color: contentColor),
              SizedBox(width: AppDimensions.space4.w),
              Text(label, style: AppTextStyles.labelSm(color: contentColor)),
            ],
          ),
        ),
      ),
    );
  }
}
