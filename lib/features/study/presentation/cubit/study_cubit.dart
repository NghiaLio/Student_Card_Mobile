import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/features/study/data/repositories/study_repository_impl.dart';
import 'package:student_card_mobile/features/study/domain/entities/ai_import_preview_entity.dart';
import 'package:student_card_mobile/features/study/domain/repositories/study_repository.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_component_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_input_validator.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_state.dart';

export 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
export 'package:student_card_mobile/features/study/presentation/cubit/grade_component_item.dart';
export 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
export 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';
export 'package:student_card_mobile/features/study/presentation/cubit/semester_gpa_point.dart';
export 'package:student_card_mobile/features/study/presentation/cubit/study_cubit_input_actions.dart';
export 'package:student_card_mobile/features/study/presentation/cubit/study_state.dart';

class StudyCubit extends Cubit<StudyState> {
  StudyCubit({StudyRepository? repository})
    : _repository = repository ?? StudyRepositoryImpl(),
      super(StudyState.initial());

  final StudyRepository _repository;

  static String? validateScoreInput(String? v) =>
      StudyInputValidator.validateScoreInput(v);
  static String? validateCreditsInput(String? v) =>
      StudyInputValidator.validateCreditsInput(v);
  static String? validateGpaScoreInput(String? v) =>
      StudyInputValidator.validateGpaScoreInput(v);
  static String? validateGpaScaleInput(String? v) =>
      StudyInputValidator.validateGpaScaleInput(v);

  Future<void> restoreFromCache() async {
    final snapshot = await _repository.readCachedSnapshot();
    if (snapshot == null || isClosed) return;
    emit(state.copyFromSnapshot(snapshot));
  }

  void _persist() {
    unawaited(_repository.saveCachedSnapshot(state.toSnapshot()));
  }

  void clearError() {
    if (state.errorMessage != null) {
      emit(state.copyWith(clearError: true));
    }
  }

