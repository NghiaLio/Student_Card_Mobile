import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_ai_import_data.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class AiImportSummaryCard extends StatelessWidget {
  const AiImportSummaryCard({
    required this.fileName,
    required this.semester,
    required this.mode,
    required this.onChangeFile,
    required this.onTapSemester,
    required this.onTapMode,
    super.key,
  });

  final String fileName;
  final String semester;
  final String mode;
  final VoidCallback onChangeFile;
  final VoidCallback onTapSemester;
  final VoidCallback onTapMode;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(
                Icons.description,
                size: AppDimensions.iconSizeLg,
                color: AppColors.onPrimaryContainer,
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(fileName, style: AppTextStyles.labelLg),
                    const SizedBox(height: AppDimensions.spacingXs),
                    Text(
                      StudyAiImportData.quotaNote,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const ValueKey<String>(StudyKeys.aiImportChangeFileButton),
                onPressed: onChangeFile,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.onPrimaryContainer,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  StudyStrings.aiImportChangeFile,
                  style: AppTextStyles.labelSm,
                ),
              ),
            ],
          ),
          const Divider(height: AppDimensions.spacingLg * 2),
          Row(
            children: <Widget>[
              Expanded(
                child: InkWell(
                  onTap: onTapSemester,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        StudyAiImportData.semesterLabel,
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingXs),
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(semester, style: AppTextStyles.labelLg),
                          ),
                          const Icon(
                            Icons.arrow_drop_down,
                            size: AppDimensions.iconSizeSm,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: onTapMode,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        StudyAiImportData.modeLabel,
                        style: AppTextStyles.labelSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingXs),
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(mode, style: AppTextStyles.labelLg),
                          ),
                          const Icon(
                            Icons.arrow_drop_down,
                            size: AppDimensions.iconSizeSm,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
