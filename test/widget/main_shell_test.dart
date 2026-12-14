import 'package:coag_sense_poct/core/constants/app_colors.dart';
import 'package:coag_sense_poct/core/constants/app_strings.dart';
import 'package:coag_sense_poct/core/theme/app_theme.dart';
import 'package:coag_sense_poct/core/theme/status_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/test_profile.dart';
import '../helpers/auth_test_harness.dart';

void main() {
  testWidgets('theme builds with the design-system colors and status palette', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    late ThemeData theme;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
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

  testWidgets('the shell shows both tab labels and keeps tab state', (
    tester,
  ) async {
    await pumpAuthApp(tester, initialUser: testUser, profile: testProfile);
    await tester.pumpAndSettle();

    // Live Monitor appears as both the page title and the tab label.
    expect(find.text(AppStrings.liveMonitorTabLabel), findsNWidgets(2));
    expect(find.text(AppStrings.historyTabLabel), findsOneWidget);
    expect(find.text(AppStrings.statusNormal), findsOneWidget);

    await tester.tap(find.text(AppStrings.historyTabLabel));
    await tester.pumpAndSettle();

    // The History page title joins the tab label of the same name.
    expect(find.text(AppStrings.historyTitle), findsNWidgets(2));

    await tester.tap(find.text(AppStrings.liveMonitorTabLabel).last);
    await tester.pumpAndSettle();

    // Live Monitor content is retained when returning to the first tab.
    expect(find.text(AppStrings.statusNormal), findsOneWidget);
  });
}
