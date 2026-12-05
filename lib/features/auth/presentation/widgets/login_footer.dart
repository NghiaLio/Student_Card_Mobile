import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/auth/analytics/auth_keys.dart';
import 'package:student_card_mobile/shared/strings/app_strings.dart';

class LoginFooter extends StatelessWidget {
  const LoginFooter({super.key});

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
          onPressed: () {},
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
