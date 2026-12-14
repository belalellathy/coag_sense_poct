import 'package:coag_sense_poct/core/constants/app_colors.dart';
import 'package:coag_sense_poct/core/constants/app_strings.dart';
import 'package:coag_sense_poct/core/router/app_router.dart';
import 'package:coag_sense_poct/core/theme/app_theme.dart';
import 'package:coag_sense_poct/core/theme/status_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const Size _phoneSize = Size(390, 844);

/// Uses a real 390x844 device viewport so ScreenUtil's width-based text scaling
/// matches the design canvas.
void _usePhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = _phoneSize * 3;
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

/// Pumps the app shell without Firebase, DI, or a real backend connection.
Future<void> pumpApp(WidgetTester tester) async {
  _usePhoneViewport(tester);

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: _phoneSize,
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          routerConfig: AppRouter().config(),
        );
      },
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('theme builds with the design-system colors and status palette', (
    tester,
  ) async {
    _usePhoneViewport(tester);

    late ThemeData theme;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: _phoneSize,
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          theme = AppTheme.light();
          return MaterialApp(theme: theme, home: const SizedBox.shrink());
        },
      ),
    );

    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.extension<StatusColors>(), isNotNull);
  });

  testWidgets('Sign In placeholder opens the Create Account placeholder', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text(AppStrings.goToCreateAccount));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(AppStrings.baselineSectionTitle), findsOneWidget);
  });

  testWidgets('MainShellPage shows both tab labels and keeps tab state', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text(AppStrings.signInTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.goToMainShell));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Live Monitor appears as both the page title and the tab label.
    expect(find.text(AppStrings.liveMonitorTabLabel), findsNWidgets(2));
    expect(find.text(AppStrings.historyTabLabel), findsOneWidget);
    expect(find.text(AppStrings.statusNormal), findsOneWidget);

    await tester.tap(find.text(AppStrings.historyTabLabel).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // The History page title joins the tab label of the same name.
    expect(find.text(AppStrings.historyTitle), findsNWidgets(2));

    await tester.tap(find.text(AppStrings.liveMonitorTabLabel).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Live Monitor content is retained when returning to the first tab.
    expect(find.text(AppStrings.statusNormal), findsOneWidget);
  });
}
