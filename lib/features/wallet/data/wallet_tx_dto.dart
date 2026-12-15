import 'package:student_card_mobile/core/utils/json_value_parser.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';

abstract final class WalletTxDto {
  static WalletTxItem fromJson(Map<String, dynamic> json) {
    final type = JsonValueParser.asString(
      json['entry_type'] ??
          json['type'] ??
          json['tx_type'] ??
          json['direction'],
    ).toUpperCase();
    final isCredit =
        json['is_credit'] == true ||
        type == 'CREDIT' ||
        type == 'TOP_UP' ||
        type == 'TOPUP' ||
        type == 'IN';
    final isCardPayment =
        json['is_card_payment'] == true ||
        json['merchant_code'] != null ||
        json['pos_code'] != null;
    final parsedTitle = JsonValueParser.asString(
      json['title'] ??
          json['merchant_name'] ??
          json['description'] ??
          json['merchant_code'],
    );
    final title = parsedTitle.isNotEmpty
        ? parsedTitle
        : (isCredit
              ? WalletStrings.txDefaultCreditTitle
              : WalletStrings.txDefaultDebitTitle);

    return WalletTxItem(
      id: JsonValueParser.asString(json['id']),
      title: title,
      meta: JsonValueParser.asString(
        json['meta'] ?? json['completed_at'] ?? json['created_at'],
      ),
      amount: (JsonValueParser.asInt(json['amount']) ?? 0).abs(),
      isCredit: isCredit,
      isCardPayment: isCardPayment,
      orderId: JsonValueParser.asNullableString(
        json['order_id'] ??
            json['tx_code'] ??
            json['idempotency_key'] ??
            json['ledger_transaction_id'],
      ),
      txNumber: JsonValueParser.asInt(json['tx_number'] ?? json['counter']),
      status: JsonValueParser.asString(
        json['status'],
        defaultValue: 'COMPLETED',
      ),
    );
  }
}
