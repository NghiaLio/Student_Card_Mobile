import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
          child: Image.asset(
            'assets/images/app_logo.png',
            width: AppDimensions.logoSize,
            height: AppDimensions.logoSize,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        const AppBadge(
          label: AppStrings.loginBrandBadge,
          tone: AppBadgeTone.primary,
          showDot: false,
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        const Text(
          AppStrings.loginTitle,
          style: AppTextStyles.headlineLg,
        ),
        const SizedBox(height: AppDimensions.spacingXs),
        Text(
          AppStrings.loginSubtitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
