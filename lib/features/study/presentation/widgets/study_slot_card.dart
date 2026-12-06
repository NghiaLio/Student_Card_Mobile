import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class StudySlotCard extends StatelessWidget {
  const StudySlotCard({
    required this.time,
    required this.title,
    required this.meta,
    this.timeColor,
    this.trailingLabel,
    this.badgeLabel,
    this.badgeTone = AppBadgeTone.success,
    this.onTap,
    super.key,
  });

  final String time;
  final String title;
  final String meta;
  final Color? timeColor;
  final String? trailingLabel;
  final String? badgeLabel;
  final AppBadgeTone badgeTone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  time,
                  style: AppTextStyles.monoMd.copyWith(
                    color: timeColor ?? AppColors.onPrimaryContainer,
                  ),
                ),
              ),
              if (badgeLabel != null)
                AppBadge(
                  label: badgeLabel!,
                  tone: badgeTone,
                  showDot: badgeTone == AppBadgeTone.success,
                )
              else if (trailingLabel != null)
                Text(
                  trailingLabel!,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Text(title, style: AppTextStyles.titleLg),
          const SizedBox(height: AppDimensions.spacingXs),
          Text(
            meta,
            style: AppTextStyles.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
