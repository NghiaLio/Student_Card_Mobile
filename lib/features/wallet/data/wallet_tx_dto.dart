import 'package:student_card_mobile/core/utils/json_value_parser.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';

abstract final class WalletTxDto {
  static WalletTxItem fromJson(Map<String, dynamic> json) {
    return WalletTxItem(
      id: JsonValueParser.asString(json['id']),
      title: JsonValueParser.asString(json['title'] ?? json['merchant_name']),
      meta: JsonValueParser.asString(json['meta'] ?? json['created_at']),
      amount: JsonValueParser.asInt(json['amount']) ?? 0,
      isCredit: json['is_credit'] == true,
      isCardPayment: json['is_card_payment'] == true,
      orderId: JsonValueParser.asNullableString(json['order_id']),
      txNumber: JsonValueParser.asInt(json['tx_number']),
      status: JsonValueParser.asString(json['status'], defaultValue: 'COMPLETED'),
    );
  }
}
