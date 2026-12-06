import 'package:equatable/equatable.dart';

class PaymentReceipt extends Equatable {
  const PaymentReceipt({
    required this.orderId,
    required this.merchantLine,
    required this.amount,
    required this.balanceAfter,
    required this.txCounter,
    required this.timeLabel,
  });

  factory PaymentReceipt.fromJson(Map<String, dynamic> json) {
    final posCode = (json['pos_code'] ?? '').toString();
    final merchantName = (json['merchant_name'] ?? '').toString();
    final line = (json['merchant_line'] ?? '$posCode · $merchantName').toString();
    return PaymentReceipt(
      orderId: (json['order_id'] ?? '').toString(),
      merchantLine: line,
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      balanceAfter: (json['balance_after'] as num?)?.toInt() ?? 0,
      txCounter: (json['tx_counter'] as num?)?.toInt() ?? 0,
      timeLabel: (json['time_label'] ?? json['paid_at'] ?? '').toString(),
    );
  }

  final String orderId;
  final String merchantLine;
  final int amount;
  final int balanceAfter;
  final int txCounter;
  final String timeLabel;

  @override
  List<Object?> get props => <Object?>[
    orderId,
    merchantLine,
    amount,
    balanceAfter,
    txCounter,
    timeLabel,
  ];
}
