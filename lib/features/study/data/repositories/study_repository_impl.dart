import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/error/api_exception.dart';
import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/features/study/data/datasources/local/study_local_datasource.dart';
import 'package:student_card_mobile/features/study/data/datasources/remote/study_remote_datasource.dart';
import 'package:student_card_mobile/features/study/data/study_ai_import_data.dart';
import 'package:student_card_mobile/features/study/data/study_grading_config_data.dart';
import 'package:student_card_mobile/features/study/data/study_seed_data.dart';
import 'package:student_card_mobile/features/study/domain/entities/ai_import_preview_entity.dart';
import 'package:student_card_mobile/features/study/domain/entities/study_snapshot_entity.dart';
import 'package:student_card_mobile/features/study/domain/repositories/study_repository.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';

class StudyRepositoryImpl implements StudyRepository {
  StudyRepositoryImpl({
    StudyRemoteDataSource? remoteDataSource,
    StudyLocalDataSource? localDataSource,
  }) : _remote = remoteDataSource,
       _local = localDataSource ?? StudyLocalDataSource();

  final StudyRemoteDataSource? _remote;
  final StudyLocalDataSource _local;

  @override
  Future<StudySnapshotEntity?> readCachedSnapshot() =>
      _local.readCachedSnapshot();

  @override
  Future<void> saveCachedSnapshot(StudySnapshotEntity snapshot) =>
      _local.saveCachedSnapshot(snapshot);

  @override
  List<GpaRuleItem> rulesForPreset(String preset) {
    return preset == StudyGradingConfigData.scalePresetOptions[1]
        ? StudySeedData.moetRules
        : StudySeedData.defaultRules;
  }

  @override
  Future<ApiResult<List<ScheduleItem>>> getSchedulesAndExams() async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<List<ScheduleItem>>.success(
          await _remote.getSchedulesAndExams(),
        );
      } on ApiException catch (e) {
        return ApiResult<List<ScheduleItem>>.failure(e.message, code: e.code);
      }
    }
    return const ApiResult<List<ScheduleItem>>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<ApiResult<ScheduleItem>> saveSchedule(
    ScheduleItem item, {
    required bool isEdit,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<ScheduleItem>.success(
          await _remote.saveSchedule(item, isEdit: isEdit),
        );
      } on ApiException catch (e) {
        return ApiResult<ScheduleItem>.failure(e.message, code: e.code);
      }
    }
    return ApiResult<ScheduleItem>.success(item);
  }

  @override
  Future<ApiResult<void>> deleteSchedule(
    String id, {
    required bool isExam,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        await _remote.deleteSchedule(id, isExam: isExam);
        return const ApiResult<void>.success(null);
      } on ApiException catch (e) {
        return ApiResult<void>.failure(e.message, code: e.code);
      }
    }
    return const ApiResult<void>.success(null);
  }

  @override
  Future<ApiResult<List<GradeCourseItem>>> getGrades() async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<List<GradeCourseItem>>.success(
          await _remote.getGrades(),
        );
      } on ApiException catch (e) {
        return ApiResult<List<GradeCourseItem>>.failure(
          e.message,
          code: e.code,
        );
      }
    }
    return const ApiResult<List<GradeCourseItem>>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<ApiResult<GradeCourseItem>> addCourse(GradeCourseItem course) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<GradeCourseItem>.success(
          await _remote.addCourse(course),
        );
      } on ApiException catch (e) {
        return ApiResult<GradeCourseItem>.failure(e.message, code: e.code);
      }
    }
    return ApiResult<GradeCourseItem>.success(course);
  }

  @override
  Future<ApiResult<GradeCourseItem>> updateCourse(
    GradeCourseItem course,
  ) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<GradeCourseItem>.success(
          await _remote.updateCourse(course),
        );
      } on ApiException catch (e) {
        return ApiResult<GradeCourseItem>.failure(e.message, code: e.code);
      }
    }
    return ApiResult<GradeCourseItem>.success(course);
  }

  @override
  Future<ApiResult<void>> deleteCourse(String courseId) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        await _remote.deleteCourse(courseId);
        return const ApiResult<void>.success(null);
      } on ApiException catch (e) {
        return ApiResult<void>.failure(e.message, code: e.code);
      }
    }
    return const ApiResult<void>.success(null);
  }

  @override
  Future<ApiResult<void>> saveGradingConfig({
    required String scalePreset,
    required String scale,
    required String weight,
    required String retake,
    required String rounding,
    required bool includeFailed,
    required List<GpaRuleItem> rules,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        await _remote.saveGradingConfig(
          scalePreset: scalePreset,
          scale: scale,
          weight: weight,
          retake: retake,
          rounding: rounding,
          includeFailed: includeFailed,
          rules: rules,
        );
        return const ApiResult<void>.success(null);
      } on ApiException catch (e) {
        return ApiResult<void>.failure(e.message, code: e.code);
      }
    }
    return const ApiResult<void>.success(null);
  }

  @override
  List<ScheduleItem> buildAiImportSchedules(Set<int> selectedRows) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return <ScheduleItem>[
      for (final index in selectedRows)
        ScheduleItem(
          id: 'ai-$index-$now',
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

  @override
  Future<ApiResult<AiImportPreviewEntity>> previewScheduleImport(
    String filePath,
  ) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        return ApiResult<AiImportPreviewEntity>.success(
          await _remote.previewScheduleImport(filePath),
        );
      } on ApiException catch (e) {
        return ApiResult<AiImportPreviewEntity>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return const ApiResult<AiImportPreviewEntity>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<ApiResult<int>> commitScheduleImport({
    required String semester,
    required String academicYear,
    required String strategy,
    required List<Map<String, dynamic>> rows,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        final res = await _remote.commitScheduleImport(
          semester: semester,
          academicYear: academicYear,
          strategy: strategy,
          rows: rows,
        );
        final inserted = (res['inserted'] as num?)?.toInt() ?? 0;
        final updated = (res['updated'] as num?)?.toInt() ?? 0;
        return ApiResult<int>.success(inserted + updated);
      } on ApiException catch (e) {
        return ApiResult<int>.failure(
          e.message,
          code: e.code,
          statusCode: e.statusCode,
        );
      }
    }
    return ApiResult<int>.success(rows.length);
  }
}
