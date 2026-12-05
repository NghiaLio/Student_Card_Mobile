import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/auth/analytics/auth_keys.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({required this.onSubmit, super.key});

  final VoidCallback onSubmit;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppDimensions.radiusXl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const AppTextField(
            key: ValueKey<String>(AuthKeys.emailField),
            label: AppStrings.loginEmailLabel,
            hintText: AppStrings.loginEmailHint,
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          AppTextField(
            key: const ValueKey<String>(AuthKeys.passwordField),
            label: AppStrings.loginPasswordLabel,
            hintText: AppStrings.loginPasswordHint,
            icon: Icons.lock_outline,
            obscureText: _obscurePassword,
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
                value: true,
                activeColor: AppColors.primary,
                onChanged: (_) {},
              ),
              Text(
                AppStrings.loginRememberDevice,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              TextButton(
                key: const ValueKey<String>(AuthKeys.forgotPasswordLink),
                onPressed: () {},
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
            onPressed: widget.onSubmit,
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
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  void _togglePassword() {
    setState(() => _obscurePassword = !_obscurePassword);
  }
}
