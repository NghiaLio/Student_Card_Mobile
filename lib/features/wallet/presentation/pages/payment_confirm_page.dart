import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class PaymentConfirmPage extends StatelessWidget {
  const PaymentConfirmPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(WalletKeys.payConfirmScreen),
            title: WalletStrings.payConfirmTitle,
            subtitle: WalletStrings.payConfirmSubtitle,
            onBack: () => context.pop(),
          ),
          const Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimensions.pageMargin,
                vertical: AppDimensions.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _PayAmountCard(),
                  SizedBox(height: AppDimensions.spacingXl),
                  Text(
                    WalletStrings.payDetailsTitle,
                    style: AppTextStyles.titleLg,
                  ),
                  SizedBox(height: AppDimensions.spacingMd),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        _PayDetailRow(
                          label: WalletStrings.payOrderIdLabel,
                          value: WalletStrings.payOrderIdValue,
                        ),
                        Divider(height: AppDimensions.outlineWidth),
                        _PayDetailRow(
                          label: WalletStrings.payCurrentBalanceLabel,
                          value: WalletStrings.payCurrentBalanceValue,
                        ),
                        Divider(height: AppDimensions.outlineWidth),
                        _PayDetailRow(
                          label: WalletStrings.payBalanceAfterLabel,
                          value: WalletStrings.payBalanceAfterValue,
                          valueColor: AppColors.onPrimaryContainer,
                        ),
                        Divider(height: AppDimensions.outlineWidth),
                        _PayDetailRow(
                          label: WalletStrings.payTxCounterLabel,
                          value: WalletStrings.payTxCounterValue,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppDimensions.spacingXl),
                  AppNoticeBanner(
                    icon: Icons.verified_user,
                    message: WalletStrings.paySafetyNote,
                    tone: AppNoticeTone.neutral,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.spacingMd,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  key: const ValueKey<String>(WalletKeys.payCancelButton),
                  label: WalletStrings.payCancel,
                  variant: AppButtonVariant.secondary,
                  expanded: true,
                  onPressed: () => context.pop(),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                flex: 2,
                child: AppButton(
                  key: const ValueKey<String>(WalletKeys.payConfirmPinButton),
                  label: WalletStrings.payConfirmPin,
                  expanded: true,
                  onPressed: () =>
                      context.push(AppRoutes.pinVerify, extra: 'payment'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PayAmountCard extends StatelessWidget {
  const _PayAmountCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            WalletStrings.payAmountLabel,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm,
          ),
          Text(
            WalletStrings.payAmountValue,
            textAlign: TextAlign.center,
            style: AppTextStyles.displayLgMobile.copyWith(
              fontFamily: AppFonts.monoFallback,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          Text(
            WalletStrings.payMerchantLine,
            textAlign: TextAlign.center,
            style: AppTextStyles.labelLg.copyWith(
              color: AppColors.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _PayDetailRow extends StatelessWidget {
  const _PayDetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingLg,
        vertical: AppDimensions.spacingMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(
            child: Text(label, style: AppTextStyles.bodySm),
          ),
          const SizedBox(width: AppDimensions.spacingMd),
          Text(
            value,
            style: AppTextStyles.monoMd.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}
