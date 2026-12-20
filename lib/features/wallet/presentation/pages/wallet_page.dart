import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_realtime_controller.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/pay_receipt_row.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/wallet_balance_card.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/wallet_header.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/wallet_transaction_row.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<WalletCubit>(
      child: _WalletView(),
    );
  }
}

class _WalletView extends StatefulWidget {
  const _WalletView();

  @override
  State<_WalletView> createState() => _WalletViewState();
}

class _WalletViewState extends State<_WalletView> with WidgetsBindingObserver {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_ensureRealtime());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !ApiConfig.useMockApi) {
      unawaited(_ensureRealtime(reconnect: true));
    }
  }

  Future<void> _ensureRealtime({bool reconnect = false}) async {
    if (ApiConfig.useMockApi ||
        !sl.isRegistered<WalletRealtimeController>()) {
      return;
    }
    final rt = sl<WalletRealtimeController>();
    if (reconnect) {
      await rt.reconnectIfNeeded();
      if (mounted) {
        unawaited(context.read<WalletCubit>().refresh(skipDelay: true));
      }
    }
    await rt.ensureConnected(
      onWalletUpdated: () {
        if (mounted) {
          unawaited(context.read<WalletCubit>().onTopUpCompletedRealtime());
        }
      },
      onTopUpCompleted: (payload) {
        if (!mounted) return;
        final txCode = (payload['tx_code'] ?? payload['entry_id'] ?? '').toString();
        if (txCode.isNotEmpty && !rt.markNotified(txCode)) return;
        showAppSnackBar(
          context,
          WalletStrings.topUpCompletedRealtimeToast,
          isSuccess: true,
        );
      },
    );
  }

  Future<void> _openTopUp() async {
    final walletState = context.read<WalletCubit>().state;
    if (walletState.isFrozen) {
      showAppSnackBar(context, WalletStrings.frozenBannerBody, isError: true);
      return;
    }
    final msg = await context.push<String>(AppRoutes.walletTopUp);
    if (!mounted) return;
    unawaited(_ensureRealtime());
    if (msg != null && msg.isNotEmpty) {
      unawaited(context.read<WalletCubit>().onTopUpCompletedRealtime());
      showAppSnackBar(context, msg, isSuccess: true);
    }
  }

  Color _txStatusColor(String status) {
    final normalized = status.trim().toUpperCase();
    if (normalized.contains('FAIL') ||
        normalized.contains('REVERSE') ||
        normalized.contains('CANCEL') ||
        normalized.contains('THẤT BẠI') ||
        normalized.contains('HỦY')) {
      return AppColors.error;
    }
    if (normalized.contains('PEND') ||
        normalized.contains('PROCESS') ||
        normalized.contains('ĐANG')) {
      return AppColors.warning;
    }
    if (normalized.contains('SUCCEED') ||
        normalized.contains('COMPLET') ||
        normalized.contains('SUCCESS') ||
        normalized.contains('THÀNH CÔNG')) {
      return AppColors.success;
    }
    return AppColors.onSurfaceVariant;
  }

  void _openTxDetail(WalletTxItem item) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(item.title, style: AppTextStyles.titleLg),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                item.signedAmountText,
                style: AppTextStyles.headlineMd.copyWith(
                  color: item.isCredit
                      ? AppColors.success
                      : AppColors.onPrimaryContainer,
                  fontFamily: AppFonts.monoFallback,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    PayReceiptRow(
                      label: WalletStrings.txDetailLabel,
                      value: item.meta,
                      valueStyle: AppTextStyles.bodySm,
                    ),
                    if (item.orderId != null) ...<Widget>[
                      const Divider(height: AppDimensions.outlineWidth),
                      PayReceiptRow(
                        label: WalletStrings.receiptOrderIdLabel,
                        value: item.orderId!,
                      ),
                    ],
                    const Divider(height: AppDimensions.outlineWidth),
                    PayReceiptRow(
                      label: WalletStrings.payFailureStatusLabel,
                      value: item.status,
                      valueStyle: AppTextStyles.labelSm.copyWith(
                        color: _txStatusColor(item.status),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              AppButton(
                label: WalletStrings.txDetailClose,
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final walletState = context.watch<WalletCubit>().state;
    final items = _tabIndex == 0
        ? walletState.walletTransactions
        : walletState.cardPayments;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          WalletHeader(isFrozen: walletState.isFrozen),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<WalletCubit>().refresh(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pageMargin,
                  vertical: AppDimensions.spacingLg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (walletState.isFrozen) ...<Widget>[
                      const AppNoticeBanner(
                        icon: Icons.lock_outline,
                        title: WalletStrings.frozenBannerTitle,
                        message: WalletStrings.frozenBannerBody,
                        tone: AppNoticeTone.error,
                      ),
                      const SizedBox(height: AppDimensions.spacingMd),
                    ],
                    WalletBalanceCard(
                      balanceText: AppFormatters.formatVnd(walletState.balance),
                      hideBalance: walletState.hideBalance,
                      onToggleHideBalance: () =>
                          context.read<WalletCubit>().toggleHideBalance(),
                      onPay: () {
                        if (walletState.isFrozen) {
                          showAppSnackBar(
                            context,
                            WalletStrings.frozenBannerBody,
                            isError: true,
                          );
                          return;
                        }
                        unawaited(context.push(AppRoutes.qrScan));
                      },
                      onTopUp: () => unawaited(_openTopUp()),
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
                    if (walletState.isRefreshing)
                      const Column(
                        children: <Widget>[
                          AppShimmerBox(height: AppDimensions.shimmerRowHeight),
                          SizedBox(height: AppDimensions.spacingSm),
                          AppShimmerBox(height: AppDimensions.shimmerRowHeight),
                        ],
                      )
                    else if (items.isEmpty &&
                        walletState.errorMessage != null)
                      AppStateView(
                        icon: Icons.error_outline,
                        isError: true,
                        title: 'Không tải được giao dịch',
                        message: walletState.errorMessage!,
                        actionLabel: 'Thử lại',
                        onAction: () =>
                            unawaited(context.read<WalletCubit>().refresh()),
                      )
                    else if (items.isEmpty)
                      const AppStateView(
                        message: WalletStrings.txEmptyMessage,
                      )
                    else
                      AppCard(
                        key: ValueKey<String>(
                          _tabIndex == 0
                              ? WalletKeys.tabWalletTx
                              : WalletKeys.tabCardPayments,
                        ),
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: <Widget>[
                            for (final (int idx, item)
                                in items.indexed) ...<Widget>[
                              if (idx > 0)
                                const Divider(
                                  height: AppDimensions.outlineWidth,
                                ),
                              WalletTransactionRow(
                                title: item.title,
                                meta: item.meta,
                                amount: item.signedAmountText,
                                amountColor: item.isCredit
                                    ? AppColors.success
                                    : null,
                                onTap: () => _openTxDetail(item),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
