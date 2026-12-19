import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_tx_dto.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/payment_receipt.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/pending_payment.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';

class WalletRemoteDataSource {
  const WalletRemoteDataSource({
    required ApiClient apiClient,
    required ApiEndpoints endpoints,
    required SessionStore sessionStore,
  }) : _apiClient = apiClient,
       _endpoints = endpoints,
       _session = sessionStore;

  final ApiClient _apiClient;
  final ApiEndpoints _endpoints;
  final SessionStore _session;

  Future<Map<String, dynamic>> getWalletSummary() async {
    final studentId = _session.studentId ?? '';
    final res = await _apiClient.getMap(
      _endpoints.walletByStudent,
      queryParameters: <String, dynamic>{'student_id': studentId},
    );
    final walletId = (res['id'] ?? res['wallet_id'] ?? '').toString();
    if (walletId.isNotEmpty) {
      _session.walletId = walletId;
    }
    return res;
  }

  Future<Map<String, dynamic>> getTopUpConfig() {
    return _apiClient.getMap(_endpoints.walletTopUpConfig);
  }

  Future<List<WalletTxItem>> getWalletTransactions({int limit = 30}) async {
    final list = await _apiClient.getList(
      _endpoints.walletTransactions,
      queryParameters: <String, dynamic>{'limit': limit},
    );
    return list
        .whereType<Map<dynamic, dynamic>>()
        .map((e) => WalletTxDto.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<WalletTxItem>> getCardPayments({int limit = 30}) async {
    final list = await _apiClient.getList(
      _endpoints.walletCardPayments,
      queryParameters: <String, dynamic>{'limit': limit},
    );
    return list
        .whereType<Map<dynamic, dynamic>>()
        .map((e) => WalletTxDto.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Map<String, dynamic>> createTopUp({
    required int amount,
    required String method,
    required String idempotencyKey,
  }) {
    return _apiClient.postMap(
      _endpoints.walletTopUps,
      idempotencyKey: idempotencyKey,
      data: <String, dynamic>{
        'amount': amount,
        'method': method,
        'idempotency_key': idempotencyKey,
      },
    );
  }

  Future<Map<String, dynamic>> getTopUpStatus(String txCode) {
    return _apiClient.getMap(_endpoints.walletTopUpStatus(txCode));
  }

  Future<Map<String, dynamic>> getActiveTopUp() {
    return _apiClient.getMap(_endpoints.walletActiveTopUp);
  }

  Future<Map<String, dynamic>> confirmTopUp(String txCode) {
    return _apiClient.postMap(
      _endpoints.walletTopUpConfirm(txCode),
      data: const <String, dynamic>{},
    );
  }

  Future<Map<String, dynamic>> regenerateTopUpQr(String txCode) {
    return _apiClient.postMap(
      _endpoints.walletTopUpRegenerate(txCode),
      data: const <String, dynamic>{},
    );
  }

  Future<PendingPayment> resolvePayment(String rawCode) async {
    final json = await _apiClient.postMap(
      _endpoints.paymentResolve,
      data: <String, dynamic>{
        'raw_code': rawCode,
        'card_id': _session.cardId ?? '',
      },
    );
    return PendingPayment.fromJson(json);
  }

  Future<PaymentReceipt> executePayment({
    required String posCode,
    required int amount,
    required String idempotencyKey,
    required String pin,
  }) async {
    final json = await _apiClient.postMap(
      _endpoints.paymentExecute,
      idempotencyKey: idempotencyKey,
      data: <String, dynamic>{
        'student_id': _session.studentId ?? '',
        'card_id': _session.cardId ?? '',
        'amount': amount,
        'merchant_code': posCode,
        'pos_code': posCode,
        'idempotency_key': idempotencyKey,
        'pin': pin,
      },
    );
    return PaymentReceipt.fromJson(json);
  }
}
