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

class PaymentFailurePage extends StatelessWidget {
  const PaymentFailurePage({super.key});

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
                        icon: Icons.error,
                        badgeColor: AppColors.errorContainer,
                        iconColor: AppColors.onErrorContainer,
                        title: WalletStrings.payFailureTitle,
                        amount: WalletStrings.payAmountValue,
                        merchant: WalletStrings.payMerchantLine,
                      ),
                      SizedBox(height: AppDimensions.spacingXl),
                      AppNoticeBanner(
                        icon: Icons.info,
                        title: WalletStrings.payFailureReasonTitle,
                        message: WalletStrings.payFailureReasonBody,
                        tone: AppNoticeTone.error,
                      ),
                      SizedBox(height: AppDimensions.spacingMd),
                      _FailureReceiptCard(),
                      SizedBox(height: AppDimensions.spacingMd),
                      Text(
                        WalletStrings.payFailureRetryNote,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySm,
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: <Widget>[
                  Expanded(
                    child: AppButton(
                      key: const ValueKey<String>(
                        WalletKeys.payFailureHistoryButton,
                      ),
                      label: WalletStrings.payFailureCheckHistory,
                      variant: AppButtonVariant.secondary,
                      expanded: true,
                      onPressed: () => context.go(AppRoutes.wallet),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Expanded(
                    child: AppButton(
                      key: const ValueKey<String>(
                        WalletKeys.payFailureRetryButton,
                      ),
                      label: WalletStrings.payFailureRetry,
                      expanded: true,
                      onPressed: () => context.pop(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FailureReceiptCard extends StatelessWidget {
  const _FailureReceiptCard();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: WalletStrings.receiptSemanticTitle,
      child: AppCard(
        padding: EdgeInsets.zero,
        key: const ValueKey<String>(WalletKeys.payFailureScreen),
        child: Column(
          children: <Widget>[
            const PayReceiptRow(
              label: WalletStrings.receiptOrderIdLabel,
              value: WalletStrings.payOrderIdValue,
            ),
            const Divider(height: AppDimensions.outlineWidth),
            PayReceiptRow(
              label: WalletStrings.payFailureStatusLabel,
              value: WalletStrings.payFailureStatusValue,
              valueStyle: AppTextStyles.labelSm.copyWith(
                color: AppColors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
