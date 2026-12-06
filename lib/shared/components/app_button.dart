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
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;
  final bool compact;
  final bool isLoading;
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
    final enabled = onPressed != null && !isLoading;
    final effectiveForeground = enabled
        ? foreground
        : (isLoading ? foreground : AppColors.onSurfaceVariant);

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: enabled || isLoading ? background : AppColors.surfaceDim,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: border == null ? null : Border.all(color: border),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onPressed : null,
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
                  if (isLoading) ...<Widget>[
                    SizedBox.square(
                      dimension: AppDimensions.iconSizeSm,
                      child: CircularProgressIndicator(
                        strokeWidth: AppDimensions.loaderStrokeWidth,
                        color: effectiveForeground,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                  ] else if (icon != null) ...<Widget>[
                    Icon(
                      icon,
                      size: AppDimensions.iconSize,
                      color: effectiveForeground,
                    ),
                    const SizedBox(width: AppDimensions.spacingXs),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelLg.copyWith(
                        color: effectiveForeground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
