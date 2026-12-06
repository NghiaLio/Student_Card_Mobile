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
    super.key,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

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
          childAspectRatio: 3,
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
    super.key,
  });

  final VoidCallback onTap;
  final String? label;
  final IconData? icon;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final key = Material(
      color: AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: AppDimensions.pinKeypadHeight,
          child: Center(
            child: label == null
                ? Icon(
                    icon,
                    size: AppDimensions.iconSizeLg,
                    color: AppColors.onSurface,
                  )
                : Text(
                    label!,
                    style: AppTextStyles.headlineMd.copyWith(
                      fontFamily: AppFonts.monoFallback,
                    ),
                  ),
          ),
        ),
      ),
    );
    return tooltip == null ? key : Tooltip(message: tooltip, child: key);
  }
}
