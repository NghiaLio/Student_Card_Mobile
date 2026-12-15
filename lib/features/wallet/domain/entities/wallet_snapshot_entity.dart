import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_tx_item.dart';

class WalletSnapshotEntity {
  const WalletSnapshotEntity({
    required this.balance,
    required this.hideBalance,
    required this.nextTxCounter,
    required this.walletTransactions,
    required this.cardPayments,
    this.walletStatus = 'ACTIVE',
  });

  final int balance;
  final bool hideBalance;
  final int nextTxCounter;
  final List<WalletTxItem> walletTransactions;
  final List<WalletTxItem> cardPayments;
  final String walletStatus;
}
