import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/error/failure_messages.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/status_colors.dart';
import '../../../core/utils/reading_formatter.dart';
import '../../../core/widgets/tabular_number_text.dart';
import '../../../injection_container.dart';
import '../../auth/controllers/auth_session_controller.dart';
import '../../auth/controllers/auth_session_state.dart';
import '../controllers/live_monitor_controller.dart';
import '../models/live_monitor_state.dart';
import '../models/risk_state.dart';
import 'main_shell_page.dart';
import 'widgets/coagulation_status_card.dart';
import 'widgets/connection_status_pill.dart';
import 'widgets/metric_readout_card.dart';
import 'widgets/monitor_badge.dart';
import 'widgets/recent_readings_card.dart';
import 'widgets/sensor_info_banner.dart';

@RoutePage()
class LiveMonitorPage extends StatelessWidget {
  const LiveMonitorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sessionState = getIt<AuthSessionController>().state;
    if (sessionState is! AuthSessionAuthenticated) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return BlocProvider(
      create: (_) => getIt<LiveMonitorController>(
        param1: sessionState.user,
        param2: sessionState.profile,
      ),
      child: const _LiveMonitorView(),
    );
  }
}

class _LiveMonitorView extends StatelessWidget {
  const _LiveMonitorView();

  static const ReadingFormatter _formatter = ReadingFormatter();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppDimensions.pageMargin.w,
            AppDimensions.pageMargin.h,
            AppDimensions.pageMargin.w,
            AppDimensions.space24.h,
          ),
          child: BlocBuilder<LiveMonitorController, LiveMonitorState>(
            builder: (context, state) {
              final controller = context.read<LiveMonitorController>();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(state: state, formatter: _formatter),
                  SizedBox(height: AppDimensions.space24.h),
                  if (state.failure != null) ...[
                    _ReadingsErrorBanner(
                      message: failureMessage(state.failure!),
                      onRetry: controller.retry,
                    ),
                    SizedBox(height: AppDimensions.space16.h),
                  ],
                  const SensorInfoBanner(),
                  SizedBox(height: AppDimensions.space16.h),
                  _MetricRow(state: state, formatter: _formatter),
                  if (state.latestWasInvalid) ...[
                    SizedBox(height: AppDimensions.space8.h),
                    const _InvalidReadingNotice(),
                  ],
                  SizedBox(height: AppDimensions.space16.h),
                  CoagulationStatusCard(riskState: state.riskState),
                  SizedBox(height: AppDimensions.space16.h),
                  RecentReadingsCard(
                    readings: state.chartReadings,
                    baselineInr: state.baselineInr,
                    takingAnticoagulants: state.takingAnticoagulants,
                    isSimulatedReadings: state.isSimulatedReadings,
                    onHistoryTap: () => context.tabsRouter.setActiveIndex(
                      MainTab.history.index,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state, required this.formatter});

  final LiveMonitorState state;
  final ReadingFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final latest = state.latestReading;
    final updatedText = latest == null
        ? AppStrings.noReadingsYet
        : formatter.formatTimestamp(latest.timestamp);

    return Column(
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
                    '${state.greeting},',
                    style: AppTextStyles.headlineLg(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    state.firstName,
                    style: AppTextStyles.headlineLg(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: AppDimensions.space8.w),
            ConnectionStatusPill(isConnected: state.isConnected),
          ],
        ),
        SizedBox(height: AppDimensions.space4.h),
        Row(
          children: [
            Expanded(
              child: TabularNumberText(
                '${AppStrings.lastUpdatedPrefix}$updatedText',
                style: AppTextStyles.monoSm(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            // TEMPORARY: testing sign-out; replace with a Profile/Settings
            // view.
            IconButton(
              onPressed: () => getIt<AuthSessionController>().signOut(),
              tooltip: AppStrings.signOutAction,
              icon: Icon(
                Icons.logout,
                size: AppDimensions.iconMd.r,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.state, required this.formatter});

  final LiveMonitorState state;
  final ReadingFormatter formatter;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final statusColors = StatusColors.of(context);
    final latest = state.latestReading;
    final risk = state.riskState;

    final ptBadge = latest == null
        ? null
        : MonitorBadge(
            label: state.isLive
                ? AppStrings.liveBadgeLabel
                : AppStrings.lastReadingBadgeLabel,
            showDot: state.isLive,
            background: state.isLive
                ? colorScheme.primaryContainer
                : colorScheme.surfaceContainer,
            foreground: state.isLive
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          );

    final inrBadge = risk == null
        ? null
        : MonitorBadge(
            label: _riskLabel(risk),
            background: statusColors.resolve(_semanticStatus(risk)).background,
            foreground: statusColors.resolve(_semanticStatus(risk)).foreground,
          );

    final ptValue = latest == null
        ? AppStrings.emptyValue
        : formatter.formatPtValue(latest.ptSeconds);
    final ptText = latest == null
        ? AppStrings.emptyValue
        : formatter.formatPt(latest.ptSeconds);
    final inrText = latest == null
        ? AppStrings.emptyValue
        : formatter.formatInr(latest.inr);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: MetricReadoutCard(
              label: AppStrings.ptLabel,
              value: ptValue,
              unit: latest == null ? '' : AppStrings.secondsUnit,
              caption: AppStrings.ptCaption,
              badge: ptBadge,
              delta: state.ptDelta == null
                  ? null
                  : formatter.formatPtDelta(state.ptDelta!, state.baselinePt),
              semanticsLabel: '${AppStrings.ptLabel}, $ptText',
            ),
          ),
          SizedBox(width: AppDimensions.space12.w),
          Expanded(
            child: MetricReadoutCard(
              label: AppStrings.inrLabel,
              value: inrText,
              unit: '',
              caption: AppStrings.inrCaption,
              badge: inrBadge,
              delta: state.inrDelta == null
                  ? null
                  : formatter.formatInrDelta(
                      state.inrDelta!,
                      state.baselineInr,
                    ),
              semanticsLabel: '${AppStrings.inrLabel}, $inrText',
            ),
          ),
        ],
      ),
    );
  }

  String _riskLabel(RiskState risk) {
    return switch (risk) {
      RiskState.normal => AppStrings.statusNormal,
      RiskState.clotting => AppStrings.statusClottingRisk,
      RiskState.bleeding => AppStrings.statusBleedingRisk,
    };
  }

  SemanticStatus _semanticStatus(RiskState risk) {
    return switch (risk) {
      RiskState.normal => SemanticStatus.normal,
      RiskState.clotting => SemanticStatus.warning,
      RiskState.bleeding => SemanticStatus.critical,
    };
  }
}

class _InvalidReadingNotice extends StatelessWidget {
  const _InvalidReadingNotice();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.space12.w,
        vertical: AppDimensions.space8.h,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
        border: Border.all(
          color: colorScheme.outlineVariant,
          width: AppDimensions.borderWidth.w,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: AppDimensions.iconSm.r,
            color: colorScheme.onSurfaceVariant,
          ),
          SizedBox(width: AppDimensions.space8.w),
          Expanded(
            child: Text(
              AppStrings.invalidReadingNotice,
              style: AppTextStyles.bodySm(color: colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadingsErrorBanner extends StatelessWidget {
  const _ReadingsErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(AppDimensions.space12.w),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
        border: Border.all(
          color: colorScheme.error,
          width: AppDimensions.borderWidth.w,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            size: AppDimensions.iconSm.r,
            color: colorScheme.onErrorContainer,
          ),
          SizedBox(width: AppDimensions.space8.w),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySm(color: colorScheme.onErrorContainer),
            ),
          ),
          SizedBox(width: AppDimensions.space8.w),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.error,
              minimumSize: Size(
                AppDimensions.space4.w,
                AppDimensions.buttonHeight.h,
              ),
              padding: EdgeInsets.symmetric(horizontal: AppDimensions.space8.w),
            ),
            child: const Text(AppStrings.retryAction),
          ),
        ],
      ),
    );
  }
}
