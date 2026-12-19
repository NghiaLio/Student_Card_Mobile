import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/network/stomp_ws_client.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/top_up_order_entity.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_realtime_controller.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/pay_receipt_row.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class WalletCounterTopUpPage extends StatelessWidget {
  const WalletCounterTopUpPage({this.amount, this.order, super.key});

  final int? amount;
  final TopUpOrderEntity? order;

  @override
  Widget build(BuildContext context) {
    return BlocScope<WalletCubit>(
      child: _WalletCounterTopUpView(amount: amount, order: order),
    );
  }
}

class _WalletCounterTopUpView extends StatefulWidget {
  const _WalletCounterTopUpView({required this.amount, required this.order});

  final int? amount;
  final TopUpOrderEntity? order;

  @override
  State<_WalletCounterTopUpView> createState() =>
      _WalletCounterTopUpViewState();
}

class _WalletCounterTopUpViewState extends State<_WalletCounterTopUpView>
    with WidgetsBindingObserver {
  static const int _defaultSeconds = 15 * 60;

  Timer? _expiryTimer;
  Timer? _pollTimer;
  StompWsClient? _stompClient;
  late int _secondsLeft = widget.order?.expiresInSeconds ?? _defaultSeconds;
  bool _completed = false;
  bool _checking = false;

  bool get _isLiveOrder =>
      !ApiConfig.useMockApi && (widget.order?.txCode.isNotEmpty ?? false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startCountdown();
    if (_isLiveOrder) {
      _startRealtimeWatch(widget.order!.txCode);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _expiryTimer?.cancel();
    _pollTimer?.cancel();
    unawaited(_stompClient?.disconnect());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isLiveOrder && !_completed) {
      unawaited(_stompClient?.reconnectIfNeeded());
      unawaited(_pollOnce(silent: true));
    }
  }

  void _startCountdown() {
    _expiryTimer?.cancel();
    _expiryTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft <= 0) {
        _expiryTimer?.cancel();
        return;
      }
      setState(() => _secondsLeft -= 1);
    });
  }

  void _startRealtimeWatch(String txCode) {
    if (!sl.isRegistered<StompWsClient>() ||
        !sl.isRegistered<WalletRealtimeController>()) {
      return;
    }
    _stompClient = sl<StompWsClient>();
    unawaited(
      sl<WalletRealtimeController>().watchTopUpOrder(
        _stompClient!,
        txCode: txCode,
        onMatched: () => unawaited(_handleMatched()),
      ),
    );
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || _completed || _secondsLeft <= 0) return;
      if (_stompClient?.isConnected == true) return;
      unawaited(_pollOnce(silent: true));
    });
  }

  Future<void> _pollOnce({required bool silent}) async {
    final txCode = widget.order?.txCode ?? '';
    if (txCode.isEmpty || _checking || _completed) return;
    _checking = true;
    final res = await context.read<WalletCubit>().checkTopUpStatus(txCode);
    _checking = false;
    if (!mounted) return;
    final status = (res?['status'] ?? '').toString().toUpperCase();
    if (status == 'COMPLETED') {
      await _handleMatched();
    } else if (!silent) {
      showAppSnackBar(context, WalletStrings.counterTopUpPendingToast);
    }
  }

  Future<void> _handleMatched() async {
    if (_completed || !mounted) return;
    _completed = true;
    _pollTimer?.cancel();
    final txCode = widget.order?.txCode ?? '';
    if (txCode.isNotEmpty && sl.isRegistered<WalletRealtimeController>()) {
      sl<WalletRealtimeController>().markNotified(txCode);
    }
    final cubit = context.read<WalletCubit>();
    await _stompClient?.disconnect();
    await cubit.onTopUpCompletedRealtime();
    if (!mounted) return;
    if (context.canPop()) {
      context.pop<String>(WalletStrings.counterTopUpMatchedToast);
      return;
    }
    showAppSnackBar(context, WalletStrings.counterTopUpMatchedToast, isSuccess: true);
    context.go(AppRoutes.wallet);
  }

  Future<void> _onCheckStatus() async {
    if (_secondsLeft <= 0) {
      showAppSnackBar(
        context,
        WalletStrings.counterTopUpExpiredError,
        isError: true,
      );
      return;
    }
    if (_isLiveOrder) {
      await _pollOnce(silent: false);
      return;
    }
    showAppSnackBar(context, WalletStrings.counterTopUpPendingToast);
  }

  String get _countdownText {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final walletState = context.watch<WalletCubit>().state;
    final amount =
        widget.order?.amount ?? widget.amount ?? walletState.pendingTopUpAmount;
    final txCode = (widget.order?.txCode.isNotEmpty ?? false)
        ? widget.order!.txCode
        : 'TOPUP-DEMO';
    final qrPayload = (widget.order?.qrPayload.isNotEmpty ?? false)
        ? widget.order!.qrPayload
        : 'SC_TOPUP|v1|$txCode|wallet||$amount';
    final cardSerial = widget.order?.cardSerial ?? '';
    final studentCode = widget.order?.studentCode ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(WalletKeys.counterTopUpScreen),
            title: WalletStrings.counterTopUpTitle,
            subtitle: WalletStrings.counterTopUpSubtitle,
            onBack: () => context.pop(),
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
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        Text(
                          AppFormatters.formatVnd(amount),
                          style: AppTextStyles.headlineLg.copyWith(
                            color: AppColors.primary,
                            fontFamily: AppFonts.monoFallback,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingXs),
                        AppBadge(
                          label: _secondsLeft > 0
                              ? _countdownText
                              : WalletStrings.vietqrExpired,
                          tone: _secondsLeft > 0
                              ? AppBadgeTone.primary
                              : AppBadgeTone.error,
                        ),
                        const SizedBox(height: AppDimensions.spacingMd),
                        Semantics(
                          image: true,
                          label: WalletStrings.counterTopUpQrSemanticLabel,
                          child: QrImageView(
                            data: qrPayload,
                            size: AppDimensions.vietqrSize,
                            backgroundColor: AppColors.surface,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingMd),
                        PayReceiptRow(
                          label: WalletStrings.counterTopUpTxCodeLabel,
                          value: txCode,
                        ),
                        if (cardSerial.isNotEmpty)
                          PayReceiptRow(
                            label: WalletStrings.counterTopUpCardSerialLabel,
                            value: cardSerial,
                          ),
                        if (studentCode.isNotEmpty)
                          PayReceiptRow(
                            label: WalletStrings.counterTopUpStudentCodeLabel,
                            value: studentCode,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  const AppNoticeBanner(
                    icon: Icons.storefront,
                    message: WalletStrings.counterTopUpNotice,
                    tone: AppNoticeTone.info,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomBar(
        child: Row(
          children: <Widget>[
            Expanded(
              child: AppButton(
                key: const ValueKey<String>(WalletKeys.counterTopUpCancelButton),
                label: WalletStrings.payCancel,
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: () => context.pop(),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Expanded(
              flex: 2,
              child: AppButton(
                key: const ValueKey<String>(WalletKeys.counterTopUpCheckButton),
                label: WalletStrings.counterTopUpCheckStatus,
                icon: Icons.refresh,
                expanded: true,
                onPressedAsync: _onCheckStatus,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
