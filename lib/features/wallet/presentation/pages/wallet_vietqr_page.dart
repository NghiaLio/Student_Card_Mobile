import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/wallet/analytics/wallet_keys.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/vietqr_code_card.dart';
import 'package:student_card_mobile/features/wallet/presentation/widgets/vietqr_manual_transfer_card.dart';
import 'package:student_card_mobile/features/wallet/strings/wallet_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class WalletVietQrPage extends StatelessWidget {
  const WalletVietQrPage({this.amount, super.key});

  final int? amount;

  @override
  Widget build(BuildContext context) {
    return BlocScope<WalletCubit>(
      child: _WalletVietQrView(amount: amount),
    );
  }
}

class _WalletVietQrView extends StatefulWidget {
  const _WalletVietQrView({required this.amount});

  final int? amount;

  @override
  State<_WalletVietQrView> createState() => _WalletVietQrViewState();
}

class _WalletVietQrViewState extends State<_WalletVietQrView> {
  static const int _initialCountdownSeconds = 14 * 60 + 52;

  Timer? _copyTimer;
  Timer? _expiryTimer;
  int? _copiedFieldIndex;
  int _secondsLeft = _initialCountdownSeconds;
  int _qrVersion = 1;

  @override
  void initState() {
    super.initState();
    _startExpiryCountdown();
  }

  @override
  void dispose() {
    _copyTimer?.cancel();
    _expiryTimer?.cancel();
    super.dispose();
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

  void _regenerateQr() {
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

  void _onDone(int amount) {
    if (_secondsLeft <= 0) {
      showAppSnackBar(
        context,
        'Mã QR đã hết hạn, vui lòng tạo mã mới.',
        isError: true,
      );
      return;
    }
    context.read<WalletCubit>().completeTopUp(
      amount: amount,
      methodLabel: 'Chuyển khoản VietQR',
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
    final amount = widget.amount ?? walletState.pendingTopUpAmount;
    final qrPayload =
        'VIETQR|BIDV|${WalletStrings.vietqrAccountValue}|$amount|'
        '${WalletStrings.vietqrContentValue}|V$_qrVersion';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(WalletKeys.vietqrScreen),
            title: WalletStrings.vietqrTitle,
            subtitle: WalletStrings.vietqrTxCode,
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
                  const SizedBox(height: AppDimensions.spacingLg),
                  VietQrManualTransferCard(
                    copiedFieldIndex: _copiedFieldIndex,
                    onCopy: _onCopy,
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
                label: WalletStrings.vietqrDone,
                icon: Icons.check_circle,
                expanded: true,
                onPressed: _secondsLeft > 0 ? () => _onDone(amount) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
