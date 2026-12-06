import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_dots.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_keypad.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class PinVerifyPage extends StatelessWidget {
  const PinVerifyPage({
    this.onVerified,
    this.onVerifiedWithPin,
    this.transactionSummary,
    super.key,
  });

  final VoidCallback? onVerified;
  final ValueChanged<String>? onVerifiedWithPin;
  final String? transactionSummary;

  @override
  Widget build(BuildContext context) {
    return BlocScope<CardCubit>(
      child: _PinVerifyView(
        onVerified: onVerified,
        onVerifiedWithPin: onVerifiedWithPin,
        transactionSummary: transactionSummary,
      ),
    );
  }
}

class _PinVerifyView extends StatefulWidget {
  const _PinVerifyView({
    required this.onVerified,
    required this.onVerifiedWithPin,
    required this.transactionSummary,
  });

  final VoidCallback? onVerified;
  final ValueChanged<String>? onVerifiedWithPin;
  final String? transactionSummary;

  @override
  State<_PinVerifyView> createState() => _PinVerifyViewState();
}

class _PinVerifyViewState extends State<_PinVerifyView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  String _pin = '';
  bool _showError = false;
  bool _obscurePin = true;

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onDigit(String digit) {
    if (_pin.length >= CardStrings.pinDigitCount) return;
    setState(() {
      _pin += digit;
      _showError = false;
    });
    if (_pin.length == CardStrings.pinDigitCount) {
      unawaited(_submitPin(_pin));
    }
  }

  Future<void> _submitPin(String pin) async {
    final cardCubit = context.read<CardCubit>();
    final ok = await cardCubit.verifyPin(pin);
    if (!mounted) return;
    if (!ok) {
      unawaited(HapticFeedback.heavyImpact());
      await _shakeController.forward(from: 0);
      if (!mounted) return;
      setState(() {
        _pin = '';
        _showError = true;
      });
      return;
    }

    unawaited(HapticFeedback.mediumImpact());
    if (widget.onVerifiedWithPin != null) {
      widget.onVerifiedWithPin!(pin);
    } else if (widget.onVerified != null) {
      widget.onVerified!();
    } else {
      setState(() {
        _pin = '';
        _showError = false;
      });
      showAppSnackBar(
        context,
        'Xác thực PIN thành công · Thẻ sẵn sàng giao dịch',
        isSuccess: true,
      );
      if (context.canPop()) {
        context.pop();
      }
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _showError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cardState = context.watch<CardCubit>().state;
    final summaryText =
        widget.transactionSummary ?? CardStrings.pinVerifyTransaction;
    final attempts = cardState.remainingPinAttempts;
    final mustChangePin =
        cardState.mustChangePin || cardState.lastPinErrorCode == '9A0D';
    final errorTitle = _resolveErrorTitle(
      attempts: attempts,
      lockMinutes: cardState.pinLockMinutes,
      mustChangePin: mustChangePin,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(CardKeys.pinVerifyScreen),
            title: CardStrings.pinVerifyTitle,
            subtitle: CardStrings.pinVerifySubtitle,
            onBack: () => context.pop(),
            backIcon: Icons.close,
            backTooltip: CardStrings.pinCancelEntry,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageMargin,
                vertical: AppDimensions.spacingXl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text(
                    CardStrings.pinVerifyHeadline,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headlineMd,
                  ),
                  const SizedBox(height: AppDimensions.spacingSm),
                  Text(
                    summaryText,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySm,
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  AnimatedBuilder(
                    animation: _shakeController,
                    builder: (context, child) {
                      final dx =
                          math.sin(_shakeController.value * math.pi * 4) * 8;
                      return Transform.translate(
                        offset: Offset(dx, 0),
                        child: child,
                      );
                    },
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          PinDots(
                            length: CardStrings.pinDigitCount,
                            filledCount: _pin.length,
                            value: _pin,
                            obscure: _obscurePin,
                            semanticLabel: CardStrings.pinDotsSemanticLabel
                                .replaceAll('{filled}', '${_pin.length}')
                                .replaceAll(
                                  '{total}',
                                  '${CardStrings.pinDigitCount}',
                                ),
                          ),
                          const SizedBox(width: AppDimensions.spacingSm),
                          AppIconButton(
                            key: const ValueKey<String>(
                              CardKeys.pinVerifyToggleObscure,
                            ),
                            icon: _obscurePin
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            tooltip: _obscurePin
                                ? CardStrings.pinShowTooltip
                                : CardStrings.pinHideTooltip,
                            onPressed: () =>
                                setState(() => _obscurePin = !_obscurePin),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (ApiConfig.useMockApi) ...<Widget>[
                    const SizedBox(height: AppDimensions.spacingMd),
                    Text(
                      '${CardStrings.pinDemoPrefix}${cardState.currentPin}',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.labelSm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (mustChangePin) ...<Widget>[
                    const AppNoticeBanner(
                      icon: Icons.lock_reset,
                      title: CardStrings.pinMustChange9A0DTitle,
                      message: CardStrings.pinMustChange9A0DBody,
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),
                    AppButton(
                      label: CardStrings.pinGoChangeAction,
                      expanded: true,
                      onPressed: () => context.push(AppRoutes.pinChange),
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                  ],
                  if (_showError && !mustChangePin) ...<Widget>[
                    const SizedBox(height: AppDimensions.spacingLg),
                    AppNoticeBanner(
                      icon: Icons.warning,
                      title: errorTitle,
                      message: CardStrings.pinErrorBody,
                    ),
                  ],
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.outlineVariant),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.pageMargin,
                  vertical: AppDimensions.spacingLg,
                ),
                child: Semantics(
                  label: CardStrings.pinKeypadSemanticLabel,
                  container: true,
                  child: PinKeypad(
                    onDigit: _onDigit,
                    onBackspace: _onBackspace,
                    onClear: () => setState(() {
                      _pin = '';
                      _showError = false;
                    }),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _resolveErrorTitle({
    required int attempts,
    required int? lockMinutes,
    required bool mustChangePin,
  }) {
    if (mustChangePin) {
      return CardStrings.pinMustChange9A0DTitle;
    }
    if (attempts <= 0) {
      return 'Thẻ đã bị khóa cứng do nhập sai PIN 9 lần';
    }
    if (lockMinutes == 15 || attempts == 3) {
      return 'Tạm khóa PIN 15 phút (đợt 2) · Còn 3 lần thử cuối';
    }
    if (lockMinutes == 5 || attempts == 6) {
      return 'Tạm khóa PIN 5 phút (đợt 1) · Còn 6 lần thử';
    }
    return 'Mã PIN không đúng, còn $attempts lần thử';
  }
}
