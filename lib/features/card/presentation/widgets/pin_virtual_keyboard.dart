import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/widgets/pin_keypad.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';

/// Reusable slide-up virtual keypad for secure 6-digit PIN entry.
///
/// Sits anchored to the bottom edge of a screen or transparent dialog layout
/// so revealing it smoothly compresses the upper area (pushing dialogs up
/// like a native soft keyboard).
class PinVirtualKeyboard extends StatelessWidget {
  const PinVirtualKeyboard({
    required this.onDigit,
    required this.onBackspace,
    this.onToggleObscure,
    this.obscurePin = true,
    this.visible = true,
    this.showToolbar = false,
    this.elevated = false,
    this.onHide,
    super.key,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onToggleObscure;
  final bool obscurePin;
  final bool visible;
  final bool showToolbar;
  final bool elevated;
  final VoidCallback? onHide;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedSize(
        duration: AppDimensions.motionSurfaceEnter,
        curve: AppDimensions.motionSurfaceEnterCurve,
        alignment: Alignment.topCenter,
        child: visible
            ? TweenAnimationBuilder<Offset>(
                tween: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ),
                duration: AppDimensions.motionSurfaceEnter,
                curve: AppDimensions.motionSurfaceEnterCurve,
                builder: (context, offset, child) =>
                    FractionalTranslation(translation: offset, child: child),
                child: DecoratedBox(
                  key: const ValueKey<String>(CardKeys.pinVirtualKeyboard),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: const Border(
                      top: BorderSide(color: AppColors.outlineVariant),
                    ),
                    boxShadow: elevated
                        ? <BoxShadow>[
                            BoxShadow(
                              color: AppColors.onBackground.withValues(
                                alpha: 0.12,
                              ),
                              blurRadius: AppDimensions.spacingLg,
                              offset: const Offset(0, -AppDimensions.spacingXs),
                            ),
                          ]
                        : null,
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (showToolbar) ...<Widget>[
                          _buildToolbar(),
                          const Divider(
                            height: AppDimensions.outlineWidth,
                            color: AppColors.outlineVariant,
                          ),
                        ],
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.pageMargin,
                            vertical: AppDimensions.spacingLg,
                          ),
                          child: Semantics(
                            label: CardStrings.pinKeypadSemanticLabel,
                            container: true,
                            child: PinKeypad(
                              onDigit: onDigit,
                              onBackspace: onBackspace,
                              obscurePin: obscurePin,
                              onToggleObscure: onToggleObscure,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildToolbar() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pageMargin,
        vertical: AppDimensions.spacingSm,
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.lock_outline,
            size: AppDimensions.iconSizeCompact,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppDimensions.spacingXs),
          Expanded(
            child: Text(
              CardStrings.pinSecureKeyboardLabel,
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          if (onHide != null)
            IconButton(
              key: const ValueKey<String>(CardKeys.pinKeyboardHideButton),
              icon: const Icon(
                Icons.keyboard_hide_outlined,
                size: AppDimensions.iconSize,
                color: AppColors.onSurfaceVariant,
              ),
              tooltip: CardStrings.pinHideKeyboardTooltip,
              visualDensity: VisualDensity.compact,
              onPressed: onHide,
            ),
        ],
      ),
    );
  }
}