  Future<void> refresh({bool skipDelay = false}) async {
    emit(state.copyWith(isRefreshing: true, clearError: true));
    if (!ApiConfig.useMockApi) {
      final schResult = await _repository.getSchedulesAndExams();
      final gradeResult = await _repository.getGrades();
      if (isClosed) return;
      final err =
          (!schResult.isSuccess ? schResult.errorMessage : null) ??
          (!gradeResult.isSuccess ? gradeResult.errorMessage : null);
      emit(
        state.copyWith(
          isRefreshing: false,
          schedules: schResult.isSuccess && schResult.data != null
              ? schResult.data
              : state.schedules,
          courses: gradeResult.isSuccess && gradeResult.data != null
              ? gradeResult.data
              : state.courses,
          errorMessage: err,
        ),
      );
      _persist();
      return;
    }

    if (!skipDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    if (isClosed) return;
    emit(state.copyWith(isRefreshing: false));
  }

  void addSchedule(ScheduleItem item) {
    final items = <ScheduleItem>[...state.schedules, item]
      ..sort((a, b) => a.date.compareTo(b.date));
    emit(state.copyWith(schedules: items));
    _persist();
    if (!ApiConfig.useMockApi) {
      unawaited(_repository.saveSchedule(item, isEdit: false));
    }
  }

  void updateSchedule(ScheduleItem updated) {
    final items = state.schedules
        .map((item) => item.id == updated.id ? updated : item)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    emit(state.copyWith(schedules: items));
    _persist();
    if (!ApiConfig.useMockApi) {
      unawaited(_repository.saveSchedule(updated, isEdit: true));
    }
  }

  void deleteSchedule(String id) {
    final target = state.schedules.where((item) => item.id == id).firstOrNull;
    final items = state.schedules.where((item) => item.id != id).toList();
    emit(state.copyWith(schedules: items));
    _persist();
    if (!ApiConfig.useMockApi && target != null) {
      unawaited(_repository.deleteSchedule(id, isExam: target.isExam));
    }
  }

  void importSchedules(
    List<ScheduleItem> imported, {
    required bool replaceExistingClasses,
  }) {
    final base = replaceExistingClasses
        ? state.schedules.where((s) => s.isExam).toList()
        : <ScheduleItem>[...state.schedules];
    final combined = <ScheduleItem>[...base, ...imported]
      ..sort((a, b) => a.date.compareTo(b.date));
    emit(state.copyWith(schedules: combined));
    _persist();
  }

  int importAiRows(
    Set<int> selectedRows, {
    required bool replaceExistingClasses,
  }) {
    final imported = _repository.buildAiImportSchedules(selectedRows);
    importSchedules(imported, replaceExistingClasses: replaceExistingClasses);
    return imported.length;
  }

  Future<ApiResult<AiImportPreviewEntity>> previewScheduleImport(
    String filePath,
  ) => _repository.previewScheduleImport(filePath);

  Future<ApiResult<int>> commitScheduleImport({
    required String semester,
    required String academicYear,
    required bool replaceExisting,
    required List<Map<String, dynamic>> rows,
  }) async {
    final res = await _repository.commitScheduleImport(
      semester: semester,
      academicYear: academicYear,
      strategy: replaceExisting ? 'replace' : 'append',
      rows: rows,
    );
    if (res.isSuccess) {
      await refresh(skipDelay: true);
    }
    return res;
  }

  void selectCourse(String id) {
    emit(state.copyWith(selectedCourseId: id));
  }

  void toggleCourseInGpa(String id, {required bool include}) {
    final updated = state.courses
        .map((c) => c.id == id ? c.copyWith(includeInGpa: include) : c)
        .toList();
    emit(state.copyWith(courses: updated));
    _persist();
    if (!ApiConfig.useMockApi) {
      final target = updated.where((c) => c.id == id).firstOrNull;
      if (target != null) {
        unawaited(_repository.updateCourse(target));
      }
    }
  }

  void addCourse({
    required String code,
    required String name,
    required int credits,
    required double score10,
  }) {
    final rule = _resolveRule(score10);
    final course = GradeCourseItem(
      id: 'course-${DateTime.now().millisecondsSinceEpoch}',
      code: code.trim().toUpperCase(),
      name: name.trim(),
      credits: credits,
      score10: score10,
      score4: rule.scale4,
      letter: rule.letter,
      includeInGpa: true,
      source: 'Nhập thủ công',
      components: <GradeComponentItem>[
        GradeComponentItem(name: 'Chuyên cần & Bài tập', weightPercent: 10, score: score10),
        GradeComponentItem(name: 'Giữa kỳ & Thực hành', weightPercent: 30, score: score10),
        GradeComponentItem(name: 'Thi cuối kỳ', weightPercent: 60, score: score10),
      ],
    );
    emit(state.copyWith(courses: <GradeCourseItem>[...state.courses, course]));
    _persist();
    if (!ApiConfig.useMockApi) {
      unawaited(_repository.addCourse(course));
    }
  }

  void updateCourseDetail({
    required String id,
    required bool includeInGpa,
    required List<GradeComponentItem> components,
  }) {
    final totalWeight = components.fold<int>(0, (s, c) => s + c.weightPercent);
    final rawScore10 = totalWeight == 0
        ? 0.0
        : components.fold<double>(
              0,
              (s, c) => s + c.score * c.weightPercent,
            ) /
            totalWeight;
    final score10 = double.parse(rawScore10.toStringAsFixed(1));
    final rule = _resolveRule(score10);
    final updated = state.courses
        .map(
          (c) => c.id == id
              ? c.copyWith(
                  includeInGpa: includeInGpa,
                  components: components,
                  score10: score10,
                  score4: rule.scale4,
                  letter: rule.letter,
                )
              : c,
        )
        .toList();
    emit(state.copyWith(courses: updated));
    _persist();
    if (!ApiConfig.useMockApi) {
      final target = updated.where((c) => c.id == id).firstOrNull;
      if (target != null) {
        unawaited(_repository.updateCourse(target));
      }
    }
  }

  void deleteCourse(String id) {
    final updated = state.courses.where((c) => c.id != id).toList();
    emit(
      state.copyWith(
        courses: updated,
        selectedCourseId: updated.isNotEmpty ? updated.first.id : '',
      ),
    );
    _persist();
    if (!ApiConfig.useMockApi) {
      unawaited(_repository.deleteCourse(id));
    }
  }

  void updateGpaConfig({
    String? scalePreset,
    String? scale,
    String? weight,
    String? retake,
    String? rounding,
    bool? includeFailed,
  }) {
    var nextRules = state.gpaRules;
    if (scalePreset != null && scalePreset != state.scalePreset) {
      nextRules = _repository.rulesForPreset(scalePreset);
    }
    emit(
      state.copyWith(
        scalePreset: scalePreset,
        scale: scale,
        weight: weight,
        retake: retake,
        rounding: rounding,
        includeFailed: includeFailed,
        gpaRules: nextRules,
      ),
    );
    _persist();
    if (!ApiConfig.useMockApi) {
      final s = state;
      unawaited(
        _repository.saveGradingConfig(
          scalePreset: s.scalePreset,
          scale: s.scale,
          weight: s.weight,
          retake: s.retake,
          rounding: s.rounding,
          includeFailed: s.includeFailed,
          rules: s.gpaRules,
        ),
      );
    }
  }

  void addGpaRule(GpaRuleItem rule) {
    final next = <GpaRuleItem>[...state.gpaRules, rule]
      ..sort((a, b) => b.minScore.compareTo(a.minScore));
    emit(state.copyWith(gpaRules: next));
    _persist();
  }

  void removeGpaRule(int index) {
    if (state.gpaRules.length <= 1) return;
    final next = <GpaRuleItem>[...state.gpaRules]..removeAt(index);
    emit(state.copyWith(gpaRules: next));
    _persist();
  }

  GpaRuleItem _resolveRule(double score10) {
    final sorted = <GpaRuleItem>[...state.gpaRules]
      ..sort((a, b) => b.minScore.compareTo(a.minScore));
    for (final rule in sorted) {
      if (score10 >= rule.minScore) return rule;
    }
    return sorted.last;
  }
}
