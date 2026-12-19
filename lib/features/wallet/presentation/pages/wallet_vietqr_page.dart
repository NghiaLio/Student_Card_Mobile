import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/network/stomp_ws_client.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/domain/entities/top_up_order_entity.dart';
import 'package:student_card_mobile/features/wallet/domain/vietqr_emvco_builder.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_realtime_controller.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/vietqr_bottom_bar.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/vietqr_code_card.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/vietqr_manual_transfer_card.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class WalletVietQrPage extends StatelessWidget {
  const WalletVietQrPage({this.amount, this.order, super.key});

  final int? amount;
  final TopUpOrderEntity? order;

  @override
  Widget build(BuildContext context) {
    return BlocScope<WalletCubit>(
      child: _WalletVietQrView(amount: amount, order: order),
    );
  }
}

class _WalletVietQrView extends StatefulWidget {
  const _WalletVietQrView({required this.amount, required this.order});

  final int? amount;
  final TopUpOrderEntity? order;

  @override
  State<_WalletVietQrView> createState() => _WalletVietQrViewState();
}

class _WalletVietQrViewState extends State<_WalletVietQrView>
    with WidgetsBindingObserver {
  static const int _initialCountdownSeconds = 14 * 60 + 52;

  Timer? _copyTimer;
  Timer? _expiryTimer;
  Timer? _pollTimer;
  StompWsClient? _stompClient;
  int? _copiedFieldIndex;
  late TopUpOrderEntity? _order = widget.order;
  late int _secondsLeft =
      widget.order?.expiresInSeconds ?? _initialCountdownSeconds;
  int _qrVersion = 1;
  bool _completed = false;
  bool _checkingStatus = false;

  bool get _isLiveOrder => !ApiConfig.useMockApi && (_order?.txCode.isNotEmpty ?? false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startExpiryCountdown();
    if (_isLiveOrder) {
      _startRealtimeWatch(_order!.txCode);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _copyTimer?.cancel();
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
    final txCode = _order?.txCode ?? '';
    if (txCode.isEmpty || _checkingStatus || _completed) return;
    _checkingStatus = true;
    final res = await context.read<WalletCubit>().checkTopUpStatus(txCode);
    _checkingStatus = false;
    if (!mounted) return;
    final status = (res?['status'] ?? '').toString().toUpperCase();
    if (status == 'COMPLETED') {
      await _handleMatched();
    } else if (!silent) {
      showAppSnackBar(context, WalletStrings.vietqrPendingToast);
    }
  }

  void _finishWithSuccess(String message) {
    if (!mounted) return;
    if (context.canPop()) {
      context.pop<String>(message);
      return;
    }
    showAppSnackBar(context, message, isSuccess: true);
    context.go(AppRoutes.wallet);
  }

  Future<void> _handleMatched() async {
    if (_completed || !mounted) return;
    _completed = true;
    _pollTimer?.cancel();
    final txCode = _order?.txCode ?? '';
    if (txCode.isNotEmpty && sl.isRegistered<WalletRealtimeController>()) {
      sl<WalletRealtimeController>().markNotified(txCode);
    }
    final walletCubit = context.read<WalletCubit>();
    await _stompClient?.disconnect();
    await walletCubit.onTopUpCompletedRealtime();
    _finishWithSuccess(WalletStrings.vietqrMatchedToast);
  }

  void _startExpiryCountdown() {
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

  Future<void> _regenerateQr() async {
    if (_isLiveOrder) {
      final updated = await context.read<WalletCubit>().regenerateTopUpQr(
        _order!.txCode,
      );
      if (!mounted) return;
      if (updated == null) {
        showAppSnackBar(context, WalletStrings.vietqrRegenerateError, isError: true);
        return;
      }
      final parsed = TopUpOrderEntity.fromJson(updated);
      setState(() {
        _order = _order!.copyWith(
          qrPayload: parsed.qrPayload.isNotEmpty ? parsed.qrPayload : null,
          expiresInSeconds: parsed.expiresInSeconds,
          status: parsed.status,
        );
        _secondsLeft = parsed.expiresInSeconds;
        _qrVersion += 1;
      });
      _startExpiryCountdown();
      showAppSnackBar(context, WalletStrings.vietqrRegeneratedToast, isSuccess: true);
      return;
    }
    setState(() {
      _secondsLeft = _initialCountdownSeconds;
      _qrVersion += 1;
    });
    _startExpiryCountdown();
  }

  String get _formattedCountdown {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _onCopy(int fieldIndex, String value) {
    HapticFeedback.selectionClick();
    unawaited(Clipboard.setData(ClipboardData(text: value)));
    setState(() => _copiedFieldIndex = fieldIndex);
    _copyTimer?.cancel();
    _copyTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _copiedFieldIndex = null);
    });
  }

  void _onCancel() => context.pop();

  Future<void> _onDone(int amount) async {
    if (_secondsLeft <= 0) {
      showAppSnackBar(context, WalletStrings.vietqrExpiredError, isError: true);
      return;
    }
    if (_isLiveOrder) {
      await _pollOnce(silent: false);
      return;
    }
    context.read<WalletCubit>().completeTopUp(
      amount: amount,
      methodLabel: WalletStrings.vietqrTitle,
    );
    _finishWithSuccess(
      'Đã ghi nhận nạp ${AppFormatters.formatVnd(amount)} vào ví',
    );
  }

  @override
  Widget build(BuildContext context) {
    final walletState = context.watch<WalletCubit>().state;
    final amount = _order?.amount ?? widget.amount ?? walletState.pendingTopUpAmount;
    final qrPayload = _isLiveOrder
        ? VietQrEmvCoBuilder.buildFromOrder(_order!)
        : context.read<WalletCubit>().buildVietQrPayload(
            amount: amount,
            version: _qrVersion,
          );
    final subtitle = _isLiveOrder
        ? 'Mã giao dịch #${_order!.txCode}'
        : WalletStrings.vietqrTxCode;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(WalletKeys.vietqrScreen),
            title: WalletStrings.vietqrTitle,
            subtitle: subtitle,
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
                  VietQrCodeCard(
                    amountText: AppFormatters.formatVnd(amount),
                    countdownText: _formattedCountdown,
                    isExpired: _secondsLeft <= 0,
                    qrPayload: qrPayload,
                    onRegenerate: _regenerateQr,
                  ),
                  if (_isLiveOrder) ...<Widget>[
                    const SizedBox(height: AppDimensions.spacingMd),
                    const AppNoticeBanner(
                      icon: Icons.sync,
                      message: WalletStrings.vietqrWaitingLabel,
                      tone: AppNoticeTone.info,
                    ),
                  ],
                  const SizedBox(height: AppDimensions.spacingLg),
                  VietQrManualTransferCard(
                    copiedFieldIndex: _copiedFieldIndex,
                    onCopy: _onCopy,
                    bankName: (_order?.bankName.isNotEmpty ?? false)
                        ? _order!.bankName
                        : WalletStrings.vietqrBankValue,
                    accountNumber: (_order?.accountNumber.isNotEmpty ?? false)
                        ? _order!.accountNumber
                        : WalletStrings.vietqrAccountValue,
                    accountHolder: (_order?.accountHolder.isNotEmpty ?? false)
                        ? _order!.accountHolder
                        : WalletStrings.vietqrHolderValue,
                    transferContent:
                        (_order?.transferContent.isNotEmpty ?? false)
                        ? _order!.transferContent
                        : WalletStrings.vietqrContentValue,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: VietQrBottomBar(
        isLiveOrder: _isLiveOrder,
        canCheck: _secondsLeft > 0,
        onCancel: _onCancel,
        onDone: () => _onDone(amount),
      ),
    );
  }
}
