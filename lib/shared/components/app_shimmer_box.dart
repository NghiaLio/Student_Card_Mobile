import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';

/// Shimmer placeholder block used during transient refresh states.
class AppShimmerBox extends StatelessWidget {
  const AppShimmerBox({
    this.height = 64,
    this.width = double.infinity,
    this.radius = AppDimensions.radiusLg,
    super.key,
  });

  final double height;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceContainer,
      highlightColor: AppColors.surface,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
