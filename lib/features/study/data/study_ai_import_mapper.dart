import 'package:student_card_mobile/features/study/data/study_ai_import_data.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';

abstract final class StudyAiImportMapper {
  static List<ScheduleItem> toSchedules(Iterable<int> selectedRows) {
    return <ScheduleItem>[
      for (final index in selectedRows)
        ScheduleItem(
          id: 'ai-$index-${DateTime.now().millisecondsSinceEpoch}',
          date: index == 2 ? DateTime(2026, 12, 6) : DateTime(2026, 12, 5),
          startTime: index == 0
              ? '09:30'
              : (index == 1 ? '13:30' : '07:30'),
          endTime: index == 0
              ? '11:30'
              : (index == 1 ? '15:30' : '09:30'),
          subjectName: StudyAiImportData.rows[index].name,
          courseCode: 'IT4${400 + index * 10}',
          classGroup: 'KTPM2026',
          room: index == 0
              ? 'Phòng B304'
              : (index == 1 ? 'Phòng C102' : 'Phòng A201'),
          extraInfo: 'Nhập từ AI Import',
          isExam: false,
          highlight: index == 0,
          periodBadge: index == 0 ? StudyStrings.slot1Badge : 'AI',
        ),
    ];
  }
}
