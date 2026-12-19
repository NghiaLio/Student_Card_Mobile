import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/error/api_exception.dart';
import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/features/wallet/data/datasources/local/wallet_local_datasource.dart';
import 'package:student_card_mobile/features/wallet/data/datasources/remote/wallet_remote_datasource.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_mock_resolver.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/wallet_snapshot_entity.dart';
import 'package:student_card_mobile/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/payment_receipt.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/pending_payment.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';

class WalletRepositoryImpl implements WalletRepository {
  WalletRepositoryImpl({
    WalletRemoteDataSource? remoteDataSource,
    WalletLocalDataSource? localDataSource,
  }) : _remote = remoteDataSource,
       _local = localDataSource ?? WalletLocalDataSource();

  final WalletRemoteDataSource? _remote;
  final WalletLocalDataSource _local;

  @override
  Future<WalletSnapshotEntity?> readCachedSnapshot() =>
      _local.readCachedSnapshot();

  @override
  Future<void> saveCachedSnapshot(WalletSnapshotEntity snapshot) =>
      _local.saveCachedSnapshot(snapshot);

  @override
  Future<ApiResult<Map<String, dynamic>>> getWalletSummary() async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<Map<String, dynamic>>.success(
          await _remote.getWalletSummary(),
        );
      } on ApiException catch (e) {
        return ApiResult<Map<String, dynamic>>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return const ApiResult<Map<String, dynamic>>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> getTopUpConfig() async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<Map<String, dynamic>>.success(
          await _remote.getTopUpConfig(),
        );
      } on ApiException catch (e) {
        return ApiResult<Map<String, dynamic>>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return const ApiResult<Map<String, dynamic>>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<ApiResult<List<WalletTxItem>>> getWalletTransactions({
    int limit = 30,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<List<WalletTxItem>>.success(
          await _remote.getWalletTransactions(limit: limit),
        );
      } on ApiException catch (e) {
        return ApiResult<List<WalletTxItem>>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return const ApiResult<List<WalletTxItem>>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<ApiResult<List<WalletTxItem>>> getCardPayments({
    int limit = 30,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<List<WalletTxItem>>.success(
          await _remote.getCardPayments(limit: limit),
        );
      } on ApiException catch (e) {
        return ApiResult<List<WalletTxItem>>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return const ApiResult<List<WalletTxItem>>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> createTopUp({
    required int amount,
    required String method,
    required String idempotencyKey,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<Map<String, dynamic>>.success(
          await _remote.createTopUp(
            amount: amount,
            method: method,
            idempotencyKey: idempotencyKey,
          ),
        );
      } on ApiException catch (e) {
        return ApiResult<Map<String, dynamic>>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return const ApiResult<Map<String, dynamic>>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> getTopUpStatus(String txCode) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<Map<String, dynamic>>.success(
          await _remote.getTopUpStatus(txCode),
        );
      } on ApiException catch (e) {
        return ApiResult<Map<String, dynamic>>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return const ApiResult<Map<String, dynamic>>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> getActiveTopUp() async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<Map<String, dynamic>>.success(
          await _remote.getActiveTopUp(),
        );
      } on ApiException catch (e) {
        return ApiResult<Map<String, dynamic>>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return const ApiResult<Map<String, dynamic>>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> confirmTopUp(String txCode) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<Map<String, dynamic>>.success(
          await _remote.confirmTopUp(txCode),
        );
      } on ApiException catch (e) {
        return ApiResult<Map<String, dynamic>>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return const ApiResult<Map<String, dynamic>>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> regenerateTopUpQr(
    String txCode,
  ) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<Map<String, dynamic>>.success(
          await _remote.regenerateTopUpQr(txCode),
        );
      } on ApiException catch (e) {
        return ApiResult<Map<String, dynamic>>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return const ApiResult<Map<String, dynamic>>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<ApiResult<PendingPayment>> resolvePayment(String rawCode) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<PendingPayment>.success(
          await _remote.resolvePayment(rawCode),
        );
      } on ApiException catch (e) {
        return ApiResult<PendingPayment>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return ApiResult<PendingPayment>.success(
      WalletMockResolver.resolve(rawCode),
    );
  }

  @override
  Future<ApiResult<PaymentReceipt>> executePayment({
    required String posCode,
    required int amount,
    required String idempotencyKey,
    required String pin,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<PaymentReceipt>.success(
          await _remote.executePayment(
            posCode: posCode,
            amount: amount,
            idempotencyKey: idempotencyKey,
            pin: pin,
          ),
        );
      } on ApiException catch (e) {
        return ApiResult<PaymentReceipt>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return const ApiResult<PaymentReceipt>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }
}
