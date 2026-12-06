import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/auth/analytics/auth_keys.dart';
import 'package:student_card_mobile/shared/components/components.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginFooter extends StatelessWidget {
  const LoginFooter({super.key});

  Future<void> _openSupportSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                AppStrings.loginSupportTitle,
                style: AppTextStyles.titleLg,
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                AppStrings.loginSupportBody,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              AppButton(
                label: AppStrings.loginSupportAction,
                icon: Icons.open_in_new,
                expanded: true,
                onPressed: () async {
                  Navigator.of(sheetContext).pop();
                  final uri = Uri.parse('https://student.edu.vn/support');
                  try {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } on Object {
                    if (context.mounted) {
                      showAppSnackBar(
                        context,
                        AppStrings.loginSupportError,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.verified_user_outlined,
              size: AppDimensions.iconSizeSm,
              color: AppColors.onSurfaceVariant,
            ),
            const SizedBox(width: AppDimensions.spacingXs),
            Text(
              AppStrings.loginSecurityNote,
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingXs),
        TextButton(
          key: const ValueKey<String>(AuthKeys.supportLink),
          onPressed: () => _openSupportSheet(context),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.onPrimaryContainer,
            textStyle: AppTextStyles.labelSm,
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(AppStrings.loginSupportLink),
        ),
      ],
    );
  }
}
