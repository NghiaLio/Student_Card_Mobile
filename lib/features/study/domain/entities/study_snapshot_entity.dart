import 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';

class StudySnapshotEntity {
  const StudySnapshotEntity({
    required this.schedules,
    required this.courses,
    required this.gpaRules,
    required this.selectedCourseId,
    required this.scalePreset,
    required this.scale,
    required this.weight,
    required this.retake,
    required this.rounding,
    required this.includeFailed,
  });

  final List<ScheduleItem> schedules;
  final List<GradeCourseItem> courses;
  final List<GpaRuleItem> gpaRules;
  final String selectedCourseId;
  final String scalePreset;
  final String scale;
  final String weight;
  final String retake;
  final String rounding;
  final bool includeFailed;
}
