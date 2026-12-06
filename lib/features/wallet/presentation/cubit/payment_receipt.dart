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
