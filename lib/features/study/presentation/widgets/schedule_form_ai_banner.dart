import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class ScheduleFormAiBanner extends StatelessWidget {
  const ScheduleFormAiBanner({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      key: const ValueKey<String>(StudyKeys.scheduleFormAiBanner),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.auto_awesome,
            size: AppDimensions.iconSizeLg,
            color: AppColors.onPrimaryContainer,
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  StudyStrings.scheduleFormAiBannerTitle,
                  style: AppTextStyles.labelLg.copyWith(
                    color: AppColors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingXs),
                Text(
                  StudyStrings.scheduleFormAiBannerSubtitle,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right,
            size: AppDimensions.iconSizeLg,
            color: AppColors.onPrimaryContainer,
          ),
        ],
      ),
    );
  }
}
