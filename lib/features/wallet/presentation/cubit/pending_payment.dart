import 'package:equatable/equatable.dart';

class PendingPayment extends Equatable {
  const PendingPayment({
    required this.posCode,
    required this.merchantName,
    required this.amount,
    required this.orderId,
  });

  factory PendingPayment.fromJson(Map<String, dynamic> json) {
    return PendingPayment(
      posCode: (json['pos_code'] ?? json['merchant_code'] ?? '').toString(),
      merchantName: (json['merchant_name'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      orderId: (json['order_id'] ?? '').toString(),
    );
  }

  final String posCode;
  final String merchantName;
  final int amount;
  final String orderId;

  String get merchantLine => '$posCode · $merchantName';

  @override
  List<Object?> get props => <Object?>[posCode, merchantName, amount, orderId];
}
