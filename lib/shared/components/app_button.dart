import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/shared/components/app_button_variant.dart';

/// Base action button component supporting sync and async callbacks.
///
/// When [onPressedAsync] is provided, tapping the button automatically shows
/// a loading spinner and blocks duplicate taps until the returned [Future]
/// completes.
class AppButton extends StatefulWidget {
  const AppButton({
    required this.label,
    this.onPressed,
    this.onPressedAsync,
    this.icon,
    this.expanded = false,
    this.compact = false,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    super.key,
  }) : assert(
         onPressed == null || onPressedAsync == null,
         'Provide either onPressed or onPressedAsync, not both.',
       );

  final String label;
  final VoidCallback? onPressed;
  final Future<void> Function()? onPressedAsync;
  final IconData? icon;
  final bool expanded;
  final bool compact;
  final bool isLoading;
  final AppButtonVariant variant;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPending = false;

  bool get _effectiveLoading => widget.isLoading || _isPending;
  bool get _hasCallback =>
      widget.onPressed != null || widget.onPressedAsync != null;
  bool get _enabled => _hasCallback && !_effectiveLoading;

  Future<void> _handleTap() async {
    if (!_enabled) return;
    final syncCallback = widget.onPressed;
    if (syncCallback != null) {
      syncCallback();
      return;
    }
    final asyncCallback = widget.onPressedAsync;
    if (asyncCallback == null) return;
    setState(() => _isPending = true);
    try {
      await asyncCallback();
    } finally {
      if (mounted) {
        setState(() => _isPending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final (
      Color background,
      Color foreground,
      Color? border,
    ) = switch (widget.variant) {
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
      AppButtonVariant.text => (
        Colors.transparent,
        AppColors.primary,
        null,
      ),
    };
    final effectiveLoading = _effectiveLoading;
    final enabled = _enabled;
    final effectiveForeground = enabled
        ? foreground
        : (effectiveLoading ? foreground : AppColors.onSurfaceVariant);
    final effectiveBackground =
        enabled ||
            effectiveLoading ||
            widget.variant == AppButtonVariant.text
        ? background
        : AppColors.surfaceDim;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: effectiveBackground,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: border == null ? null : Border.all(color: border),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? _handleTap : null,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.compact
                    ? AppDimensions.spacingMd
                    : AppDimensions.spacingLg,
                vertical: widget.compact
                    ? AppDimensions.spacingSm
                    : AppDimensions.spacingMd,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Opacity(
                    opacity: effectiveLoading ? 0 : 1,
                    child: Row(
                      mainAxisSize:
                          widget.expanded ? MainAxisSize.max : MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        if (widget.icon != null) ...<Widget>[
                          Icon(
                            widget.icon,
                            size: AppDimensions.iconSize,
                            color: effectiveForeground,
                          ),
                          const SizedBox(width: AppDimensions.spacingXs),
                        ],
                        Flexible(
                          child: Text(
                            widget.label,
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
                  if (effectiveLoading)
                    SizedBox.square(
                      dimension: AppDimensions.iconSizeSm,
                      child: CircularProgressIndicator(
                        strokeWidth: AppDimensions.loaderStrokeWidth,
                        color: effectiveForeground,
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
