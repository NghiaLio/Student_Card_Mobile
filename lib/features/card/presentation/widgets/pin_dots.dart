import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';

class PinDots extends StatelessWidget {
  const PinDots({
    required this.length,
    required this.filledCount,
    this.semanticLabel,
    super.key,
  });

  final int length;
  final int filledCount;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final dots = <Widget>[
      for (var index = 0; index < length; index++) ...<Widget>[
        if (index > 0) const SizedBox(width: AppDimensions.pinDotSpacing),
        _buildDot(filled: index < filledCount),
      ],
    ];
    if (semanticLabel == null) {
      return Row(mainAxisSize: MainAxisSize.min, children: dots);
    }
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(mainAxisSize: MainAxisSize.min, children: dots),
    );
  }

  Widget _buildDot({required bool filled}) {
    return Container(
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
}
