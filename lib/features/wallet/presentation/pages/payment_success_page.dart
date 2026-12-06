import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

class PaymentSuccessPage extends StatelessWidget {
  const PaymentSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<WalletCubit>(
      child: _PaymentSuccessView(),
    );
  }
}

class _PaymentSuccessView extends StatelessWidget {
  const _PaymentSuccessView();

  @override
  Widget build(BuildContext context) {
    final receipt = context.watch<WalletCubit>().state.lastReceipt;
    final amountText = receipt != null
        ? AppFormatters.formatVnd(receipt.amount)
        : WalletStrings.payAmountValue;
    final merchantLine = receipt?.merchantLine ?? WalletStrings.payMerchantLine;
    final orderId = receipt?.orderId ?? WalletStrings.payOrderIdValue;
    final signatureText = receipt != null
        ? 'ECDSA Verified · TX #${receipt.txCounter}'
        : WalletStrings.receiptSignatureValue;
    final timeText = receipt?.timeLabel ?? WalletStrings.receiptTimeValue;
    final balanceAfterText = receipt != null
        ? AppFormatters.formatVnd(receipt.balanceAfter)
        : WalletStrings.payBalanceAfterValue;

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
                        icon: Icons.check_circle,
                        badgeColor: AppColors.successContainer,
                        iconColor: AppColors.onSuccessContainer,
                        title: WalletStrings.paySuccessTitle,
                        amount: amountText,
                        merchant: merchantLine,
                      ),
                      const SizedBox(height: AppDimensions.spacingXl),
                      _ReceiptCard(
                        orderId: orderId,
                        signatureText: signatureText,
                        timeText: timeText,
                        balanceAfterText: balanceAfterText,
                      ),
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
  const _ReceiptCard({
    required this.orderId,
    required this.signatureText,
    required this.timeText,
    required this.balanceAfterText,
  });

  final String orderId;
  final String signatureText;
  final String timeText;
  final String balanceAfterText;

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
            InkWell(
              onTap: () {
                Clipboard.setData(ClipboardData(text: orderId));
                showAppSnackBar(context, 'Đã sao chép mã đơn $orderId');
              },
              child: PayReceiptRow(
                label: WalletStrings.receiptOrderIdLabel,
                value: orderId,
              ),
            ),
            const Divider(height: AppDimensions.outlineWidth),
            PayReceiptRow(
              label: WalletStrings.receiptSignatureLabel,
              value: signatureText,
              valueStyle: AppTextStyles.labelSm.copyWith(
                color: AppColors.success,
              ),
            ),
            const Divider(height: AppDimensions.outlineWidth),
            PayReceiptRow(
              label: WalletStrings.receiptTimeLabel,
              value: timeText,
            ),
            const Divider(height: AppDimensions.outlineWidth),
            PayReceiptRow(
              label: WalletStrings.receiptBalanceLabel,
              value: balanceAfterText,
              valueColor: AppColors.onPrimaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}
