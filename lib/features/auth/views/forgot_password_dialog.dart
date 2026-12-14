import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../controllers/sign_in_controller.dart';
import '../controllers/sign_in_state.dart';

/// Password-reset dialog. It reuses the sign-in page's [SignInController].
class ForgotPasswordDialog extends StatefulWidget {
  const ForgotPasswordDialog({required this.initialEmail, super.key});

  final String initialEmail;

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail,
  );

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _send() {
    FocusScope.of(context).unfocus();
    context.read<SignInController>().sendPasswordReset(_emailController.text);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return BlocBuilder<SignInController, SignInState>(
      builder: (context, state) {
        return AlertDialog(
          backgroundColor: colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radius16.r),
          ),
          title: Text(
            AppStrings.forgotPasswordDialogTitle,
            style: AppTextStyles.headlineMd(color: colorScheme.onSurface),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.forgotPasswordDialogHelper,
                  style: AppTextStyles.bodySm(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: AppDimensions.space16.h),
                Semantics(
                  label: AppStrings.emailLabel,
                  child: TextField(
                    controller: _emailController,
                    enabled: !state.resetSubmitting,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.send,
                    autofillHints: const [AutofillHints.email],
                    autocorrect: false,
                    enableSuggestions: false,
                    onSubmitted: (_) {
                      if (!state.resetSubmitting) {
                        _send();
                      }
                    },
                    decoration: InputDecoration(
                      hintText: AppStrings.emailLabel,
                      prefixIcon: Icon(
                        Icons.mail_outline,
                        size: AppDimensions.iconMd.r,
                      ),
                      errorText: state.resetError,
                    ),
                  ),
                ),
                if (state.resetMessage != null) ...[
                  SizedBox(height: AppDimensions.space16.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(AppDimensions.space12.w),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radius12.r,
                      ),
                    ),
                    child: Text(
                      state.resetMessage!,
                      style: AppTextStyles.bodySm(color: colorScheme.onSurface),
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                context.read<SignInController>().clearResetFeedback();
                Navigator.of(context).pop();
              },
              child: const Text(AppStrings.cancelAction),
            ),
            FilledButton(
              onPressed: state.resetSubmitting ? null : _send,
              child: state.resetSubmitting
                  ? SizedBox(
                      width: AppDimensions.iconMd.r,
                      height: AppDimensions.iconMd.r,
                      child: CircularProgressIndicator(
                        strokeWidth: AppDimensions.borderWidth.w * 2,
                        color: colorScheme.onPrimary,
                      ),
                    )
                  : const Text(AppStrings.sendAction),
            ),
          ],
        );
      },
    );
  }
}
