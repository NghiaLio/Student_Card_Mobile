import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/presentation/widgets/agenda_slot_card.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

class StudyAgendaSection extends StatelessWidget {
  const StudyAgendaSection({
    required this.selectedDay,
    required this.items,
    this.onItemTap,
    super.key,
  });

  final DateTime selectedDay;
  final List<ScheduleItem> items;
  final ValueChanged<ScheduleItem>? onItemTap;

  String _dayHeaderTitle() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final target = DateTime(
      selectedDay.year,
      selectedDay.month,
      selectedDay.day,
    );
    final formatted = AppFormatters.formatWeekdayDateVi(selectedDay);
    if (target == today) return 'Hôm nay · $formatted';
    if (target == tomorrow) return 'Ngày mai · $formatted';
    return formatted;
  }

  String _countLabel() {
    if (items.isEmpty) return StudyStrings.emptyCount;
    final hasOnlyExams = items.every((e) => e.isExam);
    return hasOnlyExams ? '${items.length} môn thi' : '${items.length} môn học';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                _dayHeaderTitle(),
                style: AppTextStyles.labelLg,
              ),
            ),
            Text(
              _countLabel(),
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        if (items.isEmpty)
          AppCard(
            child: Text(
              StudyStrings.emptyAgenda,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(
                bottom: AppDimensions.spacingSm,
              ),
              child: InkWell(
                onTap: onItemTap == null ? null : () => onItemTap!(item),
                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                child: AgendaSlotCard(
                  start: item.startTime,
                  end: item.endTime,
                  title: item.isExam
                      ? 'Thi: ${item.subjectName}'
                      : item.subjectName,
                  meta: item.metaLine,
                  highlight: item.highlight,
                  isExam: item.isExam,
                ),
              ),
            ),
      ],
    );
  }
}
