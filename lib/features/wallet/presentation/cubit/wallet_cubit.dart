import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/wallet_snapshot_entity.dart';
import 'package:student_card_mobile/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/payment_receipt.dart';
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
      emit(
        state.copyWith(
          isRefreshing: false,
          balance: balance ?? state.balance,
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

  Future<void> preparePaymentFromCode(String rawCode) async {
    final result = await _repository.resolvePayment(rawCode);
    if (isClosed) return;
    if (result.isSuccess && result.data != null) {
      emit(
        state.copyWith(
          pendingPayment: result.data,
          clearFailure: true,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        errorMessage:
            result.errorMessage ?? 'Không thể tra cứu mã thanh toán.',
        lastFailureReason:
            result.errorMessage ?? 'Không thể tra cứu mã thanh toán.',
      ),
    );
  }

  Future<bool> executePayment({
    String pin = '246810',
    int? chipTxCounter,
  }) async {
    final payment = state.pendingPayment;
    if (!ApiConfig.useMockApi) {
      final result = await _repository.executePayment(
        posCode: payment.posCode,
        amount: payment.amount,
        idempotencyKey: payment.orderId,
        pin: pin,
      );
      if (isClosed) return false;
      if (!result.isSuccess || result.data == null) {
        if (result.errorCode == '9A0D' ||
            result.errorCode == 'MUST_CHANGE_PIN') {
          _sessionStore.setMustChangePin(value: true);
        }
        emit(
          state.copyWith(
            lastFailureReason:
                result.errorMessage ?? WalletStrings.payFailureReasonBody,
          ),
        );
        return false;
      }
      final receipt = result.data!;
      emit(
        state.copyWith(
          balance: receipt.balanceAfter,
          nextTxCounter: receipt.txCounter + 1,
          lastReceipt: receipt,
          clearFailure: true,
        ),
      );
      await refresh(skipDelay: true);
      return true;
    }

    if (state.balance < payment.amount) {
      emit(
        state.copyWith(
          lastFailureReason: WalletStrings.payFailureReasonBody,
        ),
      );
      return false;
    }
    final newBalance = state.balance - payment.amount;
    final txNum = chipTxCounter ?? state.nextTxCounter;
    final now = DateTime.now();
    final timeStr =
        '${AppFormatters.formatDateVi(now)} · '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';

    final walletTx = WalletTxItem(
      id: 'w-${now.millisecondsSinceEpoch}',
      title: payment.merchantName,
      meta: '$timeStr · ${payment.posCode}',
      amount: payment.amount,
      isCredit: false,
      isCardPayment: false,
      orderId: payment.orderId,
    );
    final cardTx = WalletTxItem(
      id: 'c-${now.millisecondsSinceEpoch}',
      title: '${payment.posCode} · TX #$txNum',
      meta: '${payment.orderId} · COMPLETED',
      amount: payment.amount,
      isCredit: false,
      isCardPayment: true,
      orderId: payment.orderId,
      txNumber: txNum,
    );
    final receipt = PaymentReceipt(
      orderId: payment.orderId,
      merchantLine: payment.merchantLine,
      amount: payment.amount,
      balanceAfter: newBalance,
      txCounter: txNum,
      timeLabel: timeStr,
    );

    emit(
      state.copyWith(
        balance: newBalance,
        walletTransactions: <WalletTxItem>[
          walletTx,
          ...state.walletTransactions,
        ],
        cardPayments: <WalletTxItem>[cardTx, ...state.cardPayments],
        nextTxCounter: txNum + 1,
        lastReceipt: receipt,
        clearFailure: true,
      ),
    );
    _persist();
    return true;
  }
}
