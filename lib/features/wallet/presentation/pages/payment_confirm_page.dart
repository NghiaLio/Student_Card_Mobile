import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class PaymentConfirmPage extends StatelessWidget {
  const PaymentConfirmPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<WalletCubit>(
      child: _PaymentConfirmView(),
    );
  }
}

class _PaymentConfirmView extends StatelessWidget {
  const _PaymentConfirmView();

  @override
  Widget build(BuildContext context) {
    final walletState = context.watch<WalletCubit>().state;
    final payment = walletState.pendingPayment;
    final currentBalance = walletState.balance;
    final balanceAfter = currentBalance - payment.amount;
    final insufficient = balanceAfter < 0;
    final nextTxLabel = 'TX #${walletState.nextTxCounter}';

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
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageMargin,
                vertical: AppDimensions.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _PayAmountCard(
                    amountText: AppFormatters.formatVnd(payment.amount),
                    merchantLine: payment.merchantLine,
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  const Text(
                    WalletStrings.payDetailsTitle,
                    style: AppTextStyles.titleLg,
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: <Widget>[
                        _PayDetailRow(
                          label: WalletStrings.payOrderIdLabel,
                          value: payment.orderId,
                        ),
                        const Divider(height: AppDimensions.outlineWidth),
                        _PayDetailRow(
                          label: WalletStrings.payCurrentBalanceLabel,
                          value: AppFormatters.formatVnd(currentBalance),
                        ),
                        const Divider(height: AppDimensions.outlineWidth),
                        _PayDetailRow(
                          label: WalletStrings.payBalanceAfterLabel,
                          value: AppFormatters.formatVnd(balanceAfter),
                          valueColor: insufficient
                              ? AppColors.error
                              : AppColors.onPrimaryContainer,
                        ),
                        const Divider(height: AppDimensions.outlineWidth),
                        _PayDetailRow(
                          label: WalletStrings.payTxCounterLabel,
                          value: nextTxLabel,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  if (insufficient)
                    AppNoticeBanner(
                      icon: Icons.error_outline,
                      tone: AppNoticeTone.error,
                      title: WalletStrings.payFailureReasonTitle,
                      message: WalletStrings.payFailureReasonBody,
                      actionLabel: WalletStrings.topUpAction,
                      onAction: () => context.push(AppRoutes.walletTopUp),
                    )
                  else
                    const AppNoticeBanner(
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
      bottomNavigationBar: AppBottomBar(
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
                onPressed: insufficient
                    ? null
                    : () => context.push(AppRoutes.pinVerify, extra: 'payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PayAmountCard extends StatelessWidget {
  const _PayAmountCard({
    required this.amountText,
    required this.merchantLine,
  });

  final String amountText;
  final String merchantLine;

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
            amountText,
            textAlign: TextAlign.center,
            style: AppTextStyles.displayLgMobile.copyWith(
              fontFamily: AppFonts.monoFallback,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          Text(
            merchantLine,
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
