import 'package:auto_route/auto_route.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../injection_container.dart';
import '../controllers/sign_in_controller.dart';
import '../controllers/sign_in_state.dart';
import 'forgot_password_dialog.dart';
import 'widgets/auth_card.dart';
import 'widgets/auth_error_banner.dart';
import 'widgets/brand_badge.dart';

@RoutePage()
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  late final SignInController _controller;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = getIt<SignInController>();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    _controller.close();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    _controller.signIn(_emailController.text, _passwordController.text);
  }

  void _openForgotPassword() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return BlocProvider<SignInController>.value(
          value: _controller,
          child: ForgotPasswordDialog(initialEmail: _emailController.text),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SignInController>.value(
      value: _controller,
      child: Scaffold(
        body: SafeArea(
          child: AutofillGroup(
            child: BlocBuilder<SignInController, SignInState>(
              builder: (context, state) {
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppDimensions.pageMargin.w,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(height: AppDimensions.space24.h),
                            const Center(child: BrandBadge()),
                            SizedBox(height: AppDimensions.space12.h),
                            Text(
                              AppStrings.appName,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.headlineLg(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            SizedBox(height: AppDimensions.space4.h),
                            Text(
                              AppStrings.appSubtitle,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodySm(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                            SizedBox(height: AppDimensions.space24.h),
                            AuthCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.signInTitle,
                                    style: AppTextStyles.headlineMd(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                    ),
                                  ),
                                  SizedBox(height: AppDimensions.space4.h),
                                  Text(
                                    AppStrings.signInHelper,
                                    style: AppTextStyles.bodySm(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                  SizedBox(height: AppDimensions.space16.h),
                                  _FieldLabel(AppStrings.emailLabel),
                                  SizedBox(height: AppDimensions.space8.h),
                                  Semantics(
                                    label: AppStrings.emailLabel,
                                    child: TextField(
                                      controller: _emailController,
                                      enabled: !state.submitting,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const [
                                        AutofillHints.email,
                                      ],
                                      autocorrect: false,
                                      enableSuggestions: false,
                                      onSubmitted: (_) =>
                                          _passwordFocusNode.requestFocus(),
                                      decoration: const InputDecoration(
                                        prefixIcon: Icon(Icons.mail_outline),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: AppDimensions.space16.h),
                                  _FieldLabel(AppStrings.passwordLabel),
                                  SizedBox(height: AppDimensions.space8.h),
                                  Semantics(
                                    label: AppStrings.passwordLabel,
                                    child: TextField(
                                      controller: _passwordController,
                                      focusNode: _passwordFocusNode,
                                      enabled: !state.submitting,
                                      obscureText: true,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [
                                        AutofillHints.password,
                                      ],
                                      onSubmitted: (_) {
                                        if (!state.submitting) {
                                          _submit();
                                        }
                                      },
                                      decoration: const InputDecoration(
                                        prefixIcon: Icon(Icons.lock_outline),
                                      ),
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: state.submitting
                                          ? null
                                          : _openForgotPassword,
                                      style: TextButton.styleFrom(
                                        foregroundColor: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        textStyle: AppTextStyles.labelLg(),
                                        minimumSize: Size(
                                          0,
                                          AppDimensions.buttonHeight.h,
                                        ),
                                      ),
                                      child: const Text(
                                        AppStrings.forgotPasswordLink,
                                      ),
                                    ),
                                  ),
                                  if (state.errorMessage != null) ...[
                                    SizedBox(height: AppDimensions.space8.h),
                                    AuthErrorBanner(
                                      message: state.errorMessage!,
                                    ),
                                    SizedBox(height: AppDimensions.space12.h),
                                  ],
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton(
                                      onPressed: state.submitting
                                          ? null
                                          : _submit,
                                      child: state.submitting
                                          ? SizedBox(
                                              width: AppDimensions.iconMd.r,
                                              height: AppDimensions.iconMd.r,
                                              child: CircularProgressIndicator(
                                                strokeWidth:
                                                    AppDimensions
                                                        .borderWidth
                                                        .w *
                                                    2,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            )
                                          : const Text(AppStrings.loginButton),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: AppDimensions.space12.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: AppDimensions.space16.w,
                                vertical: AppDimensions.space12.h,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainer,
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radius12.r,
                                ),
                              ),
                              child: Text(
                                AppStrings.encryptedSyncNotice,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodySm(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ),
                            SizedBox(height: AppDimensions.space24.h),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppDimensions.pageMargin.w,
                        AppDimensions.space8.h,
                        AppDimensions.pageMargin.w,
                        AppDimensions.space16.h,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            AppStrings.noAccountPrompt,
                            style: AppTextStyles.bodyMd(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                context.router.push(const CreateAccountRoute()),
                            style: TextButton.styleFrom(
                              foregroundColor: Theme.of(context)
                                  .colorScheme
                                  .primary,
                              textStyle: AppTextStyles.labelLg().copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              minimumSize: Size(
                                0,
                                AppDimensions.buttonHeight.h,
                              ),
                            ),
                            child: const Text(AppStrings.signUpLink),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.labelLg(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
