import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';

class PayResultHero extends StatelessWidget {
  const PayResultHero({
    required this.icon,
    required this.badgeColor,
    required this.iconColor,
    required this.title,
    required this.amount,
    required this.merchant,
    super.key,
  });

  final IconData icon;
  final Color badgeColor;
  final Color iconColor;
  final String title;
  final String amount;
  final String merchant;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          width: AppDimensions.statusHeroSize,
          height: AppDimensions.statusHeroSize,
          decoration: BoxDecoration(
            color: badgeColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: AppDimensions.iconSizeXl, color: iconColor),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        Text(title, style: AppTextStyles.headlineMd),
        const SizedBox(height: AppDimensions.spacingXs),
        Text(
          amount,
          style: AppTextStyles.displayLgMobile.copyWith(
            fontFamily: AppFonts.monoFallback,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingXs),
        Text(merchant, style: AppTextStyles.bodySm),
      ],
    );
  }
}
