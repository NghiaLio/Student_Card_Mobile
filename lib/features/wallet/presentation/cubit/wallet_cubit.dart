import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_mock_resolver.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/wallet_snapshot_entity.dart';
import 'package:student_card_mobile/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_state.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:uuid/uuid.dart';

export 'package:student_card_mobile/features/wallet/presentation/cubit/payment_receipt.dart';
export 'package:student_card_mobile/features/wallet/presentation/cubit/pending_payment.dart';
export 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_state.dart';
export 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';

class WalletCubit extends Cubit<WalletState> {
  WalletCubit({
    WalletRepository? repository,
    SessionStore? sessionStore,
  }) : _repository = repository ?? WalletRepositoryImpl(),
       _sessionStore = sessionStore ?? SessionStore(),
       super(WalletState.initial());

  final WalletRepository _repository;

  static String? validateTopUpAmount(int amount) {
    if (amount < 10000) return WalletStrings.topUpMinAmountError;
    if (amount > 5000000) return WalletStrings.topUpMaxAmountError;
    return null;
  }
  final SessionStore _sessionStore;
  final Uuid _uuid = const Uuid();

  Future<void> restoreFromCache() async {
    final snapshot = await _repository.readCachedSnapshot();
    if (snapshot == null || isClosed) return;
    emit(
      state.copyWith(
        balance: snapshot.balance,
        walletStatus: snapshot.walletStatus,
        hideBalance: snapshot.hideBalance,
        nextTxCounter: snapshot.nextTxCounter,
        walletTransactions: snapshot.walletTransactions,
        cardPayments: snapshot.cardPayments,
      ),
    );
  }

  void _persist() {
    unawaited(
      _repository.saveCachedSnapshot(
        WalletSnapshotEntity(
          balance: state.balance,
          walletStatus: state.walletStatus,
          hideBalance: state.hideBalance,
          nextTxCounter: state.nextTxCounter,
          walletTransactions: state.walletTransactions,
          cardPayments: state.cardPayments,
        ),
      ),
    );
  }

  void toggleHideBalance() {
    emit(state.copyWith(hideBalance: !state.hideBalance));
    _persist();
  }

  void clearError() {
    if (state.errorMessage != null) {
      emit(state.copyWith(clearError: true));
    }
  }

  Future<void> refresh({bool skipDelay = false}) async {
    emit(state.copyWith(isRefreshing: true, clearError: true));
    if (!ApiConfig.useMockApi) {
      final summaryFuture = _repository.getWalletSummary();
      final txFuture = _repository.getWalletTransactions();
      final cardPayFuture = _repository.getCardPayments();
      final summary = await summaryFuture;
      final txs = await txFuture;
      final cardPays = await cardPayFuture;
      if (isClosed) return;
      final err =
          (!summary.isSuccess ? summary.errorMessage : null) ??
          (!txs.isSuccess ? txs.errorMessage : null) ??
          (!cardPays.isSuccess ? cardPays.errorMessage : null);
      final balance = (summary.data?['balance'] as num?)?.toInt();
      final rawStatus = summary.data?['status']?.toString().trim();
      emit(
        state.copyWith(
          isRefreshing: false,
          balance: balance ?? state.balance,
          walletStatus: rawStatus != null && rawStatus.isNotEmpty
              ? rawStatus.toUpperCase()
              : state.walletStatus,
          walletTransactions: txs.isSuccess && txs.data != null
              ? txs.data
              : state.walletTransactions,
          cardPayments: cardPays.isSuccess && cardPays.data != null
              ? cardPays.data
              : state.cardPayments,
          errorMessage: err,
        ),
      );
      _persist();
      return;
    }

    if (!skipDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
    }
    if (isClosed) return;
    emit(state.copyWith(isRefreshing: false));
  }

  void setTopUpDraft({required int amount, required String method}) {
    emit(
      state.copyWith(
        pendingTopUpAmount: amount,
        pendingTopUpMethod: method,
      ),
    );
  }

  String buildVietQrPayload({required int amount, required int version}) {
    return 'VIETQR|BIDV|${WalletStrings.vietqrAccountValue}|$amount|'
        '${WalletStrings.vietqrContentValue}|V$version';
  }

  Future<Map<String, dynamic>?> createTopUp({
    required int amount,
    required String method,
  }) async {
    setTopUpDraft(amount: amount, method: method);
    if (ApiConfig.useMockApi) return null;
    final result = await _repository.createTopUp(
      amount: amount,
      method: method,
      idempotencyKey: _uuid.v4(),
    );
    if (!result.isSuccess && !isClosed) {
      emit(state.copyWith(errorMessage: result.errorMessage));
    }
    return result.isSuccess ? result.data : null;
  }

