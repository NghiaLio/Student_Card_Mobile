import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/features/study/domain/entities/ai_import_preview_entity.dart';
import 'package:student_card_mobile/features/study/domain/entities/study_snapshot_entity.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';

/// Contract for schedules, exams, AI import, grades, and GPA configuration.
abstract class StudyRepository {
  /// Restores the last cached study snapshot from local storage.
  Future<StudySnapshotEntity?> readCachedSnapshot();

  /// Persists [snapshot] into local cache.
  Future<void> saveCachedSnapshot(StudySnapshotEntity snapshot);

  /// Fetches both class schedules and exams for the current student.
  Future<ApiResult<List<ScheduleItem>>> getSchedulesAndExams();

  /// Creates or updates a class schedule or exam item.
  Future<ApiResult<ScheduleItem>> saveSchedule(
    ScheduleItem item, {
    required bool isEdit,
  });

  /// Deletes a class schedule or exam by [id].
  Future<ApiResult<void>> deleteSchedule(String id, {required bool isExam});

  /// Fetches all grade courses for the current student.
  Future<ApiResult<List<GradeCourseItem>>> getGrades();

  /// Creates a new grade course.
  Future<ApiResult<GradeCourseItem>> addCourse(GradeCourseItem course);

  /// Updates an existing grade course.
  Future<ApiResult<GradeCourseItem>> updateCourse(GradeCourseItem course);

  /// Deletes a grade course by [courseId].
  Future<ApiResult<void>> deleteCourse(String courseId);

  /// Updates grading configuration and GPA conversion rules.
  Future<ApiResult<void>> saveGradingConfig({
    required String scalePreset,
    required String scale,
    required String weight,
    required String retake,
    required String rounding,
    required bool includeFailed,
    required List<GpaRuleItem> rules,
  });

  /// Returns default GPA rules for the selected [preset].
  List<GpaRuleItem> rulesForPreset(String preset);

  /// Builds schedule items from the selected AI-import preview [selectedRows].
  List<ScheduleItem> buildAiImportSchedules(Set<int> selectedRows);

  /// Uploads a schedule file for standard/AI extraction preview.
  Future<ApiResult<AiImportPreviewEntity>> previewScheduleImport(
    String filePath,
  );

  /// Commits selected extracted schedule [rows] to the backend.
  Future<ApiResult<int>> commitScheduleImport({
    required String semester,
    required String academicYear,
    required String strategy,
    required List<Map<String, dynamic>> rows,
  });
}
