import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/error/api_exception.dart';
import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/features/study/data/datasources/remote/study_remote_datasource.dart';
import 'package:student_card_mobile/features/study/domain/repositories/study_repository.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';

class StudyRepositoryImpl implements StudyRepository {
  const StudyRepositoryImpl({StudyRemoteDataSource? remoteDataSource})
    : _remote = remoteDataSource;

  final StudyRemoteDataSource? _remote;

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
}
