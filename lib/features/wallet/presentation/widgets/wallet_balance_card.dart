import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class WalletBalanceCard extends StatelessWidget {
  const WalletBalanceCard({
    this.balanceText = WalletStrings.balanceValue,
    this.hideBalance = false,
    this.onToggleHideBalance,
    this.onPay,
    this.onTopUp,
    super.key,
  });

  final String balanceText;
  final bool hideBalance;
  final VoidCallback? onToggleHideBalance;
  final VoidCallback? onPay;
  final VoidCallback? onTopUp;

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
                  WalletStrings.balanceLabel,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              if (onToggleHideBalance != null)
                InkWell(
                  onTap: onToggleHideBalance,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.spacingXs),
                    child: Icon(
                      hideBalance
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: AppDimensions.iconSizeSm,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          Text(
            hideBalance ? '•••.••• đ' : balanceText,
            style: AppTextStyles.displayLgMobile.copyWith(
              fontFamily: AppFonts.monoFallback,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  key: const ValueKey<String>(WalletKeys.payButton),
                  label: WalletStrings.payAction,
                  icon: Icons.qr_code_2,
                  compact: true,
                  expanded: true,
                  onPressed: onPay ?? () {},
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: AppButton(
                  key: const ValueKey<String>(WalletKeys.topUpButton),
                  label: WalletStrings.topUpAction,
                  icon: Icons.add,
                  compact: true,
                  expanded: true,
                  variant: AppButtonVariant.secondary,
                  onPressed: onTopUp ?? () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
