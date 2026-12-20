import 'package:student_card_mobile/core/utils/json_value_parser.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_component_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_state.dart';

abstract final class StudyCacheMapper {
  static const String cacheKey = 'cache_study_snapshot';

  static Map<String, dynamic> toJson(StudyState state) => <String, dynamic>{
    'schedules': state.schedules.map(_scheduleToJson).toList(),
    'courses': state.courses.map(_courseToJson).toList(),
    'gpa_rules': state.gpaRules.map(_ruleToJson).toList(),
    'selected_course_id': state.selectedCourseId,
    'scale_preset': state.scalePreset,
    'scale': state.scale,
    'weight': state.weight,
    'retake': state.retake,
    'rounding': state.rounding,
    'include_failed': state.includeFailed,
  };

  static StudyState applyFromJson(
    StudyState current,
    Map<String, dynamic> json,
  ) {
    final rawSchedules = json['schedules'];
    final rawCourses = json['courses'];
    final rawRules = json['gpa_rules'];
    return current.copyWith(
      schedules: rawSchedules is List
          ? rawSchedules
                .whereType<Map<dynamic, dynamic>>()
                .map(
                  (item) => ScheduleItem.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : current.schedules,
      courses: rawCourses is List
          ? rawCourses
                .whereType<Map<dynamic, dynamic>>()
                .map(
                  (item) => GradeCourseItem.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : current.courses,
      gpaRules: rawRules is List
          ? rawRules
                .whereType<Map<dynamic, dynamic>>()
                .map(
                  (item) => GpaRuleItem.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : current.gpaRules,
      selectedCourseId: JsonValueParser.asNullableString(
        json['selected_course_id'],
      ),
      scalePreset: JsonValueParser.asNullableString(json['scale_preset']),
      scale: JsonValueParser.asNullableString(json['scale']),
      weight: JsonValueParser.asNullableString(json['weight']),
      retake: JsonValueParser.asNullableString(json['retake']),
      rounding: JsonValueParser.asNullableString(json['rounding']),
      includeFailed: json['include_failed'] as bool?,
    );
  }

  static Map<String, dynamic> _scheduleToJson(ScheduleItem item) =>
      <String, dynamic>{
        'id': item.id,
        'date': item.date.toIso8601String(),
        if (item.endDate != null) 'end_date': item.endDate!.toIso8601String(),
        'start_time': item.startTime,
        'end_time': item.endTime,
        'subject_name': item.subjectName,
        'course_code': item.courseCode,
        'class_group': item.classGroup,
        'room': item.room,
        'extra_info': item.extraInfo,
        'is_exam': item.isExam,
        'credits': item.credits,
        'repeat_weekly': item.repeatWeekly,
        'highlight': item.highlight,
        'period_badge': item.periodBadge,
      };

  static Map<String, dynamic> _courseToJson(GradeCourseItem item) =>
      <String, dynamic>{
        'id': item.id,
        'code': item.code,
        'name': item.name,
        'credits': item.credits,
        'score_10': item.score10,
        'score_4': item.score4,
        'letter': item.letter,
        'include_in_gpa': item.includeInGpa,
        'source': item.source,
        'components': item.components.map(_componentToJson).toList(),
      };

  static Map<String, dynamic> _componentToJson(GradeComponentItem item) =>
      <String, dynamic>{
        'name': item.name,
        'weight_percent': item.weightPercent,
        'score': item.score,
      };

  static Map<String, dynamic> _ruleToJson(GpaRuleItem item) =>
      <String, dynamic>{
        'min_score': item.minScore,
        'letter': item.letter,
        'scale_4': item.scale4,
        'pass': item.pass,
      };
}
