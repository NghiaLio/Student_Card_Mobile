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
import 'package:student_card_mobile/features/wallet/presentation/widgets/pay_receipt_row.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/pay_result_hero.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class PaymentFailurePage extends StatelessWidget {
  const PaymentFailurePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<WalletCubit>(
      child: _PaymentFailureView(),
    );
  }
}

class _PaymentFailureView extends StatelessWidget {
  const _PaymentFailureView();

  @override
  Widget build(BuildContext context) {
    final walletState = context.watch<WalletCubit>().state;
    final payment = walletState.pendingPayment;
    final amountText = walletState.lastFailureReason != null
        ? AppFormatters.formatVnd(payment.amount)
        : WalletStrings.payAmountValue;
    final merchantLine = walletState.lastFailureReason != null
        ? payment.merchantLine
        : WalletStrings.payMerchantLine;
    final orderId = walletState.lastFailureReason != null
        ? payment.orderId
        : WalletStrings.payOrderIdValue;
    final reasonBody =
        walletState.lastFailureReason ?? WalletStrings.payFailureReasonBody;
    final statusCode = walletState.lastFailureStatusCode;
    final isFrozen =
        statusCode == 403 ||
        reasonBody.toLowerCase().contains('not active') ||
        reasonBody.toLowerCase().contains('frozen') ||
        reasonBody.toLowerCase().contains('khóa');
    final isPending503 = statusCode == 503;
    final bannerTitle = isPending503
        ? WalletStrings.payResumePendingTitle
        : (isFrozen
              ? WalletStrings.payFrozenTitle
              : WalletStrings.payFailureReasonTitle);
    final retryLabel = isPending503
        ? WalletStrings.payResumeAction
        : WalletStrings.payFailureRetry;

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
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      PayResultHero(
                        icon: Icons.error,
                        badgeColor: AppColors.errorContainer,
                        iconColor: AppColors.onErrorContainer,
                        title: WalletStrings.payFailureTitle,
                        amount: amountText,
                        merchant: merchantLine,
                      ),
                      const SizedBox(height: AppDimensions.spacingXl),
                      AppNoticeBanner(
                        icon: Icons.info,
                        title: bannerTitle,
                        message: reasonBody,
                        tone: isPending503
                            ? AppNoticeTone.warning
                            : AppNoticeTone.error,
                      ),
                      const SizedBox(height: AppDimensions.spacingMd),
                      _FailureReceiptCard(orderId: orderId),
                      const SizedBox(height: AppDimensions.spacingMd),
                      const Text(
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
                  if (!isFrozen) ...<Widget>[
                    const SizedBox(width: AppDimensions.spacingSm),
                    Expanded(
                      child: AppButton(
                        key: const ValueKey<String>(
                          WalletKeys.payFailureRetryButton,
                        ),
                        label: retryLabel,
                        expanded: true,
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else if (payment.posCode.isNotEmpty &&
                              payment.amount > 0) {
                            context.go(AppRoutes.payConfirm);
                          } else {
                            context.go(AppRoutes.wallet);
                          }
                        },
                      ),
                    ),
                  ],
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
  const _FailureReceiptCard({required this.orderId});

  final String orderId;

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
            PayReceiptRow(
              label: WalletStrings.receiptOrderIdLabel,
              value: orderId,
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
