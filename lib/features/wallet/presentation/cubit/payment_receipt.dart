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
    final payment = json['payment'] is Map
        ? Map<String, dynamic>.from(json['payment'] as Map)
        : json;
    final posCode =
        (payment['merchant_code'] ??
                payment['pos_code'] ??
                json['pos_code'] ??
                '')
            .toString();
    final merchantName =
        (payment['merchant_name'] ?? json['merchant_name'] ?? '').toString();
    final fallbackLine = merchantName.isEmpty
        ? posCode
        : (posCode.isEmpty ? merchantName : '$posCode · $merchantName');
    final line = (json['merchant_line'] ?? fallbackLine).toString();
    return PaymentReceipt(
      orderId: (payment['id'] ?? payment['order_id'] ?? json['order_id'] ?? '')
          .toString(),
      merchantLine: line,
      amount: ((payment['amount'] ?? json['amount']) as num?)?.toInt() ?? 0,
      balanceAfter:
          ((json['wallet_balance'] ?? json['balance_after']) as num?)
              ?.toInt() ??
          0,
      txCounter: ((json['counter'] ?? json['tx_counter']) as num?)?.toInt() ?? 0,
      timeLabel:
          (payment['completed_at'] ??
                  json['time_label'] ??
                  json['paid_at'] ??
                  '')
              .toString(),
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
