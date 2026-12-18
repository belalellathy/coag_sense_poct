import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/utils/motion_utils.dart';
import '../../../../core/constants/app_motion.dart';
import '../../models/risk_state.dart';

/// Status card driven by the latest valid reading's computed risk state.
class CoagulationStatusCard extends StatelessWidget {
  const CoagulationStatusCard({required this.riskState, super.key});

  final RiskState? riskState;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColors = StatusColors.of(context);
    final risk = riskState;
    final visual = risk == null
        ? _emptyVisual(colorScheme)
        : _riskVisual(risk, statusColors);

    return Semantics(
      container: true,
      label: '${AppStrings.statusCardSemanticsLabel}: ${visual.title}',
      child: AnimatedContainer(
        duration: stateChangeDuration(context),
        curve: AppMotion.stateChangeCurve,
        padding: EdgeInsets.all(AppDimensions.space16.w),
        decoration: BoxDecoration(
          color: visual.background,
          borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          border: Border.all(
            color: visual.border,
            width: AppDimensions.borderWidth.w,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  visual.icon,
                  size: AppDimensions.iconMd.r,
                  color: visual.foreground,
                ),
                SizedBox(width: AppDimensions.space8.w),
                Expanded(
                  child: Text(
                    visual.title,
                    style: AppTextStyles.titleMd(color: visual.foreground),
                  ),
                ),
              ],
            ),
            if (visual.copy != null) ...[
              SizedBox(height: AppDimensions.space8.h),
              Text(
                visual.copy!,
                style: AppTextStyles.bodyMd(color: visual.foreground),
              ),
            ],
          ],
        ),
      ),
    );
  }

  _StatusVisual _riskVisual(RiskState risk, StatusColors statusColors) {
    final semantic = switch (risk) {
      RiskState.normal => SemanticStatus.normal,
      RiskState.clotting => SemanticStatus.warning,
      RiskState.bleeding => SemanticStatus.critical,
    };
    final colors = statusColors.resolve(semantic);
    final title = switch (risk) {
      RiskState.normal => AppStrings.statusCardNormalTitle,
      RiskState.clotting => AppStrings.statusCardClottingTitle,
      RiskState.bleeding => AppStrings.statusCardBleedingTitle,
    };
    final copy = switch (risk) {
      RiskState.normal => AppStrings.baselineAlignmentCopy,
      RiskState.clotting => AppStrings.clottingStatusCopy,
      RiskState.bleeding => AppStrings.bleedingStatusCopy,
    };
    final icon = switch (risk) {
      RiskState.normal => Icons.check_circle_outline,
      RiskState.clotting => Icons.trending_up,
      RiskState.bleeding => Icons.warning_amber_rounded,
    };
    return _StatusVisual(
      title: title,
      copy: copy,
      icon: icon,
      background: colors.background,
      foreground: colors.foreground,
      border: colors.foreground,
    );
  }

  _StatusVisual _emptyVisual(ColorScheme colorScheme) {
    return _StatusVisual(
      title: AppStrings.noReadingsYet,
      copy: null,
      icon: Icons.info_outline,
      background: colorScheme.surfaceContainerLow,
      foreground: colorScheme.onSurfaceVariant,
      border: colorScheme.outlineVariant,
    );
  }
}

class _StatusVisual {
  const _StatusVisual({
    required this.title,
    required this.copy,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.border,
  });

  final String title;
  final String? copy;
  final IconData icon;
  final Color background;
  final Color foreground;
  final Color border;
}
