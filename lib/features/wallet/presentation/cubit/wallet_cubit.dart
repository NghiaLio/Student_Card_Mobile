import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_cache_mapper.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/payment_receipt.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/pending_payment.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_state.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';

export 'package:student_card_mobile/features/wallet/presentation/cubit/payment_receipt.dart';
export 'package:student_card_mobile/features/wallet/presentation/cubit/pending_payment.dart';
export 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_state.dart';
export 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';

class WalletCubit extends Cubit<WalletState> {
  WalletCubit({AppCacheStorage? cacheStorage})
    : _cacheStorage = cacheStorage ?? InMemoryAppCacheStorage(),
      super(WalletState.initial());

  final AppCacheStorage _cacheStorage;

  Future<void> restoreFromCache() async {
    final json = await _cacheStorage.readJson(WalletCacheMapper.cacheKey);
    if (json == null || isClosed) return;
    emit(WalletCacheMapper.applyFromJson(state, json));
  }

  void _persist() {
    unawaited(
      _cacheStorage.writeJson(
        WalletCacheMapper.cacheKey,
        WalletCacheMapper.toJson(state),
      ),
    );
  }

  void toggleHideBalance() {
    emit(state.copyWith(hideBalance: !state.hideBalance));
    _persist();
  }

  Future<void> refresh({bool skipDelay = false}) async {
    emit(state.copyWith(isRefreshing: true));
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

  void preparePaymentFromCode(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    final (String pos, String merchant, int amount) = switch (code) {
      String c when c.contains('LIBRARY') => (
        'LIBRARY-POS',
        'In & photo tài liệu',
        12000,
      ),
      String c when c.contains('CAFE') || c.contains('COFFEE') => (
        'CAFE-CAMPUS',
        'Cà phê sân trường',
        35000,
      ),
      String c when c.contains('PARKING') => (
        'PARKING-A1',
        'Vé gửi xe tháng',
        60000,
      ),
      _ => (
        code.isEmpty ? 'CANTEEN-01' : code,
        'Thanh toán quầy POS',
        25000,
      ),
    };
    final now = DateTime.now();
    final orderId =
        'pos-${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}-'
        '${(now.millisecond + 1).toString().padLeft(4, '0')}';
    emit(
      state.copyWith(
        pendingPayment: PendingPayment(
          posCode: pos,
          merchantName: merchant,
          amount: amount,
          orderId: orderId,
        ),
        clearFailure: true,
      ),
    );
  }

  bool executePayment({int? chipTxCounter}) {
    final payment = state.pendingPayment;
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
