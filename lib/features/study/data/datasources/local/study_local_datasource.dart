import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/core/utils/json_value_parser.dart';
import 'package:student_card_mobile/features/study/data/study_cache_mapper.dart';
import 'package:student_card_mobile/features/study/domain/entities/study_snapshot_entity.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';

class StudyLocalDataSource {
  StudyLocalDataSource({AppCacheStorage? cacheStorage})
    : _cacheStorage = cacheStorage ?? InMemoryAppCacheStorage();

  final AppCacheStorage _cacheStorage;

  Future<StudySnapshotEntity?> readCachedSnapshot() async {
    final json = await _cacheStorage.readJson(StudyCacheMapper.cacheKey);
    if (json == null) return null;
    final rawSchedules = json['schedules'];
    final rawCourses = json['courses'];
    final rawRules = json['gpa_rules'];
    return StudySnapshotEntity(
      schedules: rawSchedules is List
          ? rawSchedules
                .whereType<Map<dynamic, dynamic>>()
                .map((e) => ScheduleItem.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const <ScheduleItem>[],
      courses: rawCourses is List
          ? rawCourses
                .whereType<Map<dynamic, dynamic>>()
                .map(
                  (e) => GradeCourseItem.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const <GradeCourseItem>[],
      gpaRules: rawRules is List
          ? rawRules
                .whereType<Map<dynamic, dynamic>>()
                .map((e) => GpaRuleItem.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const <GpaRuleItem>[],
      selectedCourseId: JsonValueParser.asString(json['selected_course_id']),
      scalePreset: JsonValueParser.asString(
        json['scale_preset'],
        defaultValue: 'CUSTOM',
      ),
      scale: JsonValueParser.asString(json['scale'], defaultValue: '4.0'),
      weight: JsonValueParser.asString(
        json['weight'],
        defaultValue: 'Tính theo số tín chỉ (WEIGHTED_BY_CREDITS)',
      ),
      retake: JsonValueParser.asString(
        json['retake'],
        defaultValue: 'Điểm cao nhất',
      ),
      rounding: JsonValueParser.asString(
        json['rounding'],
        defaultValue: '2 chữ số (0.00)',
      ),
      includeFailed: json['include_failed'] != false,
    );
  }

  Future<void> saveCachedSnapshot(StudySnapshotEntity snapshot) {
    return _cacheStorage.writeJson(StudyCacheMapper.cacheKey, <String, dynamic>{
      'schedules': snapshot.schedules.map(_scheduleToJson).toList(),
      'courses': snapshot.courses.map(_courseToJson).toList(),
      'gpa_rules': snapshot.gpaRules.map(_ruleToJson).toList(),
      'selected_course_id': snapshot.selectedCourseId,
      'scale_preset': snapshot.scalePreset,
      'scale': snapshot.scale,
      'weight': snapshot.weight,
      'retake': snapshot.retake,
      'rounding': snapshot.rounding,
      'include_failed': snapshot.includeFailed,
    });
  }

  Map<String, dynamic> _scheduleToJson(ScheduleItem item) =>
      <String, dynamic>{
        'id': item.id,
        'date': item.date.toIso8601String(),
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

  Map<String, dynamic> _courseToJson(GradeCourseItem item) =>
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
        'components': item.components
            .map(
              (c) => <String, dynamic>{
                'name': c.name,
                'weight_percent': c.weightPercent,
                'score': c.score,
              },
            )
            .toList(),
      };

  Map<String, dynamic> _ruleToJson(GpaRuleItem item) => <String, dynamic>{
    'min_score': item.minScore,
    'letter': item.letter,
    'scale_4': item.scale4,
    'pass': item.pass,
  };
}
