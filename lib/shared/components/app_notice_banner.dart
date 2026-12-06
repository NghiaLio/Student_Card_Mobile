import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';

import 'package:student_card_mobile/shared/components/app_notice_tone.dart';

class AppNoticeBanner extends StatelessWidget {
  const AppNoticeBanner({
    required this.icon,
    required this.message,
    this.title,
    this.tone = AppNoticeTone.warning,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String message;
  final String? title;
  final AppNoticeTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final (Color container, Color foreground) = switch (tone) {
      AppNoticeTone.warning => (
        AppColors.warningContainer,
        AppColors.onWarningContainer,
      ),
      AppNoticeTone.info => (
        AppColors.primaryContainer,
        AppColors.onPrimaryContainer,
      ),
      AppNoticeTone.neutral => (
        AppColors.surfaceContainer,
        AppColors.onSurfaceVariant,
      ),
      AppNoticeTone.error => (
        AppColors.errorContainer,
        AppColors.onErrorContainer,
      ),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: container,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: foreground.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: AppDimensions.iconSizeLg, color: foreground),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (title != null)
                  Text(
                    title!,
                    style: AppTextStyles.labelLg.copyWith(
                      color: foreground,
                    ),
                  ),
                Text(
                  message,
                  style: AppTextStyles.bodySm.copyWith(color: foreground),
                ),
                if (actionLabel != null && onAction != null) ...<Widget>[
                  const SizedBox(height: AppDimensions.spacingXs),
                  TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      foregroundColor: foreground,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: AppTextStyles.labelSm,
                    ),
                    child: Text(actionLabel!),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
