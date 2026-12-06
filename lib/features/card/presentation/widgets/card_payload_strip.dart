import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';

class CardPayloadStrip extends StatelessWidget {
  const CardPayloadStrip({
    required this.value,
    required this.valueStyle,
    required this.action,
    this.valueColor,
    this.onActionTap,
    super.key,
  });

  final String value;
  final TextStyle valueStyle;
  final Color? valueColor;
  final String action;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    final badge = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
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
            if (onActionTap != null) ...<Widget>[
              const Icon(
                Icons.refresh,
                size: AppDimensions.iconSizeXs,
                color: AppColors.onPrimaryContainer,
              ),
              const SizedBox(width: AppDimensions.spacingXs),
            ],
            Text(
              action,
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingSm,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: valueStyle.copyWith(color: valueColor),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            if (onActionTap != null)
              InkWell(
                onTap: onActionTap,
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                child: badge,
              )
            else
              badge,
          ],
        ),
      ),
    );
  }
}
