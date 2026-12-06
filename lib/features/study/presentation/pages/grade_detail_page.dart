import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/di/bloc_scope.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_grade_detail_data.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/grade_component_scores_card.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/grade_subject_summary_card.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class GradeDetailPage extends StatelessWidget {
  const GradeDetailPage({this.courseId, super.key});

  final String? courseId;

  @override
  Widget build(BuildContext context) {
    return BlocScope<StudyCubit>(
      child: _GradeDetailView(courseId: courseId),
    );
  }
}

class _GradeDetailView extends StatefulWidget {
  const _GradeDetailView({required this.courseId});

  final String? courseId;

  @override
  State<_GradeDetailView> createState() => _GradeDetailViewState();
}

class _GradeDetailViewState extends State<_GradeDetailView> {
  late GradeCourseItem _draftCourse;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = context.read<StudyCubit>().state;
      final id = widget.courseId ?? state.selectedCourseId;
      _draftCourse = state.courses.firstWhere(
        (c) => c.id == id,
        orElse: () => state.selectedCourse,
      );
      _initialized = true;
    }
  }

  Future<void> _editComponentScore(
    int index,
    GradeComponentItem component,
  ) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController(text: component.scoreLabel);
    final updatedScore = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(component.name, style: AppTextStyles.titleLg),
        content: Form(
          key: formKey,
          child: AppTextField(
            label: StudyStrings.componentScoreInputLabel,
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              final n = double.tryParse((v ?? '').replaceAll(',', '.'));
              return (n == null || n < 0 || n > 10)
                  ? 'Nhập điểm từ 0.0 đến 10.0'
                  : null;
            },
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(StudyStrings.cancelAction),
          ),
          TextButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final score = double.parse(
                controller.text.trim().replaceAll(',', '.'),
              );
              Navigator.of(dialogContext).pop(score);
            },
            child: const Text(StudyStrings.componentScoreUpdate),
          ),
        ],
      ),
    );
    if (updatedScore == null || !mounted) return;
    final nextComponents = <GradeComponentItem>[..._draftCourse.components];
    nextComponents[index] = component.copyWith(score: updatedScore);

    final totalWeight = nextComponents.fold<int>(
      0,
      (s, c) => s + c.weightPercent,
    );
    final raw10 = totalWeight == 0
        ? 0.0
        : nextComponents.fold<double>(
                0,
                (s, c) => s + c.score * c.weightPercent,
              ) /
              totalWeight;
    final new10 = double.parse(raw10.toStringAsFixed(1));
    final rules = <GpaRuleItem>[...context.read<StudyCubit>().state.gpaRules]
      ..sort((a, b) => b.minScore.compareTo(a.minScore));
    final matched = rules.firstWhere(
      (r) => new10 >= r.minScore,
      orElse: () => rules.last,
    );

    setState(() {
      _draftCourse = _draftCourse.copyWith(
        components: nextComponents,
        score10: new10,
        score4: matched.scale4,
        letter: matched.letter,
      );
    });
  }

  Future<void> _onDelete() async {
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: 'Xóa môn học?',
      message:
          'Bạn có chắc muốn xóa "${_draftCourse.name}" khỏi bảng điểm và tính lại GPA?',
      confirmLabel: StudyStrings.gradeDetailDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    context.read<StudyCubit>().deleteCourse(_draftCourse.id);
    showAppSnackBar(context, 'Đã xóa môn "${_draftCourse.name}"');
    context.pop();
  }

  void _onSave() {
    context.read<StudyCubit>().updateCourseDetail(
      id: _draftCourse.id,
      includeInGpa: _draftCourse.includeInGpa,
      components: _draftCourse.components,
    );
    showAppSnackBar(
      context,
      'Đã lưu thay đổi & tính lại GPA',
      isSuccess: true,
    );
    context.pop();
  }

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
                  GradeSubjectSummaryCard(
                    codeLine: _draftCourse.codeLine,
                    courseName: _draftCourse.name,
                    badgeLabel: _draftCourse.badgeLabel,
                    pass: _draftCourse.pass,
                    finalScore: _draftCourse.score10Label,
                    gpaScore: _draftCourse.score4Label,
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  const Text(
                    StudyGradeDetailData.breakdownTitle,
                    style: AppTextStyles.titleLg,
                  ),
                  const SizedBox(height: AppDimensions.spacingMd),
                  GradeComponentScoresCard(
                    components: _draftCourse.components,
                    onEditComponent: _editComponentScore,
                  ),
                  const SizedBox(height: AppDimensions.spacingXl),
                  _buildSettingsCard(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomBar(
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
                onPressed: _onDelete,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Expanded(
              flex: 2,
              child: AppButton(
                key: const ValueKey<String>(StudyKeys.gradeDetailSaveButton),
                label: StudyStrings.gradeDetailSave,
                expanded: true,
                onPressed: _onSave,
              ),
            ),
          ],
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
                value: _draftCourse.includeInGpa,
                onChanged: (value) => setState(
                  () => _draftCourse = _draftCourse.copyWith(
                    includeInGpa: value ?? _draftCourse.includeInGpa,
                  ),
                ),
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
                  _draftCourse.source,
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
