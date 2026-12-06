import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/shared/components/app_button.dart';
import 'package:student_card_mobile/shared/strings/app_strings.dart';

abstract final class MustChangePinDialog {
  static Future<void> show(
    BuildContext context, {
    required VoidCallback onConfirm,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
            side: const BorderSide(color: AppColors.outlineVariant),
          ),
          icon: const Icon(
            Icons.lock_reset,
            size: AppDimensions.statusHeroSize,
            color: AppColors.warning,
          ),
          title: const Text(
            AppStrings.mustChangePinDialogTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.titleLg,
          ),
          content: Text(
            AppStrings.mustChangePinDialogBody,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          actions: <Widget>[
            AppButton(
              label: AppStrings.mustChangePinDialogConfirm,
              icon: Icons.pin_outlined,
              expanded: true,
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onConfirm();
              },
            ),
          ],
        ),
      ),
    );
  }
}
