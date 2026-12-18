import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/reading_formatter.dart';
import '../../../../core/widgets/tabular_number_text.dart';
import 'connection_status_pill.dart';

/// History title, patient baseline line and connection pill.
class HistoryHeader extends StatelessWidget {
  const HistoryHeader({
    required this.fullName,
    required this.baselinePt,
    required this.baselineInr,
    required this.isConnected,
    super.key,
  });

  final String fullName;
  final double baselinePt;
  final double baselineInr;
  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const formatter = ReadingFormatter();
    final subtitle = AppStrings.historyBaselineSubtitle(
      fullName,
      formatter.formatPtBaseline(baselinePt),
      formatter.formatInr(baselineInr),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.historyTitle,
                style: AppTextStyles.headlineLg(color: colorScheme.onSurface),
              ),
              SizedBox(height: AppDimensions.space4.h),
              TabularNumberText(
                subtitle,
                style: AppTextStyles.bodySm(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: AppDimensions.space8.w),
        ConnectionStatusPill(
          isConnected: isConnected,
          connectedLabel: AppStrings.historyConnectionSynced,
        ),
      ],
    );
  }
}
