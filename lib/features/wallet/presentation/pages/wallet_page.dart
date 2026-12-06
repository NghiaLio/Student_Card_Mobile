import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/wallet_balance_card.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/wallet_header.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/wallet_transaction_row.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          const WalletHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageMargin,
                vertical: AppDimensions.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  WalletBalanceCard(
                    onPay: () => context.push(AppRoutes.qrScan),
                    onTopUp: () => context.push(AppRoutes.walletTopUp),
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  AppSegmentedTab<String>(
                    items: const <AppSegmentedTabItem<String>>[
                      AppSegmentedTabItem<String>(
                        label: WalletStrings.tabWalletTx,
                      ),
                      AppSegmentedTabItem<String>(
                        label: WalletStrings.tabCardPayments,
                      ),
                    ],
                    selectedIndex: _tabIndex,
                    onChanged: (index) => setState(() => _tabIndex = index),
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  if (_tabIndex == 0) ..._walletTxRows else ..._paymentRows,
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 3,
        items: const <AppBottomNavItem>[
          AppBottomNavItem(label: WalletStrings.navHome, icon: Icons.home),
          AppBottomNavItem(
            label: WalletStrings.navCard,
            icon: Icons.credit_card,
          ),
          AppBottomNavItem(
            label: WalletStrings.navStudy,
            icon: Icons.calendar_today,
          ),
          AppBottomNavItem(
            label: WalletStrings.navWallet,
            icon: Icons.account_balance_wallet,
          ),
        ],
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go(AppRoutes.dashboard);
            case 1:
              context.go(AppRoutes.card);
            case 2:
              context.go(AppRoutes.study);
            default:
              break;
          }
        },
      ),
    );
  }

  List<Widget> get _walletTxRows => <Widget>[
    const AppCard(
      key: ValueKey<String>(WalletKeys.tabWalletTx),
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          WalletTransactionRow(
            title: WalletStrings.tx1Title,
            meta: WalletStrings.tx1Meta,
            amount: WalletStrings.tx1Amount,
          ),
          Divider(height: AppDimensions.outlineWidth),
          WalletTransactionRow(
            title: WalletStrings.tx2Title,
            meta: WalletStrings.tx2Meta,
            amount: WalletStrings.tx2Amount,
            amountColor: AppColors.success,
          ),
          Divider(height: AppDimensions.outlineWidth),
          WalletTransactionRow(
            title: WalletStrings.tx3Title,
            meta: WalletStrings.tx3Meta,
            amount: WalletStrings.tx3Amount,
          ),
        ],
      ),
    ),
  ];

  List<Widget> get _paymentRows => <Widget>[
    const AppCard(
      key: ValueKey<String>(WalletKeys.tabCardPayments),
      padding: EdgeInsets.zero,
      child: WalletTransactionRow(
        title: WalletStrings.pay1Title,
        meta: WalletStrings.pay1Meta,
        amount: WalletStrings.pay1Amount,
      ),
    ),
  ];
}
