import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/shared/components/app_button_variant.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    this.onPressed,
    this.icon,
    this.expanded = false,
    this.compact = false,
    this.variant = AppButtonVariant.primary,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;
  final bool compact;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final (
      Color background,
      Color foreground,
      Color? border,
    ) = switch (variant) {
      AppButtonVariant.primary => (
        AppColors.primary,
        AppColors.onPrimary,
        null,
      ),
      AppButtonVariant.secondary => (
        AppColors.surfaceContainer,
        AppColors.onSurface,
        AppColors.outlineVariant,
      ),
      AppButtonVariant.destructive => (
        AppColors.errorContainer,
        AppColors.onErrorContainer,
        AppColors.error.withValues(alpha: 0.2),
      ),
    };
    final enabled = onPressed != null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: enabled ? background : AppColors.surfaceDim,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact
                  ? AppDimensions.spacingMd
                  : AppDimensions.spacingLg,
              vertical: compact
                  ? AppDimensions.spacingSm
                  : AppDimensions.spacingMd,
            ),
            child: Row(
              mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: AppDimensions.iconSize, color: foreground),
                  const SizedBox(width: AppDimensions.spacingXs),
                ],
                Text(
                  label,
                  style: AppTextStyles.labelLg.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
