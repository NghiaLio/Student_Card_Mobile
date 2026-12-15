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
import 'package:student_card_mobile/features/wallet/presentation/widgets/vietqr_code_card.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/vietqr_manual_transfer_card.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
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

class _WalletVietQrViewState extends State<_WalletVietQrView> {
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
    _startExpiryCountdown();
    if (_isLiveOrder) {
      _startRealtimeWatch(_order!.txCode);
    }
  }

  @override
  void dispose() {
    _copyTimer?.cancel();
    _expiryTimer?.cancel();
    _pollTimer?.cancel();
    unawaited(_stompClient?.disconnect());
    super.dispose();
  }

  void _startRealtimeWatch(String txCode) {
    final topic = '/topic/sepay/${txCode.trim().toUpperCase()}';
    _stompClient = sl<StompWsClient>();
    unawaited(
      _stompClient!.connectAndSubscribe(
        destination: topic,
        onMessage: (payload) {
          final paid = payload['paid'] == true;
          final status = (payload['status'] ?? '').toString().toUpperCase();
          if (paid || status == 'MATCHED' || status == 'COMPLETED') {
            unawaited(_handleMatched());
          }
        },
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

  Future<void> _handleMatched() async {
    if (_completed || !mounted) return;
    _completed = true;
    _pollTimer?.cancel();
    final walletCubit = context.read<WalletCubit>();
    await _stompClient?.disconnect();
    await walletCubit.onTopUpCompletedRealtime();
    if (!mounted) return;
    showAppSnackBar(context, WalletStrings.vietqrMatchedToast, isSuccess: true);
    context.pop();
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
    showAppSnackBar(
      context,
      'Đã ghi nhận nạp ${AppFormatters.formatVnd(amount)} vào ví',
      isSuccess: true,
    );
    context.pop();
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
      bottomNavigationBar: AppBottomBar(
        child: Row(
          children: <Widget>[
            Expanded(
              child: AppButton(
                key: const ValueKey<String>(WalletKeys.vietqrCancelButton),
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
                key: const ValueKey<String>(WalletKeys.vietqrDoneButton),
                label: _isLiveOrder
                    ? WalletStrings.vietqrCheckStatus
                    : WalletStrings.vietqrDone,
                icon: _isLiveOrder ? Icons.refresh : Icons.check_circle,
                expanded: true,
                onPressedAsync: _secondsLeft > 0 ? () => _onDone(amount) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
