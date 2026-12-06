import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/pay_receipt_row.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/pay_result_hero.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class PaymentSuccessPage extends StatelessWidget {
  const PaymentSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.spacingXl,
          ),
          child: Column(
            children: <Widget>[
              const Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      PayResultHero(
                        icon: Icons.check_circle,
                        badgeColor: AppColors.successContainer,
                        iconColor: AppColors.onSuccessContainer,
                        title: WalletStrings.paySuccessTitle,
                        amount: WalletStrings.payAmountValue,
                        merchant: WalletStrings.payMerchantLine,
                      ),
                      SizedBox(height: AppDimensions.spacingXl),
                      _ReceiptCard(),
                    ],
                  ),
                ),
              ),
              AppButton(
                key: const ValueKey<String>(WalletKeys.goHomeButton),
                label: WalletStrings.goHome,
                expanded: true,
                onPressed: () => context.go(AppRoutes.dashboard),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: WalletStrings.receiptSemanticTitle,
      child: AppCard(
        padding: EdgeInsets.zero,
        key: const ValueKey<String>(WalletKeys.paySuccessScreen),
        child: Column(
          children: <Widget>[
            const PayReceiptRow(
              label: WalletStrings.receiptOrderIdLabel,
              value: WalletStrings.payOrderIdValue,
            ),
            const Divider(height: AppDimensions.outlineWidth),
            PayReceiptRow(
              label: WalletStrings.receiptSignatureLabel,
              value: WalletStrings.receiptSignatureValue,
              valueStyle: AppTextStyles.labelSm.copyWith(
                color: AppColors.success,
              ),
            ),
            const Divider(height: AppDimensions.outlineWidth),
            const PayReceiptRow(
              label: WalletStrings.receiptTimeLabel,
              value: WalletStrings.receiptTimeValue,
            ),
            const Divider(height: AppDimensions.outlineWidth),
            const PayReceiptRow(
              label: WalletStrings.receiptBalanceLabel,
              value: WalletStrings.payBalanceAfterValue,
              valueColor: AppColors.onPrimaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}
