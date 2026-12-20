import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/data/wallet_top_up_data.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/top_up_order_entity.dart';
import 'package:student_card_mobile/features/wallet/domain/top_up_method.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_realtime_controller.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/active_top_up_banner.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/top_up_amount_card.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/top_up_funding_source_card.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/top_up_summary_card.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class WalletTopUpPage extends StatelessWidget {
  const WalletTopUpPage({this.initialPendingOrder, super.key});

  final TopUpOrderEntity? initialPendingOrder;

  @override
  Widget build(BuildContext context) {
    return BlocScope<WalletCubit>(
      child: _WalletTopUpView(initialPendingOrder: initialPendingOrder),
    );
  }
}

class _WalletTopUpView extends StatefulWidget {
  const _WalletTopUpView({this.initialPendingOrder});

  final TopUpOrderEntity? initialPendingOrder;

  @override
  State<_WalletTopUpView> createState() => _WalletTopUpViewState();
}

class _WalletTopUpViewState extends State<_WalletTopUpView>
    with WidgetsBindingObserver {
  late final TextEditingController _amountController = TextEditingController(
    text: WalletStrings.topUpAmountInitial,
  );
  int _selectedPresetIndex = WalletTopUpData.initialPresetIndex;
  TopUpMethod _selectedMethod = TopUpMethod.vietQr;
  late TopUpOrderEntity? _activePendingOrder = widget.initialPendingOrder;

  WalletRealtimeController? get _realtime =>
      sl.isRegistered<WalletRealtimeController>()
          ? sl<WalletRealtimeController>()
          : null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_syncRealtimeAndActiveOrder());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _amountController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_syncRealtimeAndActiveOrder(reconnect: true));
    }
  }

  void _finishToWallet(String message) {
    if (!mounted) return;
    if (context.canPop()) {
      context.pop<String>(message);
      return;
    }
    showAppSnackBar(context, message, isSuccess: true);
    context.go(AppRoutes.wallet);
  }

  Future<void> _handleTopUpSuccess(String txCode) async {
    final rt = _realtime;
    if (!mounted || (txCode.isNotEmpty && rt != null && !rt.markNotified(txCode))) {
      return;
    }
    setState(() => _activePendingOrder = null);
    await context.read<WalletCubit>().onTopUpCompletedRealtime();
    _finishToWallet(WalletStrings.topUpCompletedRealtimeToast);
  }

  Future<void> _syncRealtimeAndActiveOrder({bool reconnect = false}) async {
    final rt = _realtime;
    if (rt == null || ApiConfig.useMockApi) return;
    if (reconnect) await rt.reconnectIfNeeded();
    await rt.ensureConnected(
      onWalletUpdated: () {
        if (mounted) unawaited(context.read<WalletCubit>().onTopUpCompletedRealtime());
      },
      onTopUpCompleted: (payload) =>
          unawaited(_handleTopUpSuccess((payload['tx_code'] ?? '').toString())),
    );
    final active = await rt.fetchActiveTopUp();
    if (!mounted || active == null) return;
    setState(() => _activePendingOrder = active.pending);
    if (active.recentCompleted != null) {
      await _handleTopUpSuccess(active.recentCompleted!.txCode);
    }
  }

  void _resumePendingOrder() {
    final order = _activePendingOrder;
    if (order == null) return;
    final route = order.method == 'counter'
        ? AppRoutes.walletCounterTopUp
        : AppRoutes.walletVietQr;
    unawaited(
      context.push<String>(route, extra: order).then((msg) {
        if (!mounted) return;
        if (msg != null && msg.isNotEmpty) {
          _finishToWallet(msg);
          return;
        }
        unawaited(_syncRealtimeAndActiveOrder());
      }),
    );
  }

  int get _parsedAmount => AppFormatters.parseVnd(_amountController.text);

  String? get _validationError =>
      WalletCubit.validateTopUpAmount(_parsedAmount);

  void _onAmountChanged(String value) {
    final amount = AppFormatters.parseVnd(value);
    setState(() {
      _selectedPresetIndex = WalletTopUpData.presets.indexWhere(
        (preset) => preset.value == amount,
      );
    });
  }

  void _onPresetSelected(int index) {
    HapticFeedback.selectionClick();
    final value = WalletTopUpData.presets[index].value;
    final formatted = AppFormatters.formatVndPlain(value);
    setState(() {
      _selectedPresetIndex = index;
      _amountController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    });
  }

  void _onCancel() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.wallet);
    }
  }

  Future<void> _onContinue() async {
    FocusScope.of(context).unfocus();
    final amount = _parsedAmount;
    if (_validationError != null) return;
    final walletCubit = context.read<WalletCubit>();
    final created = await walletCubit.createTopUp(
      amount: amount,
      method: _selectedMethod.apiKey,
    );
    if (!mounted) return;
    if (!ApiConfig.useMockApi && created == null) {
      showAppSnackBar(
        context,
        walletCubit.state.errorMessage ?? WalletStrings.topUpCreateError,
        isError: true,
      );
      return;
    }

    if (_selectedMethod.requiresQr) {
      final msg = await context.push<String>(
        AppRoutes.walletVietQr,
        extra: created ?? amount,
      );
      if (!mounted) return;
      if (msg != null && msg.isNotEmpty) {
        _finishToWallet(msg);
        return;
      }
      unawaited(_syncRealtimeAndActiveOrder());
      return;
    }

    final counterExtra =
        created ??
        TopUpOrderEntity(
          txCode: 'TOPUP-MOCK',
          amount: amount,
          status: 'PENDING',
          expiresInSeconds: 900,
          qrPayload: 'SC_TOPUP|v1|TOPUP-MOCK|wallet||$amount',
          bankName: '',
          bankBin: '',
          accountNumber: '',
          accountHolder: '',
          transferContent: '',
          method: 'counter',
        );
    final msg = await context.push<String>(
      AppRoutes.walletCounterTopUp,
      extra: counterExtra,
    );
    if (!mounted) return;
    if (msg != null && msg.isNotEmpty) {
      _finishToWallet(msg);
      return;
    }
    unawaited(_syncRealtimeAndActiveOrder());
  }

  @override
  Widget build(BuildContext context) {
    final walletState = context.watch<WalletCubit>().state;
    final currentBalance = walletState.balance;
    final balanceAfter = walletState.balanceAfterTopUp(_parsedAmount);
    final validationError = _validationError;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: <Widget>[
            AppScreenHeader(
              key: const ValueKey<String>(WalletKeys.topUpScreen),
              title: WalletStrings.topUpTitle,
              subtitle:
                  'Số dư hiện tại: ${AppFormatters.formatVnd(currentBalance)}',
              onBack: _onCancel,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pageMargin,
                  vertical: AppDimensions.spacingLg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (_activePendingOrder != null) ...<Widget>[
                      ActiveTopUpBanner(
                        order: _activePendingOrder!,
                        onResume: _resumePendingOrder,
                      ),
                      const SizedBox(height: AppDimensions.spacingLg),
                    ],
                    TopUpAmountCard(
                      controller: _amountController,
                      errorText: validationError,
                      selectedPresetIndex: _selectedPresetIndex,
                      onAmountChanged: _onAmountChanged,
                      onPresetSelected: _onPresetSelected,
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    TopUpFundingSourceCard(
                      selectedMethodIndex: _selectedMethod.index,
                      onMethodSelected: (index) {
                        if (index < 0 || index >= TopUpMethod.values.length) {
                          return;
                        }
                        setState(
                          () => _selectedMethod = TopUpMethod.values[index],
                        );
                      },
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    TopUpSummaryCard(balanceAfter: balanceAfter),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        child: Row(
          children: <Widget>[
            Expanded(
              child: AppButton(
                key: const ValueKey<String>(WalletKeys.topUpCancelButton),
                label: WalletStrings.payCancel,
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: _onCancel,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Expanded(
              flex: 2,
              child: AppButton(
                key: const ValueKey<String>(WalletKeys.topUpContinueButton),
                label: WalletStrings.topUpContinue,
                icon: Icons.add_card,
                expanded: true,
                onPressedAsync: validationError == null ? _onContinue : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
