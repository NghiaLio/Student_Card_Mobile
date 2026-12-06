import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class ScheduleFormPage extends StatefulWidget {
  const ScheduleFormPage({super.key});

  @override
  State<ScheduleFormPage> createState() => _ScheduleFormPageState();
}

class _ScheduleFormPageState extends State<ScheduleFormPage> {
  int _typeIndex = 0;
  bool _repeatWeekly = true;

  late final TextEditingController _subjectController = TextEditingController(
    text: StudyStrings.scheduleFormSubjectValue,
  );
  late final TextEditingController _codeController = TextEditingController(
    text: StudyStrings.scheduleFormCodeValue,
  );
  late final TextEditingController _groupController = TextEditingController(
    text: StudyStrings.scheduleFormGroupValue,
  );
  late final TextEditingController _dateController = TextEditingController(
    text: StudyStrings.scheduleFormDateValue,
  );
  late final TextEditingController _startController = TextEditingController(
    text: StudyStrings.scheduleFormStartValue,
  );
  late final TextEditingController _endController = TextEditingController(
    text: StudyStrings.scheduleFormEndValue,
  );
  late final TextEditingController _roomController = TextEditingController(
    text: StudyStrings.scheduleFormRoomValue,
  );
  late final TextEditingController _extraController = TextEditingController(
    text: StudyStrings.scheduleFormLecturerValue,
  );

  bool get _isExam => _typeIndex == 1;

  @override
  void dispose() {
    _subjectController.dispose();
    _codeController.dispose();
    _groupController.dispose();
    _dateController.dispose();
    _startController.dispose();
    _endController.dispose();
    _roomController.dispose();
    _extraController.dispose();
    super.dispose();
  }

  void _onTypeChanged(int index) {
    setState(() {
      _typeIndex = index;
      _extraController.text = index == 1
          ? StudyStrings.scheduleFormSeatValue
          : StudyStrings.scheduleFormLecturerValue;
    });
  }

  void _onCancel() {
    context.pop();
  }

