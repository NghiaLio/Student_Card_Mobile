import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class DashboardInfoCard extends StatelessWidget {
  const DashboardInfoCard({
    required this.eyebrow,
    required this.eyebrowColor,
    required this.time,
    required this.title,
    required this.meta,
    super.key,
  });

  final String eyebrow;
  final Color eyebrowColor;
  final String time;
  final String title;
  final String meta;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  eyebrow,
                  style: AppTextStyles.labelSm.copyWith(color: eyebrowColor),
                ),
              ),
              Text(time, style: AppTextStyles.monoMd),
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
