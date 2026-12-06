import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_grades_data.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GradeCourseCard extends StatelessWidget {
  const GradeCourseCard({
    required this.course,
    required this.includeInGpa,
    required this.onToggleInclude,
    this.onTap,
    super.key,
  });

  final GradeCourseRecord course;
  final bool includeInGpa;
  final ValueChanged<bool> onToggleInclude;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(course.name, style: AppTextStyles.labelLg),
                    Text(
                      course.meta,
                      style: AppTextStyles.bodySm.copyWith(
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Text(
                course.grade4,
                style: AppTextStyles.monoMd.copyWith(
                  color: course.includeInGpa
                      ? AppColors.onSurface
                      : AppColors.onSurfaceVariant,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              AppBadge(
                label: course.letter,
                tone: course.successTone
                    ? AppBadgeTone.success
                    : AppBadgeTone.neutral,
                showDot: false,
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: AppDimensions.spacingMd),
            child: Divider(height: AppDimensions.outlineWidth),
          ),
          Semantics(
            container: true,
            label: StudyStrings.gpaIncludeCheckboxSemanticLabel.replaceAll(
              '{name}',
              course.name,
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: AppDimensions.spacingSm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      includeInGpa
                          ? StudyStrings.gpaIncludeLabel
                          : StudyStrings.gpaExcludeLabel,
                      style: AppTextStyles.bodySm,
                    ),
                  ),
                  Checkbox(
                    key: ValueKey<String>(
                      '${StudyKeys.gpaCourseCheckbox}${course.name}',
                    ),
                    value: includeInGpa,
                    onChanged: (value) =>
                        onToggleInclude(value ?? !includeInGpa),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
