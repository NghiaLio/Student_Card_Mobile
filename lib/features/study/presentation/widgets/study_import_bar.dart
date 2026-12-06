import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class StudyImportBar extends StatelessWidget {
  const StudyImportBar({required this.onAiImport, super.key});

  final VoidCallback onAiImport;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.auto_awesome,
            size: AppDimensions.iconSize,
            color: AppColors.onPrimaryContainer,
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  StudyStrings.importTitle,
                  style: AppTextStyles.labelLg,
                ),
                Text(
                  StudyStrings.importSubtitle,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          AppButton(
            key: const ValueKey<String>(StudyKeys.aiImportButton),
            label: StudyStrings.aiImport,
            compact: true,
            onPressed: onAiImport,
          ),
        ],
      ),
    );
  }
}
