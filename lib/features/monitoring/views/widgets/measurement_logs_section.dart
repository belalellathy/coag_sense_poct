import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/utils/reading_formatter.dart';
import '../../../../core/widgets/tabular_number_text.dart';
import '../../models/history_entry.dart';
import '../../models/risk_state.dart';
import 'monitor_badge.dart';

/// Measurement Logs header, static rows and the Show more button.
class MeasurementLogsSection extends StatelessWidget {
  const MeasurementLogsSection({
    required this.entries,
    required this.visibleLogCount,
    required this.onShowMore,
    super.key,
  });

  final List<HistoryEntry> entries;
  final int visibleLogCount;
  final VoidCallback onShowMore;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final visible = entries.take(visibleLogCount).toList(growable: false);
    final hasMore = visibleLogCount < entries.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                AppStrings.historyLogsTitle,
                style: AppTextStyles.titleMd(color: colorScheme.onSurface),
              ),
            ),
            SizedBox(width: AppDimensions.space8.w),
            TabularNumberText(
              AppStrings.historyEntriesCount(entries.length),
              style: AppTextStyles.bodySm(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        SizedBox(height: AppDimensions.space12.h),
        for (var i = 0; i < visible.length; i++) ...[
          if (i > 0) SizedBox(height: AppDimensions.space8.h),
          _LogRow(key: ValueKey(visible[i].id), entry: visible[i]),
        ],
        if (hasMore) ...[
          SizedBox(height: AppDimensions.space12.h),
          Center(
            child: TextButton(
              onPressed: onShowMore,
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.primary,
                minimumSize: Size(
                  AppDimensions.buttonHeight.w,
                  AppDimensions.buttonHeight.h,
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimensions.space12.w,
                ),
              ),
              child: const Text(AppStrings.historyShowMore),
            ),
          ),
        ],
      ],
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({required this.entry, super.key});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColors = StatusColors.of(context);
    const formatter = ReadingFormatter();

    final timestamp = formatter.formatTimestamp(entry.timestamp);
    final valueLine = formatter.formatHistoryLogLine(
      ptSeconds: entry.ptSeconds,
      inr: entry.inr,
    );
    final statusLabel = _statusLabel(entry);
    final badgeColors = _badgeColors(entry, colorScheme, statusColors);

    return Semantics(
      container: true,
      label: AppStrings.historyLogRowSemanticsLabel(
        timestamp,
        valueLine,
        statusLabel,
      ),
      child: Container(
        padding: EdgeInsets.all(AppDimensions.space12.w),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
          border: Border.all(
            color: colorScheme.outlineVariant,
            width: AppDimensions.borderWidth.w,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TabularNumberText(
                    timestamp,
                    style: AppTextStyles.monoSm(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: AppDimensions.space4.h),
                  TabularNumberText(
                    valueLine,
                    style: AppTextStyles.bodyMd(color: colorScheme.onSurface),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppDimensions.space8.w),
            MonitorBadge(
              label: statusLabel,
              showDot: true,
              background: badgeColors.background,
              foreground: badgeColors.foreground,
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(HistoryEntry entry) {
    if (!entry.isValid) {
      return AppStrings.statusInvalid;
    }
    return switch (entry.riskState) {
      RiskState.normal => AppStrings.statusNormal,
      RiskState.clotting => AppStrings.statusClottingRisk,
      RiskState.bleeding => AppStrings.statusBleedingRisk,
      null => AppStrings.statusInvalid,
    };
  }

  ({Color background, Color foreground}) _badgeColors(
    HistoryEntry entry,
    ColorScheme colorScheme,
    StatusColors statusColors,
  ) {
    if (!entry.isValid) {
      return (
        background: colorScheme.surfaceContainer,
        foreground: colorScheme.onSurfaceVariant,
      );
    }
    return switch (entry.riskState) {
      RiskState.normal => statusColors.resolve(SemanticStatus.normal),
      RiskState.clotting => statusColors.resolve(SemanticStatus.warning),
      RiskState.bleeding => statusColors.resolve(SemanticStatus.critical),
      null => (
        background: colorScheme.surfaceContainer,
        foreground: colorScheme.onSurfaceVariant,
      ),
    };
  }
}
