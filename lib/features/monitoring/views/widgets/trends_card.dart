import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_motion.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/chart_constants.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/utils/motion_utils.dart';
import '../../../../core/utils/reading_formatter.dart';
import '../../../../core/utils/tabular_figures.dart';
import '../../../../core/widgets/tabular_number_text.dart';
import '../../models/chart_point.dart';
import '../../models/history_chart_data.dart';
import '../../models/history_filter.dart';
import '../../models/history_metric.dart';
import '../../models/history_state.dart';

/// Trends card with metric toggle, filter tabs and the chart.
class TrendsCard extends StatelessWidget {
  const TrendsCard({
    required this.status,
    required this.selectedFilter,
    required this.selectedMetric,
    required this.chartData,
    required this.onFilterSelected,
    required this.onMetricSelected,
    super.key,
  });

  final HistoryStatus status;
  final HistoryFilter selectedFilter;
  final HistoryMetric selectedMetric;
  final HistoryChartData? chartData;
  final ValueChanged<HistoryFilter> onFilterSelected;
  final ValueChanged<HistoryMetric> onMetricSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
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
            children: [
              Expanded(
                child: Text(
                  AppStrings.historyTrendsTitle,
                  style: AppTextStyles.titleMd(color: colorScheme.onSurface),
                ),
              ),
              _MetricToggle(
                selectedMetric: selectedMetric,
                onSelected: onMetricSelected,
              ),
            ],
          ),
          SizedBox(height: AppDimensions.space12.h),
          _FilterTabs(
            selectedFilter: selectedFilter,
            onSelected: onFilterSelected,
          ),
          SizedBox(height: AppDimensions.space16.h),
          _ChartArea(
            status: status,
            selectedMetric: selectedMetric,
            chartData: chartData,
          ),
        ],
      ),
    );
  }
}

class _MetricToggle extends StatelessWidget {
  const _MetricToggle({required this.selectedMetric, required this.onSelected});

  final HistoryMetric selectedMetric;
  final ValueChanged<HistoryMetric> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MetricToggleItem(
          label: AppStrings.historyMetricPt,
          selected: selectedMetric == HistoryMetric.pt,
          onTap: () => onSelected(HistoryMetric.pt),
        ),
        SizedBox(width: AppDimensions.space4.w),
        _MetricToggleItem(
          label: AppStrings.inrLabel,
          selected: selectedMetric == HistoryMetric.inr,
          onTap: () => onSelected(HistoryMetric.inr),
        ),
      ],
    );
  }
}

