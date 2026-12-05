import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/shared/components/app_badge_tone.dart';

class AppBadge extends StatelessWidget {
  const AppBadge({
    required this.label,
    this.tone = AppBadgeTone.success,
    this.showDot = true,
    super.key,
  });

  final String label;
  final AppBadgeTone tone;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final (Color container, Color onContainer, Color accent) = switch (tone) {
      AppBadgeTone.success => (
        AppColors.successContainer,
        AppColors.onSuccessContainer,
        AppColors.success,
      ),
      AppBadgeTone.warning => (
        AppColors.warningContainer,
        AppColors.onWarningContainer,
        AppColors.warning,
      ),
      AppBadgeTone.primary => (
        AppColors.primaryContainer,
        AppColors.onPrimaryContainer,
        AppColors.primary,
      ),
      AppBadgeTone.error => (
        AppColors.errorContainer,
        AppColors.onErrorContainer,
        AppColors.error,
      ),
      AppBadgeTone.neutral => (
        AppColors.secondaryContainer,
        AppColors.onSecondaryContainer,
        AppColors.secondary,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: container,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingSm,
          vertical: AppDimensions.spacingXs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showDot) ...<Widget>[
              Container(
                width: AppDimensions.badgeDotSize,
                height: AppDimensions.badgeDotSize,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingXs),
            ],
            Text(
              label,
              style: AppTextStyles.labelSm.copyWith(color: onContainer),
            ),
          ],
        ),
      ),
    );
  }
}
