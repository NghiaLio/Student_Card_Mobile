import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class AgendaSlotCard extends StatelessWidget {
  const AgendaSlotCard({
    required this.start,
    required this.end,
    required this.title,
    required this.meta,
    this.highlight = false,
    this.isExam = false,
    super.key,
  });

  final String start;
  final String end;
  final String title;
  final String meta;
  final bool highlight;
  final bool isExam;

  @override
  Widget build(BuildContext context) {
    final accent = isExam ? AppColors.warning : AppColors.success;
    return AppCard(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  start,
                  style: AppTextStyles.monoMd.copyWith(
                    color: accent,
                  ),
                ),
                Text(
                  end,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Container(
              width: 3,
              decoration: BoxDecoration(
                color: accent,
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
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelLg,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingXs),
                      AppBadge(
                        label: isExam ? 'Lịch thi' : 'Lịch học',
                        tone: isExam
                            ? AppBadgeTone.warning
                            : AppBadgeTone.success,
                      ),
                    ],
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
