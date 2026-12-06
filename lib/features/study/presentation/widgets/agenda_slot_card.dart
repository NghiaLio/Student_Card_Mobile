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
    super.key,
  });

  final String start;
  final String end;
  final String title;
  final String meta;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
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
                    color: highlight
                        ? AppColors.primary
                        : AppColors.onSurfaceVariant,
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
              width: AppDimensions.outlineWidth,
              color: AppColors.outlineVariant,
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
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
            ),
          ],
        ),
      ),
    );
  }
}
