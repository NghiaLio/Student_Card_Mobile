import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/wallet_snapshot_entity.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/payment_receipt.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/pending_payment.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';

/// Contract for student wallet balance, ledger, top-ups, and POS payments.
abstract class WalletRepository {
  /// Restores the last cached wallet snapshot from local storage.
  Future<WalletSnapshotEntity?> readCachedSnapshot();

  /// Persists [snapshot] into local cache.
  Future<void> saveCachedSnapshot(WalletSnapshotEntity snapshot);

  /// Fetches wallet balance and status for the current student.
  Future<ApiResult<Map<String, dynamic>>> getWalletSummary();

  /// Fetches top-up configuration limits and payment methods.
  Future<ApiResult<Map<String, dynamic>>> getTopUpConfig();

  /// Fetches wallet ledger transactions.
  Future<ApiResult<List<WalletTxItem>>> getWalletTransactions({int limit = 30});

  /// Fetches card/ECDSA payment transactions.
  Future<ApiResult<List<WalletTxItem>>> getCardPayments({int limit = 30});

  /// Creates a top-up request with [amount], [method], and [idempotencyKey].
  Future<ApiResult<Map<String, dynamic>>> createTopUp({
    required int amount,
    required String method,
    required String idempotencyKey,
  });

  /// Checks status of a pending top-up [txCode].
  Future<ApiResult<Map<String, dynamic>>> getTopUpStatus(String txCode);

  /// Fetches active pending or recently completed top-up order for recovery.
  Future<ApiResult<Map<String, dynamic>>> getActiveTopUp();

  /// Confirms completion of top-up [txCode].
  Future<ApiResult<Map<String, dynamic>>> confirmTopUp(String txCode);

  /// Regenerates VietQR payload for expired top-up [txCode].
  Future<ApiResult<Map<String, dynamic>>> regenerateTopUpQr(String txCode);

  /// Resolves a scanned QR or POS code into a [PendingPayment].
  Future<ApiResult<PendingPayment>> resolvePayment(String rawCode);

  /// Executes an atomic wallet payment with [pin] and [idempotencyKey].
  Future<ApiResult<PaymentReceipt>> executePayment({
    required String posCode,
    required int amount,
    required String idempotencyKey,
    required String pin,
  });
}
