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

  Color get _accentColor => switch (badgeTone) {
    AppBadgeTone.warning => AppColors.warning,
    AppBadgeTone.error => AppColors.error,
    AppBadgeTone.success => AppColors.success,
    AppBadgeTone.primary => AppColors.primary,
    AppBadgeTone.neutral => AppColors.outlineVariant,
  };

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              width: 3,
              decoration: BoxDecoration(
                color: _accentColor,
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          time,
                          style: AppTextStyles.monoMd.copyWith(
                            color: timeColor ?? _accentColor,
                          ),
                        ),
                      ),
                      if (badgeLabel != null)
                        AppBadge(
                          label: badgeLabel!,
                          tone: badgeTone,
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
                  const SizedBox(height: AppDimensions.spacingXs),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelLg,
                  ),
                  const SizedBox(height: AppDimensions.spacingXs),
                  Text(
                    meta,
                    style: AppTextStyles.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