  void _onSave() {
    // TODO(student-card-team): call POST /api/schedules with the form values
    // (type, subject, code, group, date, time range, room, extra, repeat).
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppScreenHeader(
            key: const ValueKey<String>(StudyKeys.scheduleFormScreen),
            title: StudyStrings.scheduleFormTitle,
            subtitle: StudyStrings.headerSubtitle,
            onBack: _onCancel,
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
                  _AiBanner(onTap: () => context.push(AppRoutes.aiImport)),
                  const SizedBox(height: AppDimensions.spacingLg),
                  _TypeSwitcher(
                    selectedIndex: _typeIndex,
                    onChanged: _onTypeChanged,
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  _ScheduleFormCard(
                    isExam: _isExam,
                    repeatWeekly: _repeatWeekly,
                    onRepeatChanged: (value) =>
                        setState(() => _repeatWeekly = value),
                    subjectController: _subjectController,
                    codeController: _codeController,
                    groupController: _groupController,
                    dateController: _dateController,
                    startController: _startController,
                    endController: _endController,
                    roomController: _roomController,
                    extraController: _extraController,
                  ),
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
                    StudyKeys.scheduleFormCancelButton,
                  ),
                  label: StudyStrings.scheduleFormCancel,
                  variant: AppButtonVariant.secondary,
                  expanded: true,
                  onPressed: _onCancel,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                flex: 2,
                child: AppButton(
                  key: const ValueKey<String>(
                    StudyKeys.scheduleFormSaveButton,
                  ),
                  label: StudyStrings.scheduleFormSave,
                  icon: Icons.check,
                  expanded: true,
                  onPressed: _onSave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiBanner extends StatelessWidget {
  const _AiBanner({required this.onTap});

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

class _TypeSwitcher extends StatelessWidget {
  const _TypeSwitcher({required this.selectedIndex, required this.onChanged});

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: StudyStrings.scheduleFormTypeSemanticLabel,
      child: AppSegmentedTab<int>(
        items: const <AppSegmentedTabItem<int>>[
          AppSegmentedTabItem<int>(
            label: StudyStrings.scheduleFormTypeClass,
            icon: Icons.school,
          ),
          AppSegmentedTabItem<int>(
            label: StudyStrings.scheduleFormTypeExam,
            icon: Icons.assignment,
          ),
        ],
        selectedIndex: selectedIndex,
        labelTextStyle: AppTextStyles.labelLg,
        onChanged: onChanged,
      ),
    );
  }
}

class _ScheduleFormCard extends StatelessWidget {
  const _ScheduleFormCard({
    required this.isExam,
    required this.repeatWeekly,
    required this.onRepeatChanged,
    required this.subjectController,
    required this.codeController,
    required this.groupController,
    required this.dateController,
    required this.startController,
    required this.endController,
    required this.roomController,
    required this.extraController,
  });

  final bool isExam;
  final bool repeatWeekly;
  final ValueChanged<bool> onRepeatChanged;
  final TextEditingController subjectController;
  final TextEditingController codeController;
  final TextEditingController groupController;
  final TextEditingController dateController;
  final TextEditingController startController;
  final TextEditingController endController;
  final TextEditingController roomController;
  final TextEditingController extraController;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            key: const ValueKey<String>(StudyKeys.scheduleFormSubjectInput),
            label: StudyStrings.scheduleFormSubjectLabel,
            controller: subjectController,
            hintText: StudyStrings.scheduleFormSubjectHint,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Row(
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  key: const ValueKey<String>(StudyKeys.scheduleFormCodeInput),
                  label: StudyStrings.scheduleFormCodeLabel,
                  controller: codeController,
                  style: AppTextStyles.monoMd,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: AppTextField(
                  key: const ValueKey<String>(
                    StudyKeys.scheduleFormGroupInput,
                  ),
                  label: StudyStrings.scheduleFormGroupLabel,
                  controller: groupController,
                  style: AppTextStyles.monoMd,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          AppTextField(
            key: const ValueKey<String>(StudyKeys.scheduleFormDateInput),
            label: isExam
                ? StudyStrings.scheduleFormDateExamLabel
                : StudyStrings.scheduleFormDateClassLabel,
            controller: dateController,
            icon: Icons.calendar_today,
            style: AppTextStyles.monoMd,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Row(
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  key: const ValueKey<String>(
                    StudyKeys.scheduleFormStartInput,
                  ),
                  label: StudyStrings.scheduleFormStartLabel,
                  controller: startController,
                  style: AppTextStyles.monoMd,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: AppTextField(
                  key: const ValueKey<String>(StudyKeys.scheduleFormEndInput),
                  label: StudyStrings.scheduleFormEndLabel,
                  controller: endController,
                  style: AppTextStyles.monoMd,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Row(
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  key: const ValueKey<String>(StudyKeys.scheduleFormRoomInput),
                  label: isExam
                      ? StudyStrings.scheduleFormRoomExamLabel
                      : StudyStrings.scheduleFormRoomClassLabel,
                  controller: roomController,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: AppTextField(
                  key: const ValueKey<String>(
                    StudyKeys.scheduleFormExtraInput,
                  ),
                  label: isExam
                      ? StudyStrings.scheduleFormSeatLabel
                      : StudyStrings.scheduleFormLecturerLabel,
                  controller: extraController,
                ),
              ),
            ],
          ),
          if (!isExam) ...<Widget>[
            const Divider(height: AppDimensions.spacingLg),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        StudyStrings.scheduleFormRepeatTitle,
                        style: AppTextStyles.labelLg,
                      ),
                      const SizedBox(height: AppDimensions.spacingXs),
                      Text(
                        StudyStrings.scheduleFormRepeatSubtitle,
                        style: AppTextStyles.bodySm.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Checkbox(
                  key: const ValueKey<String>(
                    StudyKeys.scheduleFormRepeatCheckbox,
                  ),
                  value: repeatWeekly,
                  activeColor: AppColors.primary,
                  onChanged: (value) =>
                      onRepeatChanged(value ?? repeatWeekly),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
