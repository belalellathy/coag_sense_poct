import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/tabular_number_text.dart';

/// One PT or INR readout card. Values are rendered exactly as the controller
/// and formatter provide them.
class MetricReadoutCard extends StatelessWidget {
  const MetricReadoutCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.caption,
    required this.semanticsLabel,
    this.badge,
    this.delta,
    super.key,
  });

  final String label;
  final String value;

  /// Unit shown next to the value; empty when the metric has no unit.
  final String unit;
  final String caption;
  final String semanticsLabel;
  final Widget? badge;
  final String? delta;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final deltaText = delta;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: semanticsLabel,
      child: Container(
        padding: EdgeInsets.all(AppDimensions.space12.w),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          border: Border.all(
            color: colorScheme.outlineVariant,
            width: AppDimensions.borderWidth.w,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppDimensions.space8.w,
              runSpacing: AppDimensions.space4.h,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  label,
                  style: AppTextStyles.labelSm(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                ?badge,
              ],
            ),
            SizedBox(height: AppDimensions.space12.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  TabularNumberText(
                    value,
                    style: AppTextStyles.displayLgMobile(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  if (unit.isNotEmpty) ...[
                    SizedBox(width: AppDimensions.space4.w),
                    Text(
                      unit,
                      style: AppTextStyles.bodySm(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: AppDimensions.space4.h),
            Text(
              caption,
              style: AppTextStyles.bodySm(color: colorScheme.onSurfaceVariant),
            ),
            if (deltaText != null) ...[
              const Spacer(),
              SizedBox(height: AppDimensions.space8.h),
              Divider(
                height: AppDimensions.borderWidth.h,
                thickness: AppDimensions.borderWidth.w,
                color: colorScheme.outlineVariant,
              ),
              SizedBox(height: AppDimensions.space8.h),
              TabularNumberText(
                deltaText,
                style: AppTextStyles.monoSm(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
