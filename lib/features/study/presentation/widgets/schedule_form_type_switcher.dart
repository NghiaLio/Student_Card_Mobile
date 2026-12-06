import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class ScheduleFormTypeSwitcher extends StatelessWidget {
  const ScheduleFormTypeSwitcher({
    required this.selectedIndex,
    required this.onChanged,
    super.key,
  });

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
