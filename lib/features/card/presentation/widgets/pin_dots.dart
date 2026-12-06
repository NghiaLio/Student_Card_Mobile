import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';

class PinDots extends StatelessWidget {
  const PinDots({
    required this.length,
    required this.filledCount,
    this.value = '',
    this.obscure = true,
    this.semanticLabel,
    super.key,
  });

  final int length;
  final int filledCount;
  final String value;
  final bool obscure;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      for (var index = 0; index < length; index++) ...<Widget>[
        if (index > 0)
          SizedBox(
            width: obscure
                ? AppDimensions.pinDotSpacing
                : AppDimensions.pinRevealSpacing,
          ),
        if (obscure)
          _buildDot(filled: index < filledCount)
        else
          _buildRevealedDigit(
            digit: index < value.length ? value[index] : null,
          ),
      ],
    ];
    if (semanticLabel == null) {
      return Row(mainAxisSize: MainAxisSize.min, children: items);
    }
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(mainAxisSize: MainAxisSize.min, children: items),
    );
  }

  Widget _buildDot({required bool filled}) {
    return AnimatedContainer(
      duration: AppDimensions.motionStateChange,
      width: AppDimensions.pinDotSize,
      height: AppDimensions.pinDotSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? AppColors.primary : AppColors.surface,
        border: filled
            ? null
            : Border.all(
                color: AppColors.outline,
                width: AppDimensions.pinDotBorderWidth,
              ),
      ),
    );
  }

  Widget _buildRevealedDigit({required String? digit}) {
    final hasDigit = digit != null;
    return AnimatedContainer(
      duration: AppDimensions.motionStateChange,
      width: AppDimensions.pinRevealBoxWidth,
      height: AppDimensions.pinRevealBoxHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: hasDigit
            ? AppColors.primaryContainer.withValues(alpha: 0.45)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(
          color: hasDigit ? AppColors.primary : AppColors.outlineVariant,
          width: hasDigit
              ? AppDimensions.focusBorderWidth
              : AppDimensions.outlineWidth,
        ),
      ),
      child: Text(
        digit ?? '',
        style: AppTextStyles.titleLg.copyWith(
          fontFamily: AppFonts.monoFallback,
          color: AppColors.onSurface,
        ),
      ),
    );
  }
}
