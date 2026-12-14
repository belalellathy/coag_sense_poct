import 'package:auto_route/auto_route.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/coagulation_constants.dart';
import '../../../core/constants/profile_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/tabular_figures.dart';
import '../../../injection_container.dart';
import '../controllers/auth_session_controller.dart';
import '../controllers/auth_session_state.dart';
import '../controllers/create_account_controller.dart';
import '../controllers/create_account_state.dart';
import '../models/sign_up_data.dart';
import 'widgets/auth_card.dart';
import 'widgets/auth_error_banner.dart';

@RoutePage()
class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  late final CreateAccountController _controller;
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _ptController = TextEditingController();
  final TextEditingController _inrController = TextEditingController();

  String? _gender;
  bool _takingAnticoagulants = false;

  @override
  void initState() {
    super.initState();
    final session = getIt<AuthSessionController>();
    final isRecovery = session.state is AuthSessionProfileRequired;
    _controller = getIt<CreateAccountController>();
    if (isRecovery) {
      _emailController.text = _controller.recoveryEmail ?? '';
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _ageController.dispose();
    _ptController.dispose();
    _inrController.dispose();
    _controller.close();
    super.dispose();
  }

  Future<void> _handleBack() async {
    final session = getIt<AuthSessionController>();
    final isSignedIn =
        session.state is AuthSessionProfileRequired ||
        session.isSignUpFlowActive;
    if (isSignedIn) {
      await session.signOut();
    }
    if (!mounted) {
      return;
    }
    final didPop = await context.router.maybePop();
    if (!didPop && mounted) {
      await context.router.replaceAll([const SignInRoute()]);
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_controller.isRecoveryMode) {
      _controller.saveRecoveryProfile(
        fullName: _fullNameController.text,
        age: _ageController.text,
        gender: _gender,
        lastLabPt: _ptController.text,
        lastLabInr: _inrController.text,
        takingAnticoagulants: _takingAnticoagulants,
      );
      return;
    }
    _controller.createAccount(
      SignUpData(
        fullName: _fullNameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        age: _ageController.text,
        gender: _gender ?? '',
        lastLabPt: _ptController.text,
        lastLabInr: _inrController.text,
        takingAnticoagulants: _takingAnticoagulants,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CreateAccountController>.value(
      value: _controller,
      child: BlocListener<CreateAccountController, CreateAccountState>(
        listenWhen: (previous, current) =>
            previous.user == null && current.user != null,
        listener: (context, state) {
          // The Auth account exists, so the password is no longer needed.
          if (_passwordController.text.isNotEmpty) {
            _passwordController.clear();
          }
        },
        child: BlocBuilder<CreateAccountController, CreateAccountState>(
          builder: (context, state) {
            final recovery = _controller.isRecoveryMode;
            return Scaffold(
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(AppDimensions.pageMargin.w),
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(onBack: _handleBack),
                        SizedBox(height: AppDimensions.space16.h),
                        AuthCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.patientInformationTitle,
                                style: AppTextStyles.titleMd(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),
                              SizedBox(height: AppDimensions.space16.h),
                              _FieldLabel(AppStrings.fullNameLabel),
                              SizedBox(height: AppDimensions.space8.h),
                              Semantics(
                                label: AppStrings.fullNameLabel,
                                child: TextField(
                                  controller: _fullNameController,
                                  enabled: !state.submitting,
                                  keyboardType: TextInputType.name,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.name],
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(
                                      Icons.person_outline,
                                    ),
                                    errorText:
                                        state.fieldErrors[CreateAccountField
                                            .fullName],
                                  ),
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
                                  readOnly: recovery,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.email],
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(Icons.mail_outline),
                                    errorText: state
                                        .fieldErrors[CreateAccountField.email],
                                  ),
                                ),
                              ),
                              if (!recovery) ...[
                                SizedBox(height: AppDimensions.space16.h),
                                _FieldLabel(AppStrings.passwordLabel),
                                SizedBox(height: AppDimensions.space8.h),
                                Semantics(
                                  label: AppStrings.passwordLabel,
                                  child: TextField(
                                    controller: _passwordController,
                                    enabled: !state.submitting,
                                    obscureText: true,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [
                                      AutofillHints.newPassword,
                                    ],
                                    decoration: InputDecoration(
                                      prefixIcon: const Icon(
                                        Icons.lock_outline,
                                      ),
                                      errorText:
                                          state.fieldErrors[CreateAccountField
                                              .password],
                                    ),
                                  ),
                                ),
                              ],
                              SizedBox(height: AppDimensions.space16.h),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _FieldLabel(AppStrings.ageLabel),
                                        SizedBox(
                                          height: AppDimensions.space8.h,
                                        ),
                                        Semantics(
                                          label: AppStrings.ageLabel,
                                          child: TextField(
                                            controller: _ageController,
                                            enabled: !state.submitting,
                                            keyboardType: TextInputType.number,
                                            textInputAction:
                                                TextInputAction.next,
                                            decoration: InputDecoration(
                                              errorText:
                                                  state
                                                      .fieldErrors[CreateAccountField
                                                      .age],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: AppDimensions.space12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _FieldLabel(AppStrings.genderLabel),
                                        SizedBox(
                                          height: AppDimensions.space8.h,
                                        ),
                                        DropdownButtonFormField<String>(
                                          isExpanded: true,
                                          initialValue: null,
                                          hint: Text(
                                            AppStrings.genderSelectHint,
                                            style: AppTextStyles.bodyMd(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                          items: [
                                            for (final gender
                                                in ProfileConstants
                                                    .allowedGenders)
                                              DropdownMenuItem<String>(
                                                value: gender,
                                                child: Text(
                                                  gender,
                                                  style: AppTextStyles.bodyMd(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface,
                                                  ),
                                                ),
                                              ),
                                          ],
                                          onChanged: state.submitting
                                              ? null
                                              : (value) {
                                                  setState(() {
                                                    _gender = value;
                                                  });
                                                },
                                          decoration: InputDecoration(
                                            errorText:
                                                state
                                                    .fieldErrors[CreateAccountField
                                                    .gender],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: AppDimensions.space16.h),
                        _BaselineSection(
                          ptController: _ptController,
                          inrController: _inrController,
                          enabled: !state.submitting,
                          ptError:
                              state.fieldErrors[CreateAccountField.lastLabPt],
                          inrError:
                              state.fieldErrors[CreateAccountField.lastLabInr],
                          takingAnticoagulants: _takingAnticoagulants,
                          onTakingAnticoagulantsChanged: (value) {
                            setState(() {
                              _takingAnticoagulants = value;
                            });
                          },
                        ),
                        SizedBox(height: AppDimensions.space16.h),
                        if (state.generalError != null) ...[
                          AuthErrorBanner(message: state.generalError!),
                          SizedBox(height: AppDimensions.space12.h),
                        ],
                        FilledButton(
                          onPressed: state.submitting
                              ? null
                              : state.canRetrySaveProfile
                              ? _controller.retrySaveProfile
                              : _submit,
                          child: state.submitting
                              ? SizedBox(
                                  width: AppDimensions.iconMd.r,
                                  height: AppDimensions.iconMd.r,
                                  child: CircularProgressIndicator(
                                    strokeWidth:
                                        AppDimensions.borderWidth.w * 2,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                )
                              : Text(
                                  state.canRetrySaveProfile
                                      ? AppStrings.retrySaveProfile
                                      : AppStrings.createAccountCalibrateButton,
                                ),
                        ),
                        SizedBox(height: AppDimensions.space24.h),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          label: AppStrings.backTooltip,
          child: InkWell(
            onTap: onBack,
            customBorder: const CircleBorder(),
            child: Container(
              width: AppDimensions.buttonHeight.r,
              height: AppDimensions.buttonHeight.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.surface,
                border: Border.all(
                  color: colorScheme.outlineVariant,
                  width: AppDimensions.borderWidth.w,
                ),
              ),
              child: Icon(
                Icons.arrow_back,
                size: AppDimensions.iconMd.r,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ),
        SizedBox(width: AppDimensions.space12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.createAccountTitle,
                style: AppTextStyles.headlineMd(color: colorScheme.onSurface),
              ),
              SizedBox(height: AppDimensions.space4.h),
              Text(
                AppStrings.createAccountSubtitle,
                style: AppTextStyles.bodySm(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BaselineSection extends StatelessWidget {
  const _BaselineSection({
    required this.ptController,
    required this.inrController,
    required this.enabled,
    required this.ptError,
    required this.inrError,
    required this.takingAnticoagulants,
    required this.onTakingAnticoagulantsChanged,
  });

  final TextEditingController ptController;
  final TextEditingController inrController;
  final bool enabled;
  final String? ptError;
  final String? inrError;
  final bool takingAnticoagulants;
  final ValueChanged<bool> onTakingAnticoagulantsChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return TintedSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: AppDimensions.buttonHeight.r,
                height: AppDimensions.buttonHeight.r,
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radius10.r),
                ),
                child: Icon(
                  Icons.science_outlined,
                  size: AppDimensions.iconLg.r,
                  color: colorScheme.secondary,
                ),
              ),
              SizedBox(width: AppDimensions.space12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.baselineSectionTitle,
                      style: AppTextStyles.titleMd(
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                    SizedBox(height: AppDimensions.space4.h),
                    Text(
                      AppStrings.baselineSectionDescription,
                      style: AppTextStyles.bodySm(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppDimensions.space16.h),
          InnerCard(
            child: _MetricField(
              label: AppStrings.lastLabPtLabel,
              unit: AppStrings.secondsUnit,
              controller: ptController,
              enabled: enabled,
              errorText: ptError,
              helperText: AppStrings.ptReferenceRange(
                CoagulationConstants.referencePtMinimumSeconds.toStringAsFixed(
                  1,
                ),
                CoagulationConstants.referencePtMaximumSeconds.toStringAsFixed(
                  1,
                ),
              ),
            ),
          ),
          SizedBox(height: AppDimensions.space12.h),
          InnerCard(
            child: _MetricField(
              label: AppStrings.lastLabInrLabel,
              unit: AppStrings.inrUnit,
              controller: inrController,
              enabled: enabled,
              errorText: inrError,
              helperText: AppStrings.inrReferenceRange(
                CoagulationConstants.referenceInrMinimum.toStringAsFixed(1),
                CoagulationConstants.referenceInrMaximum.toStringAsFixed(1),
                CoagulationConstants.therapeuticInrMinimum.toStringAsFixed(1),
                CoagulationConstants.therapeuticInrMaximum.toStringAsFixed(1),
              ),
            ),
          ),
          SizedBox(height: AppDimensions.space12.h),
          InnerCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.anticoagulantsLabel,
                        style: AppTextStyles.labelLg(
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Switch(
                      value: takingAnticoagulants,
                      onChanged: enabled ? onTakingAnticoagulantsChanged : null,
                    ),
                  ],
                ),
                SizedBox(height: AppDimensions.space4.h),
                Text(
                  AppStrings.anticoagulantsHelper,
                  style: AppTextStyles.bodySm(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricField extends StatelessWidget {
  const _MetricField({
    required this.label,
    required this.unit,
    required this.controller,
    required this.enabled,
    required this.errorText,
    required this.helperText,
  });

  final String label;
  final String unit;
  final TextEditingController controller;
  final bool enabled;
  final String? errorText;
  final String helperText;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelLg(color: colorScheme.onSurface)),
        SizedBox(height: AppDimensions.space8.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Semantics(
                label: label,
                child: TextField(
                  controller: controller,
                  enabled: enabled,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  style: AppTextStyles.headlineLg(color: colorScheme.onSurface)
                      .copyWith(fontWeight: FontWeight.w700)
                      .withTabularFigures(),
                  decoration: InputDecoration(errorText: errorText),
                ),
              ),
            ),
            SizedBox(width: AppDimensions.space8.w),
            Text(
              unit,
              style: AppTextStyles.bodySm(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        SizedBox(height: AppDimensions.space4.h),
        Text(
          helperText,
          style: AppTextStyles.bodySm(color: colorScheme.onSurfaceVariant),
        ),
      ],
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
