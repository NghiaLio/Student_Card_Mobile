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

  factory WalletTxItem.fromJson(Map<String, dynamic> json) {
    return WalletTxItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? json['merchant_name'] ?? '').toString(),
      meta: (json['meta'] ?? json['created_at'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      isCredit: json['is_credit'] == true,
      isCardPayment: json['is_card_payment'] == true,
      orderId: json['order_id']?.toString(),
      txNumber: (json['tx_number'] as num?)?.toInt(),
      status: (json['status'] ?? 'COMPLETED').toString(),
    );
  }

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
