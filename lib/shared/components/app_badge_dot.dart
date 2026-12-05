import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';

class AppBadgeDot extends StatelessWidget {
  const AppBadgeDot({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.spacingSm,
      height: AppDimensions.spacingSm,
      decoration: BoxDecoration(
        color: color ?? AppColors.primary,
        shape: BoxShape.circle,
      ),
    );
  }
}
