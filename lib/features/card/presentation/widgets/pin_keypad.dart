import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';

class PinKeypad extends StatelessWidget {
  const PinKeypad({
    required this.onDigit,
    required this.onBackspace,
    this.onClear,
    this.onToggleObscure,
    this.obscurePin = true,
    super.key,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onClear;
  final VoidCallback? onToggleObscure;
  final bool obscurePin;

  @override
  Widget build(BuildContext context) {
    final digits = CardStrings.pinDigits.split('');
    final keys = <Widget>[
      for (final digit in digits.sublist(0, 9))
        _PinKey(
          key: ValueKey<String>('${CardKeys.pinKeypadDigit}$digit'),
          label: digit,
          onTap: () {
            HapticFeedback.lightImpact();
            onDigit(digit);
          },
        ),
      if (onToggleObscure != null)
        _PinKey(
          key: const ValueKey<String>(CardKeys.pinVerifyToggleObscure),
          icon: obscurePin
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          tooltip: obscurePin
              ? CardStrings.pinShowTooltip
              : CardStrings.pinHideTooltip,
          isHighlighted: !obscurePin,
          onTap: () {
            HapticFeedback.selectionClick();
            onToggleObscure!();
          },
        )
      else if (onClear != null)
        _PinKey(
          key: const ValueKey<String>(CardKeys.pinKeypadClear),
          icon: Icons.clear_all,
          tooltip: CardStrings.pinClearTooltip,
          onTap: () {
            HapticFeedback.selectionClick();
            onClear!();
          },
        )
      else
        const SizedBox.shrink(),
      _PinKey(
        key: ValueKey<String>('${CardKeys.pinKeypadDigit}${digits[9]}'),
        label: digits[9],
        onTap: () {
          HapticFeedback.lightImpact();
          onDigit(digits[9]);
        },
      ),
      _PinKey(
        key: const ValueKey<String>(CardKeys.pinKeypadBackspace),
        icon: Icons.backspace_outlined,
        tooltip: CardStrings.pinBackspace,
        onTap: () {
          HapticFeedback.selectionClick();
          onBackspace();
        },
      ),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.pinKeypadMaxWidth,
        ),
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          mainAxisSpacing: AppDimensions.spacingSm,
          crossAxisSpacing: AppDimensions.spacingSm,
          childAspectRatio: AppDimensions.pinKeypadAspectRatio,
          physics: const NeverScrollableScrollPhysics(),
          children: keys,
        ),
      ),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({
    required this.onTap,
    this.label,
    this.icon,
    this.tooltip,
    this.isHighlighted = false,
    super.key,
  });

  final VoidCallback onTap;
  final String? label;
  final IconData? icon;
  final String? tooltip;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isHighlighted
        ? AppColors.primaryContainer
        : AppColors.surfaceContainer;
    final foregroundColor = isHighlighted
        ? AppColors.primary
        : (label == null ? AppColors.onSurfaceVariant : AppColors.onSurface);
    final key = DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          splashColor: AppColors.primaryContainer.withValues(alpha: 0.6),
          highlightColor: AppColors.primaryContainer.withValues(alpha: 0.3),
          onTap: onTap,
          child: SizedBox(
            height: AppDimensions.pinKeypadHeight,
            child: Center(
              child: label == null
                  ? Icon(
                      icon,
                      size: AppDimensions.iconSize,
                      color: foregroundColor,
                    )
                  : Text(
                      label!,
                      style: AppTextStyles.headlineMd.copyWith(
                        fontFamily: AppFonts.monoFallback,
                        color: foregroundColor,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? key : Tooltip(message: tooltip, child: key);
  }
}
