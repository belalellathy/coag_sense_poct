import 'package:auto_route/auto_route.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_dimensions.dart';
import 'core/constants/app_motion.dart';
import 'core/constants/app_strings.dart';
import 'core/error/exceptions.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_text_styles.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/controllers/auth_session_controller.dart';
import 'injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtil.ensureScreenSize();

  try {
    // iOS reads ios/Runner/GoogleService-Info.plist from the app bundle.
    await Firebase.initializeApp();
    await initDependencies();
  } on FirebaseConfigException catch (error) {
    runApp(FirebaseConfigErrorApp(message: error.message));
    return;
  }

  runApp(
    CoagSenseApp(
      router: getIt<AppRouter>(),
      session: getIt<AuthSessionController>(),
    ),
  );
}

class CoagSenseApp extends StatelessWidget {
  const CoagSenseApp({required this.router, required this.session, super.key});

  final AppRouter router;
  final AuthSessionController session;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(
        AppDimensions.designWidth,
        AppDimensions.designHeight,
      ),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp.router(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          themeAnimationDuration: AppMotion.stateChange,
          themeAnimationCurve: AppMotion.stateChangeCurve,
          routerConfig: router.config(
            reevaluateListenable: ReevaluateListenable.stream(session.stream),
          ),
        );
      },
    );
  }
}

/// Minimal standalone error screen for unusable Firebase configuration.
///
/// It depends on neither the service locator nor the router, so it still renders
/// when startup fails before the app shell exists.
class FirebaseConfigErrorApp extends StatelessWidget {
  const FirebaseConfigErrorApp({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(
        AppDimensions.designWidth,
        AppDimensions.designHeight,
      ),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(AppDimensions.pageMargin.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppStrings.appName, style: AppTextStyles.headlineMd()),
                    SizedBox(height: AppDimensions.space24.h),
                    Text(
                      AppStrings.configurationErrorTitle,
                      style: AppTextStyles.headlineMd(),
                    ),
                    SizedBox(height: AppDimensions.space8.h),
                    SelectableText(message, style: AppTextStyles.bodyMd()),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
