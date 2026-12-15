import 'package:student_card_mobile/core/utils/json_value_parser.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_tx_dto.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_state.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';

abstract final class WalletCacheMapper {
  static const String cacheKey = 'cache_wallet_snapshot';

  static Map<String, dynamic> toJson(WalletState state) => <String, dynamic>{
    'balance': state.balance,
    'hide_balance': state.hideBalance,
    'next_tx_counter': state.nextTxCounter,
    'wallet_status': state.walletStatus,
    'wallet_transactions': state.walletTransactions.map(_txToJson).toList(),
    'card_payments': state.cardPayments.map(_txToJson).toList(),
  };

  static WalletState applyFromJson(
    WalletState current,
    Map<String, dynamic> json,
  ) {
    final rawWalletTx = json['wallet_transactions'];
    final rawCardPay = json['card_payments'];
    return current.copyWith(
      balance: JsonValueParser.asInt(json['balance']) ?? current.balance,
      hideBalance: (json['hide_balance'] as bool?) ?? current.hideBalance,
      nextTxCounter:
          JsonValueParser.asInt(json['next_tx_counter']) ??
          current.nextTxCounter,
      walletStatus: JsonValueParser.asString(
        json['wallet_status'],
        defaultValue: current.walletStatus,
      ),
      walletTransactions: rawWalletTx is List
          ? rawWalletTx
                .whereType<Map<dynamic, dynamic>>()
                .map(
                  (item) => WalletTxDto.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : current.walletTransactions,
      cardPayments: rawCardPay is List
          ? rawCardPay
                .whereType<Map<dynamic, dynamic>>()
                .map(
                  (item) => WalletTxDto.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : current.cardPayments,
    );
  }

  static Map<String, dynamic> _txToJson(WalletTxItem item) => <String, dynamic>{
    'id': item.id,
    'title': item.title,
    'meta': item.meta,
    'amount': item.amount,
    'is_credit': item.isCredit,
    'is_card_payment': item.isCardPayment,
    'order_id': item.orderId,
    'tx_number': item.txNumber,
    'status': item.status,
  };
}
