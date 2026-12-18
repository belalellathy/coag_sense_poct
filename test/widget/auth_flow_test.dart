import 'package:coag_sense_poct/core/constants/app_strings.dart';
import 'package:coag_sense_poct/core/error/failures.dart';
import 'package:coag_sense_poct/features/auth/models/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/test_profile.dart';
import '../helpers/auth_test_harness.dart';

void main() {
  testWidgets('unauthenticated shows Sign In with the specified copy', (
    tester,
  ) async {
    await pumpAuthApp(tester);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.signInTitle), findsOneWidget);
    expect(find.text(AppStrings.signInHelper), findsOneWidget);
    expect(find.text(AppStrings.emailLabel), findsOneWidget);
    expect(find.text(AppStrings.passwordLabel), findsOneWidget);
    expect(find.text(AppStrings.forgotPasswordLink), findsOneWidget);
    expect(find.text(AppStrings.loginButton), findsOneWidget);
    expect(find.text(AppStrings.encryptedSyncNotice), findsOneWidget);
    expect(find.text(AppStrings.noAccountPrompt), findsOneWidget);
    expect(find.text(AppStrings.signUpLink), findsOneWidget);
    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.appSubtitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an authenticated session opens the shell and never shows '
      'Sign In first', (tester) async {
    await pumpAuthApp(tester, initialUser: testUser, profile: testProfile);

    // The first frame is the splash, not Sign In.
    expect(find.text(AppStrings.signInTitle), findsNothing);

    await tester.pumpAndSettle();

    expect(find.text(AppStrings.liveMonitorTabLabel), findsOneWidget);
    expect(find.text(AppStrings.historyTabLabel), findsOneWidget);
    expect(find.text(AppStrings.sensorBannerCopy), findsOneWidget);
    expect(find.byTooltip(AppStrings.signOutAction), findsOneWidget);
    expect(find.text(AppStrings.signInTitle), findsNothing);
  });

  testWidgets('an authenticated session switches tabs and keeps state', (
    tester,
  ) async {
    await pumpAuthApp(tester, initialUser: testUser, profile: testProfile);
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.historyTabLabel));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.historyTitle), findsNWidgets(2));

    await tester.tap(find.text(AppStrings.liveMonitorTabLabel).last);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.sensorBannerCopy), findsOneWidget);
  });

  testWidgets('sign out from the temporary button returns to Sign In', (
    tester,
  ) async {
    await pumpAuthApp(tester, initialUser: testUser, profile: testProfile);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(AppStrings.signOutAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.signInTitle), findsOneWidget);
    expect(find.text(AppStrings.liveMonitorTabLabel), findsNothing);

    // Back must not return to the shell.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.liveMonitorTabLabel), findsNothing);
  });

  testWidgets('profileRequired opens Create Account in recovery mode', (
    tester,
  ) async {
    await pumpAuthApp(tester, initialUser: testUser);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.createAccountTitle), findsOneWidget);
    expect(find.text(AppStrings.createAccountSubtitle), findsOneWidget);
    expect(find.text(AppStrings.patientInformationTitle), findsOneWidget);
    expect(find.text(AppStrings.baselineSectionTitle), findsOneWidget);
    expect(find.text(AppStrings.fullNameLabel), findsOneWidget);
    expect(find.text(AppStrings.ageLabel), findsOneWidget);
    expect(find.text(AppStrings.genderLabel), findsOneWidget);
    expect(find.text(AppStrings.genderSelectHint), findsOneWidget);
    expect(find.text(AppStrings.passwordLabel), findsNothing);
    expect(find.text(AppStrings.liveMonitorTabLabel), findsNothing);

    final emailField = tester.widget<TextField>(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.controller?.text == testUser.email,
      ),
    );
    expect(emailField.readOnly, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sessionError shows the network message with Retry and '
      'Sign Out', (tester) async {
    await pumpAuthApp(
      tester,
      initialUser: const AuthUser(
        uid: 'uid-1',
        email: 'elena.rostova@clinic.org',
      ),
      profileFailure: ProfileFailureReason.networkError,
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.networkError), findsOneWidget);
    expect(find.text(AppStrings.retryAction), findsOneWidget);
    expect(find.text(AppStrings.signOutAction), findsOneWidget);
    expect(find.text(AppStrings.signInTitle), findsNothing);
  });

  testWidgets('sign in success opens the shell', (tester) async {
    await pumpAuthApp(tester, profile: testProfile);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'elena@clinic.org');
    await tester.enterText(find.byType(TextField).at(1), 'secret');
    await tester.tap(find.text(AppStrings.loginButton));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.liveMonitorTabLabel), findsOneWidget);
    expect(find.text(AppStrings.sensorBannerCopy), findsOneWidget);
  });

  testWidgets('wrong password shows the calm credentials message', (
    tester,
  ) async {
    final harness = await pumpAuthApp(tester);
    harness.authRepository.onSignIn = (_, _) async =>
        const Left(AuthFailure(AuthFailureReason.invalidCredentials));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'elena@clinic.org');
    await tester.enterText(find.byType(TextField).at(1), 'wrong');
    await tester.tap(find.text(AppStrings.loginButton));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.invalidCredentials), findsOneWidget);
    expect(find.text(AppStrings.signInTitle), findsOneWidget);
  });

  testWidgets('forgot password sends the neutral message', (tester) async {
    await pumpAuthApp(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'elena@clinic.org');
    await tester.tap(find.text(AppStrings.forgotPasswordLink));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.forgotPasswordDialogTitle), findsOneWidget);
    expect(find.text(AppStrings.sendAction), findsOneWidget);
    expect(find.text(AppStrings.cancelAction), findsOneWidget);

    await tester.tap(find.text(AppStrings.sendAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.resetLinkSentMessage), findsOneWidget);
  });

  testWidgets('Sign In lays out without overflow at 320x568', (tester) async {
    await pumpAuthApp(tester, size: const Size(320, 568));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.signInTitle), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(AppStrings.signUpLink));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.createAccountTitle), findsOneWidget);
    expect(find.text(AppStrings.baselineSectionTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Create Account lays out without overflow at 390x844', (
    tester,
  ) async {
    await pumpAuthApp(tester, size: const Size(390, 844));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.signUpLink));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.patientInformationTitle), findsOneWidget);
    expect(find.text(AppStrings.lastLabPtLabel), findsOneWidget);
    expect(find.text(AppStrings.lastLabInrLabel), findsOneWidget);
    expect(find.text(AppStrings.anticoagulantsLabel), findsOneWidget);
    expect(find.text(AppStrings.createAccountCalibrateButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Create Account shows field errors without losing input', (
    tester,
  ) async {
    await pumpAuthApp(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.signUpLink));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Elena Rostova');
    await tester.enterText(find.byType(TextField).at(1), 'bad-email');
    await tester.enterText(find.byType(TextField).at(2), '12345');
    // The submit button is below the fold; invoke it directly to test form
    // validation and error rendering.
    final submitButton = tester.widget<FilledButton>(
      find.widgetWithText(
        FilledButton,
        AppStrings.createAccountCalibrateButton,
      ),
    );
    submitButton.onPressed!.call();
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.invalidEmail), findsOneWidget);
    expect(find.text(AppStrings.weakPassword), findsOneWidget);
    final fullNameField = tester.widget<TextField>(
      find.byType(TextField).at(0),
    );
    expect(fullNameField.controller?.text, 'Elena Rostova');
  });
}
