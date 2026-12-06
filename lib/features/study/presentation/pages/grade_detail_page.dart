import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_grade_detail_data.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/grade_component_scores_card.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/grade_subject_summary_card.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GradeDetailPage extends StatefulWidget {
  const GradeDetailPage({super.key});

  @override
  State<GradeDetailPage> createState() => _GradeDetailPageState();
}

class _GradeDetailPageState extends State<GradeDetailPage> {
  bool _includeInGpa = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(StudyKeys.gradeDetailScreen),
            title: StudyStrings.gradeDetailTitle,
            subtitle: StudyStrings.headerSubtitle,
            onBack: () => context.pop(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.pageMargin,
                vertical: AppDimensions.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const GradeSubjectSummaryCard(),
                  const SizedBox(height: AppDimensions.spacingXl),
                  const Text(
                    StudyGradeDetailData.breakdownTitle,
                    style: AppTextStyles.titleLg,
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  const GradeComponentScoresCard(),
                  const SizedBox(height: AppDimensions.spacingXl),
                  _buildSettingsCard(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.pageMargin,
            vertical: AppDimensions.spacingMd,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  key: const ValueKey<String>(
                    StudyKeys.gradeDetailDeleteButton,
                  ),
                  label: StudyStrings.gradeDetailDelete,
                  variant: AppButtonVariant.destructive,
                  expanded: true,
                  onPressed: () {
                    // TODO(student-card-team): call DELETE /api/grades/{gradeId}.
                    context.pop();
                  },
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                flex: 2,
                child: AppButton(
                  key: const ValueKey<String>(StudyKeys.gradeDetailSaveButton),
                  label: StudyStrings.gradeDetailSave,
                  expanded: true,
                  onPressed: () {
                    // TODO(student-card-team): call PUT /api/grades/{gradeId}.
                    context.pop();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            StudyGradeDetailData.settingsTitle,
            style: AppTextStyles.titleLg,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      StudyGradeDetailData.includeLabel,
                      style: AppTextStyles.labelLg,
                    ),
                    Text(
                      StudyGradeDetailData.includeHint,
                      style: AppTextStyles.bodySm,
                    ),
                  ],
                ),
              ),
              Checkbox(
                key: const ValueKey<String>(
                  StudyKeys.gradeDetailIncludeCheckbox,
                ),
                value: _includeInGpa,
                onChanged: (value) =>
                    setState(() => _includeInGpa = value ?? _includeInGpa),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: AppDimensions.spacingMd),
            child: Divider(height: AppDimensions.outlineWidth),
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppDimensions.spacingMd),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Text(
                  StudyGradeDetailData.sourceLabel,
                  style: AppTextStyles.bodySm,
                ),
                Text(
                  StudyGradeDetailData.sourceValue,
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
