import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/runtime_env.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:student_card_mobile/shared/components/components.dart';

abstract final class LoginAuthSheets {
  static Future<void> showForgotPassword(
    BuildContext context, {
    required String initialEmail,
  }) async {
    final resetCtrl = TextEditingController(text: initialEmail.trim());
    final resetFormKey = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: AppDimensions.pageMargin,
          right: AppDimensions.pageMargin,
          top: AppDimensions.spacingLg,
          bottom:
              MediaQuery.of(sheetContext).viewInsets.bottom +
              AppDimensions.spacingLg,
        ),
        child: SafeArea(
          top: false,
          child: Form(
            key: resetFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Text(
                  AppStrings.loginForgotTitle,
                  style: AppTextStyles.titleLg,
                ),
                const SizedBox(height: AppDimensions.spacingXs),
                Text(
                  AppStrings.loginForgotBody,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                AppTextField(
                  label: AppStrings.loginEmailLabel,
                  controller: resetCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final text = v?.trim() ?? '';
                    return text.isEmpty
                        ? AppStrings.loginForgotMissingEmail
                        : null;
                  },
                ),
                const SizedBox(height: AppDimensions.spacingLg),
                AppButton(
                  label: AppStrings.loginForgotSubmit,
                  expanded: true,
                  onPressedAsync: () async {
                    if (!(resetFormKey.currentState?.validate() ?? false)) {
                      return;
                    }
                    final authCubit = context.read<AuthCubit>();
                    Navigator.of(sheetContext).pop();
                    try {
                      final message = await authCubit.requestPasswordReset(
                        resetCtrl.text.trim(),
                      );
                      if (context.mounted) {
                        showAppSnackBar(context, message, isSuccess: true);
                      }
                    } on Object catch (e) {
                      if (context.mounted) {
                        showAppSnackBar(
                          context,
                          e.toString(),
                          isError: true,
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Future<void> showNfcBiometric(
    BuildContext context, {
    required VoidCallback onSuccess,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Icon(
                Icons.contactless,
                size: AppDimensions.statusHeroSize,
                color: AppColors.primary,
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              const Text(
                AppStrings.loginNfcTitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.titleLg,
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                AppStrings.loginNfcBody,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              AppButton(
                label: AppStrings.loginNfcAction,
                icon: Icons.fingerprint,
                expanded: true,
                onPressedAsync: () async {
                  Navigator.of(sheetContext).pop();
                  final ok = await context
                      .read<AuthCubit>()
                      .loginWithBiometricOrNfc(skipDelay: isFlutterTestEnv);
                  if (ok && context.mounted) {
                    onSuccess();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
