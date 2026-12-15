import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/api_endpoints.dart';
import 'package:student_card_mobile/features/study/domain/entities/ai_import_preview_entity.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';

class StudyRemoteDataSource {
  const StudyRemoteDataSource({
    required ApiClient apiClient,
    required ApiEndpoints endpoints,
  }) : _apiClient = apiClient,
       _endpoints = endpoints;

  final ApiClient _apiClient;
  final ApiEndpoints _endpoints;

  Future<List<ScheduleItem>> getSchedulesAndExams() async {
    final results = await Future.wait(<Future<List<dynamic>>>[
      _apiClient.getList(_endpoints.schedules),
      _apiClient.getList(_endpoints.exams),
    ]);
    final classes = results[0]
        .whereType<Map<dynamic, dynamic>>()
        .map((e) => ScheduleItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final exams = results[1]
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (e) => ScheduleItem.fromJson(<String, dynamic>{
            ...Map<String, dynamic>.from(e),
            'is_exam': true,
          }),
        )
        .toList();
    return <ScheduleItem>[...classes, ...exams]
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<ScheduleItem> saveSchedule(
    ScheduleItem item, {
    required bool isEdit,
  }) async {
    final dateIso = item.date.toIso8601String().split('T').first;
    final payload = item.isExam
        ? <String, dynamic>{
            'course_code': item.courseCode,
            'course_name': item.subjectName,
            'exam_date': dateIso,
            'start_time': item.startTime,
            'duration_min': _durationMinutes(item.startTime, item.endTime),
            'room': item.room,
            'seat_number': item.extraInfo,
            'note': item.extraInfo,
          }
        : <String, dynamic>{
            'course_code': item.courseCode,
            'course_name': item.subjectName,
            'day_of_week': item.date.weekday,
            'start_time': item.startTime,
            'end_time': item.endTime,
            'room': item.room,
            'lecturer': item.extraInfo,
            'start_date': dateIso,
            'end_date': dateIso,
            'note': item.extraInfo,
          };
    final path = isEdit
        ? (item.isExam
              ? _endpoints.examById(item.id)
              : _endpoints.scheduleById(item.id))
        : (item.isExam ? _endpoints.exams : _endpoints.schedules);
    final res = isEdit
        ? await _apiClient.putMap(path, data: payload)
        : await _apiClient.postMap(path, data: payload);
    return res.isEmpty ? item : ScheduleItem.fromJson(res);
  }

  static int _durationMinutes(String startTime, String endTime) {
    int? toMin(String hhmm) {
      final p = hhmm.split(':');
      if (p.length != 2) return null;
      final h = int.tryParse(p[0]);
      final m = int.tryParse(p[1]);
      return (h == null || m == null) ? null : h * 60 + m;
    }

    final s = toMin(startTime);
    final e = toMin(endTime);
    if (s == null || e == null || e <= s) return 90;
    return e - s;
  }

  Future<void> deleteSchedule(String id, {required bool isExam}) async {
    final path = isExam ? _endpoints.examById(id) : _endpoints.scheduleById(id);
    await _apiClient.deleteMap(path);
  }

  Future<List<GradeCourseItem>> getGrades() async {
    final list = await _apiClient.getList(_endpoints.grades);
    return list
        .whereType<Map<dynamic, dynamic>>()
        .map((e) => GradeCourseItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<GradeCourseItem> addCourse(GradeCourseItem course) async {
    final res = await _apiClient.postMap(
      _endpoints.grades,
      data: <String, dynamic>{
        'course_code': course.code,
        'course_name': course.name,
        'credits': course.credits,
        'score': course.score10,
        'exclude_from_gpa': !course.includeInGpa,
      },
    );
    return res.isEmpty ? course : GradeCourseItem.fromJson(res);
  }

  Future<GradeCourseItem> updateCourse(GradeCourseItem course) async {
    final res = await _apiClient.putMap(
      _endpoints.gradeById(course.id),
      data: <String, dynamic>{
        'exclude_from_gpa': !course.includeInGpa,
        'score': course.score10,
        'components': course.components
            .map(
              (c) => <String, dynamic>{
                'name': c.name,
                'weight_percent': c.weightPercent,
                'score': c.score,
              },
            )
            .toList(),
      },
    );
    return res.isEmpty ? course : GradeCourseItem.fromJson(res);
  }

  Future<void> deleteCourse(String courseId) async {
    await _apiClient.deleteMap(_endpoints.gradeById(courseId));
  }

  Future<void> saveGradingConfig({
    required String scalePreset,
    required String scale,
    required String weight,
    required String retake,
    required String rounding,
    required bool includeFailed,
    required List<GpaRuleItem> rules,
  }) async {
    await _apiClient.putMap(
      _endpoints.gradingConfig,
      data: <String, dynamic>{
        'preset_name': scalePreset,
        'gpa_scale': scale,
        'weighting_mode': weight,
        'failed_policy': includeFailed ? 'INCLUDE_FAILED' : 'EXCLUDE_FAILED',
        'retake_policy': retake,
        'rounding_decimals': int.tryParse(rounding.replaceAll(RegExp('[^0-9]'), '')) ?? 2,
        'scale_rules': rules
            .map(
              (r) => <String, dynamic>{
                'min_score': r.minScore,
                'letter': r.letter,
                'gpa_point': r.scale4,
                'is_passing': r.pass,
              },
            )
            .toList(),
      },
    );
  }

  Future<AiImportPreviewEntity> previewScheduleImport(String filePath) async {
    final res = await _apiClient.postMultipart(
      _endpoints.studyImport('schedules'),
      filePath: filePath,
    );
    return AiImportPreviewEntity.fromSchedulePreviewJson(res);
  }

  Future<Map<String, dynamic>> commitScheduleImport({
    required String semester,
    required String academicYear,
    required String strategy,
    required List<Map<String, dynamic>> rows,
  }) {
    return _apiClient.postMap(
      _endpoints.studyImportCommit('schedules'),
      data: <String, dynamic>{
        'semester': semester,
        'academic_year': academicYear,
        'strategy': strategy,
        'rows': rows,
      },
    );
  }
}
