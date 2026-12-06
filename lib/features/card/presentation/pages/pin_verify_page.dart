import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_dots.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_keypad.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class PinVerifyPage extends StatefulWidget {
  const PinVerifyPage({this.onVerified, super.key});

  final VoidCallback? onVerified;

  @override
  State<PinVerifyPage> createState() => _PinVerifyPageState();
}

class _PinVerifyPageState extends State<PinVerifyPage> {
  int _filledCount = 0;

  void _onDigit(String digit) {
    if (_filledCount >= CardStrings.pinLength.length) return;
    setState(() => _filledCount += 1);
    if (_filledCount == CardStrings.pinLength.length) {
      // TODO(student-card-team): call POST /api/cards/{cardId}/verify-pin
      // when the card API client is wired; keep local state for UI preview.
      if (widget.onVerified != null) {
        widget.onVerified!();
      } else {
        _reset();
      }
    }
  }

  void _onBackspace() {
    if (_filledCount == 0) return;
    setState(() => _filledCount -= 1);
  }

  void _reset() => setState(() => _filledCount = 0);

  @override
  Widget build(BuildContext context) {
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
                  const Text(
                    CardStrings.pinVerifyTransaction,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySm,
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  Center(
                    child: PinDots(
                      length: CardStrings.pinLength.length,
                      filledCount: _filledCount,
                      semanticLabel: CardStrings.pinDotsSemanticLabel
                          .replaceAll('{filled}', '$_filledCount')
                          .replaceAll('{total}', CardStrings.pinLength),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  const AppNoticeBanner(
                    icon: Icons.warning,
                    title: CardStrings.pinErrorTitle,
                    message: CardStrings.pinErrorBody,
                  ),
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
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
