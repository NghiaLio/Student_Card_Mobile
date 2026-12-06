import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';

class WalletTransactionRow extends StatelessWidget {
  const WalletTransactionRow({
    required this.title,
    required this.meta,
    required this.amount,
    this.amountColor,
    super.key,
  });

  final String title;
  final String meta;
  final String amount;
  final Color? amountColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingLg,
        vertical: AppDimensions.spacingMd,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppTextStyles.labelLg),
                Text(
                  meta,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          Text(
            amount,
            style: AppTextStyles.monoMd.copyWith(
              color: amountColor ?? AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
