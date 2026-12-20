import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/shared/components/app_button.dart';
import 'package:student_card_mobile/shared/components/app_button_variant.dart';
import 'package:student_card_mobile/shared/components/app_card.dart';

/// Reusable inline empty/error state card with optional Retry action.
class AppStateView extends StatelessWidget {
  const AppStateView({
    required this.message,
    this.title,
    this.icon = Icons.inbox_outlined,
    this.isError = false,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String message;
  final String? title;
  final IconData icon;
  final bool isError;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final accent = isError ? AppColors.error : AppColors.onSurfaceVariant;
    return AppCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: AppDimensions.iconSizeLg, color: accent),
          if (title != null && title!.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: AppDimensions.spacingSm),
            Text(
              title!,
              textAlign: TextAlign.center,
              style: AppTextStyles.titleLg.copyWith(
                color: isError ? AppColors.error : AppColors.onSurface,
              ),
            ),
          ],
          const SizedBox(height: AppDimensions.spacingXs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: AppDimensions.spacingMd),
            AppButton(
              label: actionLabel!,
              variant: AppButtonVariant.secondary,
              compact: true,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
