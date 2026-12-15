import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/core/utils/json_value_parser.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_tx_dto.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/wallet_snapshot_entity.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';

class WalletLocalDataSource {
  WalletLocalDataSource({AppCacheStorage? cacheStorage})
    : _cacheStorage = cacheStorage ?? InMemoryAppCacheStorage();

  static const String _cacheKey = 'cache_wallet_snapshot';

  final AppCacheStorage _cacheStorage;

  Future<WalletSnapshotEntity?> readCachedSnapshot() async {
    final json = await _cacheStorage.readJson(_cacheKey);
    if (json == null) return null;
    final rawWalletTx = json['wallet_transactions'];
    final rawCardPay = json['card_payments'];
    return WalletSnapshotEntity(
      balance: JsonValueParser.asInt(json['balance']) ?? 0,
      hideBalance: json['hide_balance'] == true,
      nextTxCounter: JsonValueParser.asInt(json['next_tx_counter']) ?? 1,
      walletStatus: JsonValueParser.asString(
        json['wallet_status'],
        defaultValue: 'ACTIVE',
      ),
      walletTransactions: rawWalletTx is List
          ? rawWalletTx
                .whereType<Map<dynamic, dynamic>>()
                .map((e) => WalletTxDto.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const <WalletTxItem>[],
      cardPayments: rawCardPay is List
          ? rawCardPay
                .whereType<Map<dynamic, dynamic>>()
                .map((e) => WalletTxDto.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const <WalletTxItem>[],
    );
  }

  Future<void> saveCachedSnapshot(WalletSnapshotEntity snapshot) {
    return _cacheStorage.writeJson(_cacheKey, <String, dynamic>{
      'balance': snapshot.balance,
      'hide_balance': snapshot.hideBalance,
      'next_tx_counter': snapshot.nextTxCounter,
      'wallet_status': snapshot.walletStatus,
      'wallet_transactions': snapshot.walletTransactions
          .map(_txToJson)
          .toList(),
      'card_payments': snapshot.cardPayments.map(_txToJson).toList(),
    });
  }

  Map<String, dynamic> _txToJson(WalletTxItem item) => <String, dynamic>{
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
