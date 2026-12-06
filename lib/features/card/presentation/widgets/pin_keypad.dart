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
    super.key,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onClear;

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
      if (onClear != null)
        _PinKey(
          key: const ValueKey<String>(CardKeys.pinKeypadClear),
          icon: Icons.clear_all,
          tooltip: CardStrings.pinClearTooltip,
          isAction: true,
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
        isAction: true,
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
          mainAxisSpacing: AppDimensions.spacingMd,
          crossAxisSpacing: AppDimensions.spacingMd,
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
    this.isAction = false,
    super.key,
  });

  final VoidCallback onTap;
  final String? label;
  final IconData? icon;
  final String? tooltip;
  final bool isAction;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isAction
        ? AppColors.surfaceContainer
        : AppColors.surface;
    final key = DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: isAction ? AppColors.surfaceContainer : AppColors.outlineVariant,
        ),
        boxShadow: isAction
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: AppColors.onBackground.withValues(alpha: 0.04),
                  blurRadius: AppDimensions.spacingXs,
                  offset: const Offset(0, AppDimensions.outlineWidth),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          splashColor: AppColors.primaryContainer.withValues(alpha: 0.5),
          highlightColor: AppColors.primaryContainer.withValues(alpha: 0.25),
          onTap: onTap,
          child: SizedBox(
            height: AppDimensions.pinKeypadHeight,
            child: Center(
              child: label == null
                  ? Icon(
                      icon,
                      size: AppDimensions.iconSize,
                      color: AppColors.onSurfaceVariant,
                    )
                  : Text(
                      label!,
                      style: AppTextStyles.headlineMd.copyWith(
                        fontFamily: AppFonts.monoFallback,
                        color: AppColors.onSurface,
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
