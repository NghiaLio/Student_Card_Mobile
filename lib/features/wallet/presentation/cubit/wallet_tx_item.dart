import 'package:equatable/equatable.dart';

import 'package:student_card_mobile/core/utils/formatters.dart';

class WalletTxItem extends Equatable {
  const WalletTxItem({
    required this.id,
    required this.title,
    required this.meta,
    required this.amount,
    required this.isCredit,
    required this.isCardPayment,
    this.orderId,
    this.txNumber,
    this.status = 'COMPLETED',
  });

  final String id;
  final String title;
  final String meta;
  final int amount;
  final bool isCredit;
  final bool isCardPayment;
  final String? orderId;
  final int? txNumber;
  final String status;

  String get signedAmountText {
    if (isCardPayment) return AppFormatters.formatVnd(amount);
    final prefix = isCredit ? '+' : '-';
    return '$prefix${AppFormatters.formatVnd(amount)}';
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    meta,
    amount,
    isCredit,
    isCardPayment,
    orderId,
    txNumber,
    status,
  ];
}
