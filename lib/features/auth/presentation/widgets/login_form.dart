import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/runtime_env.dart';
import 'package:student_card_mobile/features/auth/analytics/auth_keys.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:student_card_mobile/features/auth/presentation/widgets/login_auth_sheets.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({required this.onSuccess, super.key});

  final VoidCallback onSuccess;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final TextEditingController _passwordController = TextEditingController(
    text: ApiConfig.useMockApi ? '123456' : '',
  );
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    final initialId = context.read<AuthCubit>().state.studentId;
    _emailController = TextEditingController(text: initialId);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<AuthCubit>().login(
      studentId: _emailController.text,
      password: _passwordController.text,
      skipDelay: isFlutterTestEnv,
    );
    if (!mounted) return;
    if (ok) {
      widget.onSuccess();
    } else {
      final err = context.read<AuthCubit>().state.errorMessage;
      if (err != null) {
        showAppSnackBar(context, err, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;

    return AppCard(
      radius: AppDimensions.radiusXl,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTextField(
              key: const ValueKey<String>(AuthKeys.emailField),
              label: AppStrings.loginEmailLabel,
              controller: _emailController,
              hintText: AppStrings.loginEmailHint,
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.username],
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return 'Vui lòng nhập MSSV hoặc email sinh viên';
                }
                return null;
              },
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            AppTextField(
              key: const ValueKey<String>(AuthKeys.passwordField),
              label: AppStrings.loginPasswordLabel,
              controller: _passwordController,
              hintText: AppStrings.loginPasswordHint,
              icon: Icons.lock_outline,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.password],
              onSubmitted: (_) => _submit(),
              validator: (value) {
                if ((value ?? '').length < 6) {
                  return 'Mật khẩu tối thiểu 6 ký tự';
                }
                return null;
              },
              suffix: IconButton(
                key: const ValueKey<String>(AuthKeys.togglePasswordButton),
                tooltip: AppStrings.loginTogglePassword,
                onPressed: _togglePassword,
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: AppDimensions.iconSize,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Row(
              children: <Widget>[
                Checkbox(
                  key: const ValueKey<String>(AuthKeys.rememberCheckbox),
                  value: authState.rememberDevice,
                  activeColor: AppColors.primary,
                  onChanged: (value) => context
                      .read<AuthCubit>()
                      .toggleRememberDevice(value: value),
                ),
                Flexible(
                  child: GestureDetector(
                    onTap: () => context.read<AuthCubit>().toggleRememberDevice(
                      value: !authState.rememberDevice,
                    ),
                    child: Text(
                      AppStrings.loginRememberDevice,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                TextButton(
                  key: const ValueKey<String>(AuthKeys.forgotPasswordLink),
                  onPressed: () => LoginAuthSheets.showForgotPassword(
                    context,
                    initialEmail: _emailController.text,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.onPrimaryContainer,
                    textStyle: AppTextStyles.labelSm,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(AppStrings.loginForgotPassword),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            AppButton(
              key: const ValueKey<String>(AuthKeys.submitButton),
              label: AppStrings.loginSubmit,
              expanded: true,
              isLoading: authState.isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            Row(
              children: <Widget>[
                const Expanded(
                  child: Divider(
                    color: AppColors.outlineVariant,
                    thickness: AppDimensions.outlineWidth,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingMd,
                  ),
                  child: Text(
                    AppStrings.loginOrDivider,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
                const Expanded(
                  child: Divider(
                    color: AppColors.outlineVariant,
                    thickness: AppDimensions.outlineWidth,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            AppButton(
              key: const ValueKey<String>(AuthKeys.nfcButton),
              label: AppStrings.loginNfcBiometric,
              icon: Icons.contactless,
              expanded: true,
              variant: AppButtonVariant.secondary,
              onPressed: authState.isLoading
                  ? null
                  : () => LoginAuthSheets.showNfcBiometric(
                      context,
                      onSuccess: widget.onSuccess,
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _togglePassword() {
    setState(() => _obscurePassword = !_obscurePassword);
  }
}