  Future<bool> confirmTopUpOnServer(String txCode) async {
    if (ApiConfig.useMockApi) return true;
    final result = await _repository.confirmTopUp(txCode);
    if (isClosed || !result.isSuccess) return false;
    await refresh(skipDelay: true);
    return true;
  }

  Future<Map<String, dynamic>?> regenerateTopUpQr(String txCode) async {
    if (ApiConfig.useMockApi) return null;
    final result = await _repository.regenerateTopUpQr(txCode);
    return result.isSuccess ? result.data : null;
  }

  Future<Map<String, dynamic>?> checkTopUpStatus(String txCode) async {
    if (ApiConfig.useMockApi) return null;
    final result = await _repository.getTopUpStatus(txCode);
    if (!result.isSuccess || result.data == null) return null;
    final status = (result.data!['status'] ?? '').toString().toUpperCase();
    if (status == 'COMPLETED') {
      await refresh(skipDelay: true);
    }
    return result.data;
  }

  Future<void> onTopUpCompletedRealtime() => refresh(skipDelay: true);

  void completeTopUp({required int amount, required String methodLabel}) {
    final now = DateTime.now();
    final timeStr =
        '${AppFormatters.formatDateVi(now)} · '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')} · $methodLabel';
    final tx = WalletTxItem(
      id: 'topup-${now.millisecondsSinceEpoch}',
      title: WalletStrings.tx2Title,
      meta: timeStr,
      amount: amount,
      isCredit: true,
      isCardPayment: false,
      orderId: 'TOPUP-${now.millisecondsSinceEpoch % 1000000}',
    );
    emit(
      state.copyWith(
        balance: state.balance + amount,
        walletTransactions: <WalletTxItem>[tx, ...state.walletTransactions],
      ),
    );
    _persist();
  }

  Future<bool> preparePaymentFromCode(String rawCode) async {
    final result = await _repository.resolvePayment(rawCode);
    if (isClosed) return false;
    if (result.isSuccess && result.data != null) {
      emit(
        state.copyWith(
          pendingPayment: result.data,
          pendingPaymentIdempotencyKey: _uuid.v4(),
          clearFailure: true,
        ),
      );
      return true;
    }
    emit(
      state.copyWith(
        errorMessage:
            result.errorMessage ?? 'Không thể tra cứu mã thanh toán.',
        lastFailureReason:
            result.errorMessage ?? 'Không thể tra cứu mã thanh toán.',
      ),
    );
    return false;
  }

  Future<bool> executePayment({
    required String pin,
    int? chipTxCounter,
  }) async {
    final payment = state.pendingPayment;
    if (!ApiConfig.useMockApi) {
      final idemKey =
          state.pendingPaymentIdempotencyKey ??
          (payment.orderId.isNotEmpty ? payment.orderId : _uuid.v4());
      final result = await _repository.executePayment(
        posCode: payment.posCode,
        amount: payment.amount,
        idempotencyKey: idemKey,
        pin: pin,
      );
      if (isClosed) return false;
      if (!result.isSuccess || result.data == null) {
        if (result.errorCode == '9A0D' ||
            result.errorCode == 'MUST_CHANGE_PIN') {
          _sessionStore.setMustChangePin(value: true);
        }
        final keepKey = result.statusCode == 503;
        emit(
          state.copyWith(
            pendingPaymentIdempotencyKey: keepKey ? idemKey : null,
            clearPendingIdempotencyKey: !keepKey,
            lastFailureStatusCode: result.statusCode,
            lastFailureCode: result.errorCode,
            lastFailureReason: result.statusCode == 503
                ? (result.errorMessage ?? WalletStrings.payResumePendingBody)
                : (result.errorMessage ?? WalletStrings.payFailureReasonBody),
          ),
        );
        return false;
      }
      final receipt = result.data!;
      emit(
        state.copyWith(
          balance: receipt.balanceAfter,
          nextTxCounter: receipt.txCounter + 1,
          clearPendingIdempotencyKey: true,
          lastReceipt: receipt,
          clearFailure: true,
        ),
      );
      await refresh(skipDelay: true);
      return true;
    }

    final nextState = WalletMockResolver.executeMockPayment(
      state,
      chipTxCounter: chipTxCounter,
    );
    emit(nextState);
    if (nextState.lastFailureReason != null) {
      return false;
    }
    _persist();
    return true;
  }
}
