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
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_dots.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_keypad.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

Future<String?> showPinVerifyDialog(
  BuildContext context, {
  String? summary,
}) {
  final cardCubit = context.read<CardCubit>();
  return showDialog<String>(
    context: context,
    barrierColor: AppColors.onBackground.withValues(alpha: 0.5),
    builder: (dialogContext) => BlocProvider<CardCubit>.value(
      value: cardCubit,
      child: PinVerifyDialog(summary: summary),
    ),
  );
}

class PinVerifyDialog extends StatefulWidget {
  const PinVerifyDialog({this.summary, super.key});

  final String? summary;

  @override
  State<PinVerifyDialog> createState() => _PinVerifyDialogState();
}

class _PinVerifyDialogState extends State<PinVerifyDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  String _pin = '';
  bool _showError = false;
  bool _obscurePin = true;
  bool _submitting = false;

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onDigit(String digit) {
    if (_submitting || _pin.length >= CardStrings.pinDigitCount) return;
    setState(() {
      _pin += digit;
      _showError = false;
    });
    if (_pin.length == CardStrings.pinDigitCount) {
      unawaited(_submitPin(_pin));
    }
  }

  Future<void> _submitPin(String pin) async {
    setState(() => _submitting = true);
    final cardCubit = context.read<CardCubit>();
    final ok = await cardCubit.verifyPin(pin);
    if (!mounted) return;
    setState(() => _submitting = false);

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
    Navigator.of(context).pop(pin);
  }

  void _onBackspace() {
    if (_submitting || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _showError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cardState = context.watch<CardCubit>().state;
    final attempts = cardState.remainingPinAttempts;
    final mustChangePin =
        cardState.mustChangePin || cardState.lastPinErrorCode == '9A0D';
    final errorTitle = _resolveErrorTitle(
      attempts: attempts,
      lockMinutes: cardState.pinLockMinutes,
      mustChangePin: mustChangePin,
    );

    return Dialog(
      key: const ValueKey<String>(CardKeys.pinVerifyDialog),
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pageMargin,
        vertical: AppDimensions.spacingLg,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      CardStrings.pinVerifyTitle,
                      style: AppTextStyles.titleLg,
                    ),
                  ),
                  AppIconButton(
                    key: const ValueKey<String>(CardKeys.pinDialogCloseButton),
                    icon: Icons.close,
                    tooltip: CardStrings.pinCancelEntry,
                    onPressed: () {
                      if (!_submitting) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                widget.summary ?? CardStrings.pinVerifyHeadline,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXs),
              Text(
                CardStrings.pinDialogSessionNote,
                style: AppTextStyles.labelSm.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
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
                const SizedBox(height: AppDimensions.spacingSm),
                Text(
                  '${CardStrings.pinDemoPrefix}${cardState.currentPin}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
              if (mustChangePin) ...<Widget>[
                const SizedBox(height: AppDimensions.spacingMd),
                const AppNoticeBanner(
                  icon: Icons.lock_reset,
                  title: CardStrings.pinMustChange9A0DTitle,
                  message: CardStrings.pinMustChange9A0DBody,
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                AppButton(
                  label: CardStrings.pinGoChangeAction,
                  expanded: true,
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push(AppRoutes.pinChange);
                  },
                ),
              ],
              if (_showError && !mustChangePin) ...<Widget>[
                const SizedBox(height: AppDimensions.spacingMd),
                AppNoticeBanner(
                  icon: Icons.warning,
                  title: errorTitle,
                  message: CardStrings.pinErrorBody,
                ),
              ],
              const SizedBox(height: AppDimensions.spacingLg),
              Semantics(
                label: CardStrings.pinKeypadSemanticLabel,
                container: true,
                child: PinKeypad(
                  onDigit: _onDigit,
                  onBackspace: _onBackspace,
                  onClear: () {
                    if (_submitting) return;
                    setState(() {
                      _pin = '';
                      _showError = false;
                    });
                  },
                ),
              ),
            ],
          ),
        ),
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
