import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/chart_constants.dart';
import '../../../../core/constants/coagulation_constants.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/utils/reading_formatter.dart';
import '../../../../core/widgets/tabular_number_text.dart';
import '../../models/coagulation_reading.dart';

/// Recent valid readings with the INR trend chart and the History link.
class RecentReadingsCard extends StatelessWidget {
  const RecentReadingsCard({
    required this.readings,
    required this.baselineInr,
    required this.takingAnticoagulants,
    required this.isSimulatedReadings,
    required this.onHistoryTap,
    super.key,
  });

  final List<CoagulationReading> readings;
  final double baselineInr;
  final bool takingAnticoagulants;
  final bool isSimulatedReadings;
  final VoidCallback onHistoryTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final formatter = const ReadingFormatter();

    return Container(
      padding: EdgeInsets.all(AppDimensions.space16.w),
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.recentReadingsTitle,
                      style: AppTextStyles.titleMd(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: AppDimensions.space4.h),
                    Text(
                      isSimulatedReadings
                          ? AppStrings.recentReadingsMockSubtitle
                          : AppStrings.recentReadingsSubtitle,
                      style: AppTextStyles.bodySm(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppDimensions.space8.w),
              TextButton(
                onPressed: onHistoryTap,
                style: TextButton.styleFrom(
                  foregroundColor: colorScheme.primary,
                  minimumSize: Size(
                    AppDimensions.space4.w,
                    AppDimensions.buttonHeight.h,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: AppDimensions.space8.w,
                  ),
                  textStyle: AppTextStyles.labelLg().copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text(AppStrings.historyLinkLabel),
              ),
            ],
          ),
          SizedBox(height: AppDimensions.space16.h),
          if (readings.isEmpty)
            Text(
              AppStrings.noReadingsYet,
              style: AppTextStyles.bodySm(color: colorScheme.onSurfaceVariant),
            )
          else
            Semantics(
              label:
                  '${AppStrings.chartSemanticsLabel}. '
                  '${formatter.formatInr(readings.last.inr)} '
                  '${AppStrings.inrUnit}.',
              child: SizedBox(
                height: AppDimensions.chartHeight.h,
                child: _InrTrendChart(
                  readings: readings,
                  baselineInr: baselineInr,
                  takingAnticoagulants: takingAnticoagulants,
                  formatter: formatter,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InrTrendChart extends StatelessWidget {
  const _InrTrendChart({
    required this.readings,
    required this.baselineInr,
    required this.takingAnticoagulants,
    required this.formatter,
  });

  final List<CoagulationReading> readings;
  final double baselineInr;
  final bool takingAnticoagulants;
  final ReadingFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColors = StatusColors.of(context);

    final values = readings.map((reading) => reading.inr).toList();
    final lowest = values.reduce(math.min);
    final highest = values.reduce(math.max);
    final dataMin = math.min(lowest, baselineInr);
    final dataMax = math.max(highest, baselineInr);
    var span = dataMax - dataMin;
    if (span < ChartConstants.minimumInrSpan) {
      span = ChartConstants.minimumInrSpan;
    }
    final padding = math.max(
      span * ChartConstants.rangePaddingRatio,
      ChartConstants.minimumRangePadding,
    );
    final minY = math.max(0.0, dataMin - padding);
    final maxY = dataMax + padding;

    final bandMinimum = takingAnticoagulants
        ? CoagulationConstants.anticoagulatedInrMinimum
        : CoagulationConstants.normalInrMinimum;
    final bandMaximum = takingAnticoagulants
        ? CoagulationConstants.anticoagulatedInrMaximum
        : CoagulationConstants.normalInrMaximum;
    final bandStart = math.max(bandMinimum, minY);
    final bandEnd = math.min(bandMaximum, maxY);

    final spots = <FlSpot>[
      for (var i = 0; i < readings.length; i++)
        FlSpot(i.toDouble(), readings[i].inr),
    ];
    final gridInterval = (maxY - minY) / ChartConstants.gridDivisions;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: readings.length <= 1 ? 1 : (readings.length - 1).toDouble(),
        minY: minY,
        maxY: maxY,
        clipData: const FlClipData.all(),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: gridInterval > 0 ? gridInterval : null,
          getDrawingHorizontalLine: (_) => FlLine(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            strokeWidth: AppDimensions.borderWidth.w,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: AppDimensions.chartAxisLabelReservedSize.r,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if ((value - index).abs() > ChartConstants.axisIndexTolerance ||
                    index < 0 ||
                    index >= readings.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  space: AppDimensions.space4.h,
                  child: TabularNumberText(
                    formatter.formatInr(readings[index].inr),
                    style: AppTextStyles.monoSm(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        rangeAnnotations: RangeAnnotations(
          horizontalRangeAnnotations: [
            if (bandStart < bandEnd)
              HorizontalRangeAnnotation(
                y1: bandStart,
                y2: bandEnd,
                color: statusColors.normalContainer,
              ),
          ],
        ),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: baselineInr,
              color: colorScheme.secondary,
              strokeWidth: AppDimensions.borderWidth.w,
              dashArray: ChartConstants.baselineDashPattern,
            ),
          ],
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: colorScheme.primary,
            barWidth: (AppDimensions.borderWidth * 2).w,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                    radius: AppDimensions.space4.r,
                    color: colorScheme.primary,
                    strokeWidth: 0,
                  ),
            ),
            belowBarData: BarAreaData(show: false),
          ),
        ],
      ),
    );
  }
}
