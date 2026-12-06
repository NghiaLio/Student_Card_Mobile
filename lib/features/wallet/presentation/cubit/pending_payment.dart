import 'package:equatable/equatable.dart';

class PendingPayment extends Equatable {
  const PendingPayment({
    required this.posCode,
    required this.merchantName,
    required this.amount,
    required this.orderId,
  });

  final String posCode;
  final String merchantName;
  final int amount;
  final String orderId;

  String get merchantLine => '$posCode · $merchantName';

  @override
  List<Object?> get props => <Object?>[posCode, merchantName, amount, orderId];
}
