import 'package:equatable/equatable.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/payment_receipt.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/pending_payment.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';

class WalletState extends Equatable {
  const WalletState({
    required this.balance,
    required this.walletTransactions,
    required this.cardPayments,
    required this.pendingPayment,
    this.walletStatus = 'ACTIVE',
    this.hideBalance = false,
    this.isRefreshing = false,
    this.pendingTopUpAmount = 200000,
    this.pendingTopUpMethod = 'vietqr',
    this.nextTxCounter = 6,
    this.pendingPaymentIdempotencyKey,
    this.lastReceipt,
    this.lastFailureReason,
    this.lastFailureStatusCode,
    this.lastFailureCode,
    this.errorMessage,
  });

  factory WalletState.initial() {
    if (!ApiConfig.useMockApi) {
      return const WalletState(
        balance: 0,
        walletTransactions: <WalletTxItem>[],
        cardPayments: <WalletTxItem>[],
        pendingPayment: PendingPayment(
          posCode: '',
          merchantName: '',
          amount: 0,
          orderId: '',
        ),
        nextTxCounter: 1,
      );
    }
    return const WalletState(
      balance: 475000,
      walletTransactions: <WalletTxItem>[
        WalletTxItem(
          id: 'tx-1',
          title: WalletStrings.tx1Title,
          meta: WalletStrings.tx1Meta,
          amount: 25000,
          isCredit: false,
          isCardPayment: false,
          orderId: 'pos-20261205-0001',
        ),
        WalletTxItem(
          id: 'tx-2',
          title: WalletStrings.tx2Title,
          meta: WalletStrings.tx2Meta,
          amount: 500000,
          isCredit: true,
          isCardPayment: false,
          orderId: 'TOPUP-261203',
        ),
        WalletTxItem(
          id: 'tx-3',
          title: WalletStrings.tx3Title,
          meta: WalletStrings.tx3Meta,
          amount: 12000,
          isCredit: false,
          isCardPayment: false,
          orderId: 'pos-20261201-0042',
        ),
      ],
      cardPayments: <WalletTxItem>[
        WalletTxItem(
          id: 'pay-1',
          title: WalletStrings.pay1Title,
          meta: WalletStrings.pay1Meta,
          amount: 25000,
          isCredit: false,
          isCardPayment: true,
          orderId: 'pos-order-20261205-0001',
          txNumber: 6,
        ),
      ],
      pendingPayment: PendingPayment(
        posCode: 'CANTEEN-01',
        merchantName: 'Cơm trưa căn tin',
        amount: 25000,
        orderId: WalletStrings.payOrderIdValue,
      ),
    );
  }

  final int balance;
  final String walletStatus;
  final bool hideBalance;
  final bool isRefreshing;
  final List<WalletTxItem> walletTransactions;
  final List<WalletTxItem> cardPayments;
  final int pendingTopUpAmount;
  final String pendingTopUpMethod;
  final PendingPayment pendingPayment;
  final int nextTxCounter;
  final String? pendingPaymentIdempotencyKey;
  final PaymentReceipt? lastReceipt;
  final String? lastFailureReason;
  final int? lastFailureStatusCode;
  final String? lastFailureCode;
  final String? errorMessage;

  bool get isFrozen => walletStatus.toUpperCase() == 'FROZEN';
  int balanceAfterTopUp(int amount) => balance + amount;

  WalletState copyWith({
    int? balance,
    String? walletStatus,
    bool? hideBalance,
    bool? isRefreshing,
    List<WalletTxItem>? walletTransactions,
    List<WalletTxItem>? cardPayments,
    int? pendingTopUpAmount,
    String? pendingTopUpMethod,
    PendingPayment? pendingPayment,
    int? nextTxCounter,
    String? pendingPaymentIdempotencyKey,
    bool clearPendingIdempotencyKey = false,
    PaymentReceipt? lastReceipt,
    String? lastFailureReason,
    int? lastFailureStatusCode,
    String? lastFailureCode,
    bool clearFailure = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      walletStatus: walletStatus ?? this.walletStatus,
      hideBalance: hideBalance ?? this.hideBalance,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      walletTransactions: walletTransactions ?? this.walletTransactions,
      cardPayments: cardPayments ?? this.cardPayments,
      pendingTopUpAmount: pendingTopUpAmount ?? this.pendingTopUpAmount,
      pendingTopUpMethod: pendingTopUpMethod ?? this.pendingTopUpMethod,
      pendingPayment: pendingPayment ?? this.pendingPayment,
      nextTxCounter: nextTxCounter ?? this.nextTxCounter,
      pendingPaymentIdempotencyKey: clearPendingIdempotencyKey
          ? null
          : (pendingPaymentIdempotencyKey ?? this.pendingPaymentIdempotencyKey),
      lastReceipt: lastReceipt ?? this.lastReceipt,
      lastFailureReason: clearFailure
          ? null
          : (lastFailureReason ?? this.lastFailureReason),
      lastFailureStatusCode: clearFailure
          ? null
          : (lastFailureStatusCode ?? this.lastFailureStatusCode),
      lastFailureCode: clearFailure
          ? null
          : (lastFailureCode ?? this.lastFailureCode),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    balance,
    walletStatus,
    hideBalance,
    isRefreshing,
    walletTransactions,
    cardPayments,
    pendingTopUpAmount,
    pendingTopUpMethod,
    pendingPayment,
    nextTxCounter,
    pendingPaymentIdempotencyKey,
    lastReceipt,
    lastFailureReason,
    lastFailureStatusCode,
    lastFailureCode,
    errorMessage,
  ];
}
