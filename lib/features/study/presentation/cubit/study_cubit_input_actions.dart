import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_input_validator.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';

/// Form-input actions on [StudyCubit] kept in a separate file to keep
/// `study_cubit.dart` concise.
extension StudyCubitInputActions on StudyCubit {
  String? addGpaRuleFromInput({
    required String minScore,
    required String letter,
    required String scale4,
    required bool pass,
  }) {
    final scoreError = StudyInputValidator.validateGpaScoreInput(minScore);
    if (scoreError != null) return scoreError;
    final cleanLetter = letter.trim().toUpperCase();
    if (cleanLetter.isEmpty) return StudyStrings.gpaRuleLetterError;
    final scaleError = StudyInputValidator.validateGpaScaleInput(scale4);
    if (scaleError != null) return scaleError;

    addGpaRule(
      GpaRuleItem(
        minScore: StudyInputValidator.parseDecimal(minScore)!,
        letter: cleanLetter,
        scale4: StudyInputValidator.parseDecimal(scale4)!,
        pass: pass,
      ),
    );
    return null;
  }

  String? addCourseFromInput({
    required String code,
    required String name,
    required String credits,
    required String score10,
  }) {
    final creditsError = StudyInputValidator.validateCreditsInput(credits);
    if (creditsError != null) return creditsError;
    final scoreError = StudyInputValidator.validateScoreInput(score10);
    if (scoreError != null) return scoreError;

    addCourse(
      code: code,
      name: name,
      credits: int.parse(credits.trim()),
      score10: StudyInputValidator.parseDecimal(score10)!,
    );
    return null;
  }

  GradeCourseItem? updateCourseComponentScore({
    required GradeCourseItem course,
    required int componentIndex,
    required String score,
  }) {
    if (componentIndex < 0 || componentIndex >= course.components.length) {
      return null;
    }
    final parsed = StudyInputValidator.parseDecimal(score);
    if (parsed == null || parsed < 0 || parsed > 10) return null;

    final nextComponents = <GradeComponentItem>[
      for (var i = 0; i < course.components.length; i++)
        i == componentIndex
            ? course.components[i].copyWith(score: parsed)
            : course.components[i],
    ];
    final totalWeight = nextComponents.fold<int>(
      0,
      (s, c) => s + c.weightPercent,
    );
    final rawScore10 = totalWeight == 0
        ? 0.0
        : nextComponents.fold<double>(
              0,
              (s, c) => s + c.score * c.weightPercent,
            ) /
            totalWeight;
    final nextScore10 = double.parse(rawScore10.toStringAsFixed(1));
    final sorted = <GpaRuleItem>[...state.gpaRules]
      ..sort((a, b) => b.minScore.compareTo(a.minScore));
    final rule = sorted.firstWhere(
      (r) => nextScore10 >= r.minScore,
      orElse: () => sorted.last,
    );
    return course.copyWith(
      components: nextComponents,
      score10: nextScore10,
      score4: rule.scale4,
      letter: rule.letter,
    );
  }

  bool saveSchedule({
    required ScheduleItem? existing,
    required DateTime date,
    required String startTime,
    required String endTime,
    required String subjectName,
    required String courseCode,
    required String classGroup,
    required String room,
    required String extraInfo,
    required bool isExam,
    required bool repeatWeekly,
  }) {
    final startMin = StudyInputValidator.parseMinutes(startTime);
    final endMin = StudyInputValidator.parseMinutes(endTime);
    if (startMin == null || endMin == null || endMin <= startMin) {
      return false;
    }
    final item = ScheduleItem(
      id: existing?.id ?? 'sched-${DateTime.now().millisecondsSinceEpoch}',
      date: date,
      startTime: startTime.trim(),
      endTime: endTime.trim(),
      subjectName: subjectName.trim(),
      courseCode: courseCode.trim().toUpperCase(),
      classGroup: classGroup.trim(),
      room: room.trim(),
      extraInfo: extraInfo.trim(),
      isExam: isExam,
      highlight: existing?.highlight ?? false,
      periodBadge: isExam
          ? 'THI'
          : (repeatWeekly ? StudyStrings.slot1Badge : 'LỊCH'),
    );
    if (existing != null) {
      updateSchedule(item);
    } else {
      addSchedule(item);
    }
    return true;
  }
}
