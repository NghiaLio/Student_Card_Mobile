import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_grades_data.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/grade_course_card.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/grade_summary_card.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GradesPage extends StatefulWidget {
  const GradesPage({super.key});

  @override
  State<GradesPage> createState() => _GradesPageState();
}

class _GradesPageState extends State<GradesPage> {
  late final List<bool> _includeFlags = StudyGradesData.courses
      .map((course) => course.includeInGpa)
      .toList();

  void _onToggleInclude(int index, bool value) {
    setState(() => _includeFlags[index] = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(StudyKeys.gpaScreen),
            title: StudyStrings.gpaTitle,
            subtitle: StudyStrings.gpaSubtitle,
            onBack: () => context.pop(),
            trailing: _GpaConfigButton(
              key: const ValueKey<String>(StudyKeys.gpaConfigButton),
              onTap: () => context.push(AppRoutes.gpaConfig),
            ),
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
                  const GradeSummaryCard(),
                  const SizedBox(height: AppDimensions.spacingXl),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppButton(
                          key: const ValueKey<String>(
                            StudyKeys.gpaImportButton,
                          ),
                          label: StudyStrings.gpaImportAction,
                          icon: Icons.upload_file,
                          compact: true,
                          expanded: true,
                          onPressed: () {},
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingSm),
                      Expanded(
                        child: AppButton(
                          key: const ValueKey<String>(
                            StudyKeys.gpaAddSubjectButton,
                          ),
                          label: StudyStrings.gpaAddSubjectAction,
                          icon: Icons.add,
                          compact: true,
                          expanded: true,
                          variant: AppButtonVariant.secondary,
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        StudyGradesData.listTitle,
                        style: AppTextStyles.titleLg,
                      ),
                      Text(
                        StudyGradesData.listCount,
                        style: AppTextStyles.labelSm,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  Semantics(
                    container: true,
                    label: StudyStrings.gradesSemanticTitle,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (
                          var index = 0;
                          index < StudyGradesData.courses.length;
                          index++
                        ) ...<Widget>[
                          if (index > 0)
                            const SizedBox(height: AppDimensions.spacingSm),
                          GradeCourseCard(
                            course: StudyGradesData.courses[index],
                            includeInGpa: _includeFlags[index],
                            onToggleInclude: (value) =>
                                _onToggleInclude(index, value),
                            onTap: () => context.push(AppRoutes.gradeDetail),
                          ),
                        ],
                      ],
                    ),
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

class _GpaConfigButton extends StatelessWidget {
  const _GpaConfigButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Tooltip(
        message: StudyStrings.gpaConfigTooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            child: const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingMd,
                vertical: AppDimensions.spacingSm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.tune,
                    size: AppDimensions.iconSize,
                    color: AppColors.onSurface,
                  ),
                  SizedBox(width: AppDimensions.spacingXs),
                  Text(
                    StudyStrings.gpaConfigAction,
                    style: AppTextStyles.labelSm,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
