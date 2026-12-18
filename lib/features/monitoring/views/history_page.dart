import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/error/failure_messages.dart';
import '../../../injection_container.dart';
import '../../auth/controllers/auth_session_controller.dart';
import '../../auth/controllers/auth_session_state.dart';
import '../controllers/history_controller.dart';
import '../models/history_state.dart';
import 'main_shell_page.dart';
import 'widgets/history_error_banner.dart';
import 'widgets/history_header.dart';
import 'widgets/measurement_logs_section.dart';
import 'widgets/trends_card.dart';

@RoutePage()
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sessionState = getIt<AuthSessionController>().state;
    if (sessionState is! AuthSessionAuthenticated) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return BlocProvider(
      create: (_) => getIt<HistoryController>(
        param1: sessionState.user,
        param2: sessionState.profile,
      ),
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  TabsRouter? _tabsRouter;
  HistoryController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = context.read<HistoryController>();
    _controller = controller;
    final tabsRouter = context.tabsRouter;
    if (!identical(tabsRouter, _tabsRouter)) {
      _tabsRouter?.removeListener(_onTabChanged);
      _tabsRouter = tabsRouter;
      tabsRouter.addListener(_onTabChanged);
    }
    _syncActivation();
  }

  void _onTabChanged() {
    if (mounted) {
      _syncActivation();
    }
  }

  void _syncActivation() {
    final tabsRouter = _tabsRouter;
    final controller = _controller;
    if (tabsRouter == null || controller == null) {
      return;
    }
    if (tabsRouter.activeIndex == MainTab.history.index) {
      controller.activate();
    } else {
      controller.deactivate();
    }
  }

  @override
  void dispose() {
    _tabsRouter?.removeListener(_onTabChanged);
    super.dispose();
  }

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
          child: BlocBuilder<HistoryController, HistoryState>(
            builder: (context, state) {
              final controller = context.read<HistoryController>();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HistoryHeader(
                    fullName: state.fullName,
                    baselinePt: state.baselinePt,
                    baselineInr: state.baselineInr,
                    isConnected: state.isConnected,
                  ),
                  SizedBox(height: AppDimensions.space24.h),
                  if (state.failure != null) ...[
                    HistoryErrorBanner(
                      message: failureMessage(state.failure!),
                      onRetry: controller.retry,
                    ),
                    SizedBox(height: AppDimensions.space16.h),
                  ],
                  TrendsCard(
                    status: state.status,
                    selectedFilter: state.selectedFilter,
                    selectedMetric: state.selectedMetric,
                    chartData: state.chartData,
                    onFilterSelected: controller.selectFilter,
                    onMetricSelected: controller.selectMetric,
                  ),
                  SizedBox(height: AppDimensions.space24.h),
                  // RESERVED: future insights card; renders nothing in this phase
                  MeasurementLogsSection(
                    entries: state.entries,
                    visibleLogCount: state.visibleLogCount,
                    onShowMore: controller.showMoreLogs,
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