class _MetricToggleItem extends StatelessWidget {
  const _MetricToggleItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill.r),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: AppDimensions.buttonHeight.h,
            minWidth: AppDimensions.buttonHeight.w,
          ),
          child: AnimatedContainer(
            duration: stateChangeDuration(context),
            curve: AppMotion.stateChangeCurve,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: AppDimensions.space12.w),
            decoration: BoxDecoration(
              color: selected
                  ? colorScheme.primaryContainer
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppDimensions.radiusPill.r),
            ),
            child: Text(
              label,
              style: AppTextStyles.labelSm(
                color: selected
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterTabs extends StatelessWidget {
  const _FilterTabs({required this.selectedFilter, required this.onSelected});

  final HistoryFilter selectedFilter;
  final ValueChanged<HistoryFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(AppDimensions.space4.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: _FilterTab(
              label: AppStrings.historyFilterDay,
              selected: selectedFilter == HistoryFilter.day,
              onTap: () => onSelected(HistoryFilter.day),
            ),
          ),
          Expanded(
            child: _FilterTab(
              label: AppStrings.historyFilterWeek,
              selected: selectedFilter == HistoryFilter.week,
              onTap: () => onSelected(HistoryFilter.week),
            ),
          ),
          Expanded(
            child: _FilterTab(
              label: AppStrings.historyFilterMonth,
              selected: selectedFilter == HistoryFilter.month,
              onTap: () => onSelected(HistoryFilter.month),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radius10.r),
        child: AnimatedContainer(
          duration: stateChangeDuration(context),
          curve: AppMotion.stateChangeCurve,
          height: AppDimensions.buttonHeight.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? colorScheme.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radius10.r),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(
                        alpha: AppColors.subtleShadowOpacity,
                      ),
                      blurRadius: AppDimensions.space4.r,
                      offset: Offset(0, AppDimensions.borderWidth.h),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: AppTextStyles.labelSm(
              color: selected
                  ? colorScheme.onSurface
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartArea extends StatelessWidget {
  const _ChartArea({
    required this.status,
    required this.selectedMetric,
    required this.chartData,
  });

  final HistoryStatus status;
  final HistoryMetric selectedMetric;
  final HistoryChartData? chartData;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final data = chartData;
    if (data == null || data.points.isEmpty) {
      if (status == HistoryStatus.loading) {
        return SizedBox(
          height: AppDimensions.historyChartHeight.h,
          child: Center(
            child: SizedBox(
              width: AppDimensions.iconLg.w,
              height: AppDimensions.iconLg.w,
              child: CircularProgressIndicator(
                strokeWidth: (AppDimensions.borderWidth * 2).w,
                color: colorScheme.primary,
              ),
            ),
          ),
        );
      }
      return SizedBox(
        height: AppDimensions.historyChartHeight.h,
        child: Center(
          child: Text(
            AppStrings.historyNoReadings,
            style: AppTextStyles.bodySm(color: colorScheme.onSurfaceVariant),
          ),
        ),
      );
    }
    return _HistoryLineChart(chartData: data, metric: selectedMetric);
  }
}

class _HistoryLineChart extends StatefulWidget {
  const _HistoryLineChart({required this.chartData, required this.metric});

  final HistoryChartData chartData;
  final HistoryMetric metric;

  @override
  State<_HistoryLineChart> createState() => _HistoryLineChartState();
}

class _HistoryLineChartState extends State<_HistoryLineChart> {
  static const ReadingFormatter _formatter = ReadingFormatter();
  ChartPoint? _selectedPoint;

  @override
  void didUpdateWidget(covariant _HistoryLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.chartData != oldWidget.chartData ||
        widget.metric != oldWidget.metric) {
      _selectedPoint = null;
    }
  }

  void _onTouch(FlTouchEvent event, LineTouchResponse? response) {
    if (event is! FlTapUpEvent) {
      return;
    }
    final spots = response?.lineBarSpots;
    if (spots == null || spots.isEmpty) {
      if (_selectedPoint != null) {
        setState(() => _selectedPoint = null);
      }
      return;
    }
    final spot = spots.first;
    ChartPoint? matched;
    for (final point in widget.chartData.points) {
      if (point.x == spot.x && point.y == spot.y) {
        matched = point;
        break;
      }
    }
    if (matched != _selectedPoint) {
      setState(() => _selectedPoint = matched);
    }
  }

  double _yFraction(double value) {
    final range = widget.chartData.yMax - widget.chartData.yMin;
    if (range <= 0) {
      return ChartConstants.midpointFraction;
    }
    return ((widget.chartData.yMax - value) / range).clamp(
      ChartConstants.fractionMin,
      ChartConstants.fractionMax,
    );
  }

  bool _bandLabelFits(HistoryChartData data) {
    final minimum = data.normalBandMin;
    final maximum = data.normalBandMax;
    if (minimum == null || maximum == null) {
      return false;
    }
    final total = data.yMax - data.yMin;
    if (total <= 0) {
      return false;
    }
    final top = math.min(maximum, data.yMax);
    final bottom = math.max(minimum, data.yMin);
    final overlap = top - bottom;
    if (overlap <= 0) {
      return false;
    }
    return overlap / total >= ChartConstants.minimumBandLabelFraction;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColors = StatusColors.of(context);
    final data = widget.chartData;
    final metricLabel = widget.metric == HistoryMetric.inr
        ? AppStrings.inrLabel
        : AppStrings.historyMetricPt;

    return Semantics(
      container: true,
      label: AppStrings.historyChartSemanticsLabel(
        metricLabel,
        data.points.length,
      ),
      child: SizedBox(
        height: AppDimensions.historyChartHeight.h,
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final plotHeight = constraints.maxHeight;
                  final maxTop = math.max(
                    0.0,
                    plotHeight - AppDimensions.historyChartLabelHeight.h,
                  );
                  final bandVisible =
                      widget.metric == HistoryMetric.inr &&
                      data.hasNormalBand &&
                      _bandLabelFits(data);
                  final bandTop = bandVisible
                      ? math.min(data.normalBandMax!, data.yMax)
                      : 0.0;
                  final bandTopOffset =
                      (_yFraction(bandTop) * plotHeight +
                              AppDimensions.space4.h)
                          .clamp(0.0, maxTop)
                          .toDouble();
                  final baselineTopOffset =
                      (_yFraction(data.baseline) * plotHeight -
                              AppDimensions.space8.h)
                          .clamp(0.0, maxTop)
                          .toDouble();

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: LineChart(
                          LineChartData(
                            minX: data.xMin,
                            maxX: data.xMax,
                            minY: data.yMin,
                            maxY: data.yMax,
                            clipData: const FlClipData.all(),
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: data.yTickInterval,
                              getDrawingHorizontalLine: (_) => FlLine(
                                color: colorScheme.outlineVariant.withValues(
                                  alpha: AppColors.gridLineOpacity,
                                ),
                                strokeWidth: AppDimensions.borderWidth.w,
                              ),
                            ),
                            titlesData: FlTitlesData(
                              leftTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: AppDimensions
                                      .chartLeftAxisReservedWidth
                                      .w,
                                  interval: data.yTickInterval,
                                  getTitlesWidget: (value, meta) {
                                    final matches = data.yTicks.any(
                                      (tick) =>
                                          (tick - value).abs() <=
                                          (data.yTickInterval ?? 1).abs() *
                                              ChartConstants.axisIndexTolerance,
                                    );
                                    if (!matches) {
                                      return const SizedBox.shrink();
                                    }
                                    return SideTitleWidget(
                                      meta: meta,
                                      space: AppDimensions.space4.w,
                                      child: TabularNumberText(
                                        _formatter.formatAxisTick(value),
                                        style: AppTextStyles.monoSm(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              bottomTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                            lineTouchData: LineTouchData(
                              enabled: true,
                              handleBuiltInTouches: false,
                              touchSpotThreshold:
                                  ChartConstants.touchSpotThreshold,
                              touchCallback: _onTouch,
                            ),
                            rangeAnnotations: RangeAnnotations(
                              horizontalRangeAnnotations: [
                                if (data.hasNormalBand)
                                  HorizontalRangeAnnotation(
                                    y1: data.normalBandMin!,
                                    y2: data.normalBandMax!,
                                    color: statusColors.normalContainer,
                                  ),
                              ],
                            ),
                            extraLinesData: ExtraLinesData(
                              horizontalLines: [
                                HorizontalLine(
                                  y: data.baseline,
                                  color: colorScheme.secondary,
                                  strokeWidth: AppDimensions.borderWidth.w,
                                  dashArray: ChartConstants.baselineDashPattern,
                                ),
                              ],
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: [
                                  for (final point in data.points)
                                    FlSpot(point.x, point.y),
                                ],
                                isCurved: false,
                                color: colorScheme.primary,
                                barWidth: (AppDimensions.borderWidth * 2).w,
                                dotData: FlDotData(
                                  show: true,
                                  getDotPainter:
                                      (spot, percent, barData, index) =>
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
                        ),
                      ),
                      if (bandVisible)
                        Positioned(
                          left:
                              AppDimensions.chartLeftAxisReservedWidth.w +
                              AppDimensions.space4.w,
                          top: bandTopOffset,
                          child: Text(
                            AppStrings.historyNormalBandLabel,
                            style: AppTextStyles.labelSm(
                              color: statusColors.onNormalContainer,
                            ),
                          ),
                        ),
                      Positioned(
                        right: AppDimensions.space4.w,
                        top: baselineTopOffset,
                        child: Text(
                          AppStrings.historyBaselineLabel,
                          style: AppTextStyles.labelSm(
                            color: colorScheme.secondary,
                          ),
                        ),
                      ),
                      if (_selectedPoint != null)
                        Positioned(
                          top: AppDimensions.space4.h,
                          left:
                              _xFraction(_selectedPoint!) <=
                                  ChartConstants.midpointFraction
                              ? AppDimensions.chartLeftAxisReservedWidth.w +
                                    AppDimensions.space4.w
                              : null,
                          right:
                              _xFraction(_selectedPoint!) >
                                  ChartConstants.midpointFraction
                              ? AppDimensions.space4.w
                              : null,
                          child: _ChartTooltip(point: _selectedPoint!),
                        ),
                    ],
                  );
                },
              ),
            ),
            SizedBox(height: AppDimensions.space4.h),
            Padding(
              padding: EdgeInsets.only(
                left: AppDimensions.chartLeftAxisReservedWidth.w,
              ),
              child: Row(
                children: [
                  for (final tick in data.xTicks)
                    Expanded(
                      child: TabularNumberText(
                        tick.label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: AppTextStyles.monoSm(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _xFraction(ChartPoint point) {
    final range = widget.chartData.xMax - widget.chartData.xMin;
    if (range <= 0) {
      return ChartConstants.midpointFraction;
    }
    return ((point.x - widget.chartData.xMin) / range).clamp(
      ChartConstants.fractionMin,
      ChartConstants.fractionMax,
    );
  }
}

class _ChartTooltip extends StatelessWidget {
  const _ChartTooltip({required this.point});

  final ChartPoint point;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const formatter = ReadingFormatter();
    final entry = point.entry;
    final inrText = entry.inr == null
        ? AppStrings.emptyValue
        : formatter.formatInr(entry.inr!);
    final text =
        '${formatter.formatTimestamp(entry.timestamp)}\n'
        '${AppStrings.ptLabel} ${formatter.formatPt(entry.ptSeconds)}\n'
        '${AppStrings.inrLabel} $inrText';
    return Container(
      key: const Key('history-chart-tooltip'),
      constraints: BoxConstraints(
        maxWidth: AppDimensions.historyTooltipMaxWidth.w,
      ),
      padding: EdgeInsets.all(AppDimensions.space8.w),
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface,
        borderRadius: BorderRadius.circular(AppDimensions.radius10.r),
      ),
      child: TabularNumberText(
        text,
        style: AppTextStyles.monoSm(color: colorScheme.onInverseSurface)
            .withTabularFigures(),
      ),
    );
  }
}
