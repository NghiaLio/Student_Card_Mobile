import 'package:student_card_mobile/features/wallet/presentation/cubit/pending_payment.dart';

abstract final class WalletMockResolver {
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
