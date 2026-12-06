import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/features/study/data/study_cache_mapper.dart';
import 'package:student_card_mobile/features/study/data/study_grading_config_data.dart';
import 'package:student_card_mobile/features/study/data/study_seed_data.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_component_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_state.dart';

export 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
export 'package:student_card_mobile/features/study/presentation/cubit/grade_component_item.dart';
export 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
export 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';
export 'package:student_card_mobile/features/study/presentation/cubit/semester_gpa_point.dart';
export 'package:student_card_mobile/features/study/presentation/cubit/study_state.dart';

class StudyCubit extends Cubit<StudyState> {
  StudyCubit({AppCacheStorage? cacheStorage})
    : _cacheStorage = cacheStorage ?? InMemoryAppCacheStorage(),
      super(StudyState.initial());

  final AppCacheStorage _cacheStorage;

  Future<void> restoreFromCache() async {
    final json = await _cacheStorage.readJson(StudyCacheMapper.cacheKey);
    if (json == null || isClosed) return;
    emit(StudyCacheMapper.applyFromJson(state, json));
  }

  void _persist() {
    unawaited(
      _cacheStorage.writeJson(
        StudyCacheMapper.cacheKey,
        StudyCacheMapper.toJson(state),
      ),
    );
  }

  Future<void> refresh({bool skipDelay = false}) async {
    emit(state.copyWith(isRefreshing: true));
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
  }

  void updateSchedule(ScheduleItem updated) {
    final items = state.schedules
        .map((item) => item.id == updated.id ? updated : item)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    emit(state.copyWith(schedules: items));
    _persist();
  }

  void deleteSchedule(String id) {
    final items = state.schedules.where((item) => item.id != id).toList();
    emit(state.copyWith(schedules: items));
    _persist();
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

  void selectCourse(String id) {
    emit(state.copyWith(selectedCourseId: id));
  }

  void toggleCourseInGpa(String id, {required bool include}) {
    final updated = state.courses
        .map(
          (c) => c.id == id ? c.copyWith(includeInGpa: include) : c,
        )
        .toList();
    emit(state.copyWith(courses: updated));
    _persist();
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
        GradeComponentItem(
          name: 'Chuyên cần & Bài tập',
          weightPercent: 10,
          score: score10,
        ),
        GradeComponentItem(
          name: 'Giữa kỳ & Thực hành',
          weightPercent: 30,
          score: score10,
        ),
        GradeComponentItem(
          name: 'Thi cuối kỳ',
          weightPercent: 60,
          score: score10,
        ),
      ],
    );
    emit(state.copyWith(courses: <GradeCourseItem>[...state.courses, course]));
    _persist();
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
      nextRules = scalePreset == StudyGradingConfigData.scalePresetOptions[1]
          ? StudySeedData.moetRules
          : StudySeedData.defaultRules;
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
