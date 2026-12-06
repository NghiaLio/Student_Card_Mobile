import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class ScheduleFormCard extends StatelessWidget {
  const ScheduleFormCard({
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
    required this.onPickDate,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onExtraChanged,
    super.key,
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
  final VoidCallback onPickDate;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final ValueChanged<String> onExtraChanged;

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
            textInputAction: TextInputAction.next,
            validator: (value) => (value?.trim().isEmpty ?? true)
                ? 'Vui lòng nhập tên môn học'
                : null,
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Row(
            children: <Widget>[
              Expanded(
                child: AppTextField(
                  key: const ValueKey<String>(StudyKeys.scheduleFormCodeInput),
                  label: StudyStrings.scheduleFormCodeLabel,
                  controller: codeController,
                  textInputAction: TextInputAction.next,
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
                  textInputAction: TextInputAction.next,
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
            readOnly: true,
            onTap: onPickDate,
            icon: Icons.calendar_today,
            suffix: const Icon(
              Icons.arrow_drop_down,
              color: AppColors.onSurfaceVariant,
            ),
            style: AppTextStyles.monoMd,
            validator: (value) => (value?.trim().isEmpty ?? true)
                ? 'Vui lòng chọn ngày'
                : null,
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
                  readOnly: true,
                  onTap: onPickStart,
                  suffix: const Icon(
                    Icons.access_time,
                    size: AppDimensions.iconSizeSm,
                    color: AppColors.onSurfaceVariant,
                  ),
                  style: AppTextStyles.monoMd,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: AppTextField(
                  key: const ValueKey<String>(StudyKeys.scheduleFormEndInput),
                  label: StudyStrings.scheduleFormEndLabel,
                  controller: endController,
                  readOnly: true,
                  onTap: onPickEnd,
                  suffix: const Icon(
                    Icons.access_time,
                    size: AppDimensions.iconSizeSm,
                    color: AppColors.onSurfaceVariant,
                  ),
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
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Vui lòng nhập phòng'
                      : null,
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
                  onChanged: onExtraChanged,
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
