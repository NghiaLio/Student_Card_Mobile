import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/payment_receipt.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/pending_payment.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_state.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';

abstract final class WalletMockResolver {
  static WalletState executeMockPayment(
    WalletState state, {
    int? chipTxCounter,
  }) {
    final payment = state.pendingPayment;
    if (state.balance < payment.amount) {
      return state.copyWith(
        lastFailureReason: WalletStrings.payFailureReasonBody,
      );
    }
    final newBalance = state.balance - payment.amount;
    final txNum = chipTxCounter ?? state.nextTxCounter;
    final now = DateTime.now();
    final timeStr =
        '${AppFormatters.formatDateVi(now)} · '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';

    final walletTx = WalletTxItem(
      id: 'w-${now.millisecondsSinceEpoch}',
      title: payment.merchantName,
      meta: '$timeStr · ${payment.posCode}',
      amount: payment.amount,
      isCredit: false,
      isCardPayment: false,
      orderId: payment.orderId,
    );
    final cardTx = WalletTxItem(
      id: 'c-${now.millisecondsSinceEpoch}',
      title: '${payment.posCode} · TX #$txNum',
      meta: '${payment.orderId} · COMPLETED',
      amount: payment.amount,
      isCredit: false,
      isCardPayment: true,
      orderId: payment.orderId,
      txNumber: txNum,
    );
    final receipt = PaymentReceipt(
      orderId: payment.orderId,
      merchantLine: payment.merchantLine,
      amount: payment.amount,
      balanceAfter: newBalance,
      txCounter: txNum,
      timeLabel: timeStr,
    );
    return state.copyWith(
      balance: newBalance,
      walletTransactions: <WalletTxItem>[walletTx, ...state.walletTransactions],
      cardPayments: <WalletTxItem>[cardTx, ...state.cardPayments],
      nextTxCounter: txNum + 1,
      lastReceipt: receipt,
      clearFailure: true,
    );
  }
  static PendingPayment resolve(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    final (String pos, String merchant, int amount) = switch (code) {
      String c when c.contains('LIBRARY') => (
        'LIBRARY-POS',
        'In & photo tài liệu',
        12000,
      ),
      String c when c.contains('CAFE') || c.contains('COFFEE') => (
        'CAFE-CAMPUS',
        'Cà phê sân trường',
        35000,
      ),
      String c when c.contains('PARKING') => (
        'PARKING-A1',
        'Vé gửi xe tháng',
        60000,
      ),
      _ => (
        code.isEmpty ? 'CANTEEN-01' : code,
        'Thanh toán quầy POS',
        25000,
      ),
    };
    final now = DateTime.now();
    final orderId =
        'pos-${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}-'
        '${(now.millisecond + 1).toString().padLeft(4, '0')}';
    return PendingPayment(
      posCode: pos,
      merchantName: merchant,
      amount: amount,
      orderId: orderId,
    );
  }
}
