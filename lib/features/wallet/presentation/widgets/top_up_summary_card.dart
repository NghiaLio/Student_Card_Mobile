import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class TopUpSummaryCard extends StatelessWidget {
  const TopUpSummaryCard({required this.balanceAfter, super.key});

  final int balanceAfter;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  WalletStrings.topUpFeeLabel,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                WalletStrings.topUpFeeValue,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const Divider(height: AppDimensions.spacingLg),
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  WalletStrings.topUpBalanceAfterLabel,
                  style: AppTextStyles.labelLg,
                ),
              ),
              Text(
                AppFormatters.formatVnd(balanceAfter),
                style: AppTextStyles.monoMd.copyWith(
                  color: AppColors.onPrimaryContainer,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
