import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_grades_data.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/add_course_sheet.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/gpa_trend_chart_card.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/grade_course_card.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/grade_summary_card.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GradesPage extends StatelessWidget {
  const GradesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const BlocScope<StudyCubit>(
      child: _GradesView(),
    );
  }
}

class _GradesView extends StatelessWidget {
  const _GradesView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudyCubit>().state;
    final subtitle =
        'Hệ quy chuẩn: ${state.scalePreset == 'CUSTOM' ? 'Tùy chỉnh' : state.scalePreset} (${state.scale})';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(StudyKeys.gpaScreen),
            title: StudyStrings.gpaTitle,
            subtitle: subtitle,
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
                  GradeSummaryCard(
                    cumulativeGpa: state.formattedGpa4,
                    creditsText: state.formattedCredits,
                    scale10Text: state.formattedGpa10,
                    semesterGpaText: state.formattedSemesterGpa4,
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  GpaTrendChartCard(points: state.semesterTrendPoints),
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
                          onPressed: () => context.push(AppRoutes.aiImport),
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
                          onPressed: () => AddCourseSheet.show(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Text(
                        StudyGradesData.listTitle,
                        style: AppTextStyles.titleLg,
                      ),
                      Text(
                        '${state.courses.length} môn học',
                        style: AppTextStyles.labelSm,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  Semantics(
                    container: true,
                    label: StudyStrings.gradesSemanticTitle,
                    child: state.courses.isEmpty
                        ? AppCard(
                            child: Text(
                              StudyStrings.gradesEmpty,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodySm.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                        for (final (int index, course)
                            in state.courses.indexed) ...<Widget>[
                          if (index > 0)
                            const SizedBox(height: AppDimensions.spacingSm),
                          GradeCourseCard(
                            course: course,
                            includeInGpa: course.includeInGpa,
                            onToggleInclude: (value) => context
                                .read<StudyCubit>()
                                .toggleCourseInGpa(course.id, include: value),
                            onTap: () {
                              context.read<StudyCubit>().selectCourse(
                                course.id,
                              );
                              context.push(
                                AppRoutes.gradeDetail,
                                extra: course.id,
                              );
                            },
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
