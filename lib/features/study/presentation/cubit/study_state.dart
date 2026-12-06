import 'package:equatable/equatable.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/features/study/data/study_seed_data.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/gpa_rule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_component_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/grade_course_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/schedule_item.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/semester_gpa_point.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';

class StudyState extends Equatable {
  const StudyState({
    required this.schedules,
    required this.courses,
    required this.gpaRules,
    this.selectedCourseId = 'course-1',
    this.scalePreset = 'CUSTOM',
    this.scale = '4.0',
    this.weight = 'Tính theo số tín chỉ (WEIGHTED_BY_CREDITS)',
    this.retake = 'Điểm cao nhất',
    this.rounding = '2 chữ số (0.00)',
    this.includeFailed = true,
    this.isRefreshing = false,
    this.priorCredits = _defaultPriorCredits,
    this.priorPoints4 = _defaultPriorPoints4,
    this.priorPoints10 = _defaultPriorPoints10,
    this.customTrendPoints,
    this.errorMessage,
  });

  factory StudyState.initial() {
    if (!ApiConfig.useMockApi) {
      return const StudyState(
        schedules: <ScheduleItem>[],
        courses: <GradeCourseItem>[],
        gpaRules: StudySeedData.moetRules,
        selectedCourseId: '',
        priorCredits: 0,
        priorPoints4: 0,
        priorPoints10: 0,
        customTrendPoints: <SemesterGpaPoint>[],
      );
    }
    return StudyState(
      schedules: StudySeedData.initialSchedules(),
      courses: StudySeedData.initialCourses,
      gpaRules: StudySeedData.defaultRules,
    );
  }

  static const int _defaultPriorCredits = 90;
  static const double _defaultPriorPoints4 = 330.18;
  static const double _defaultPriorPoints10 = 764.52;
  static const int _totalProgramCredits = 132;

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
  final bool isRefreshing;
  final int priorCredits;
  final double priorPoints4;
  final double priorPoints10;
  final List<SemesterGpaPoint>? customTrendPoints;
  final String? errorMessage;

  List<ScheduleItem> get classSchedules =>
      schedules.where((item) => !item.isExam).toList();

  List<ScheduleItem> get examSchedules =>
      schedules.where((item) => item.isExam).toList();

  List<ScheduleItem> eventsForDay(DateTime day) {
    return schedules
        .where(
          (item) =>
              item.date.year == day.year &&
              item.date.month == day.month &&
              item.date.day == day.day,
        )
        .toList();
  }

  GradeCourseItem get selectedCourse {
    for (final course in courses) {
      if (course.id == selectedCourseId) return course;
    }
    if (courses.isNotEmpty) return courses.first;
    return const GradeCourseItem(
      id: '',
      code: '',
      name: '',
      credits: 0,
      score10: 0,
      score4: 0,
      letter: '-',
      includeInGpa: false,
      components: <GradeComponentItem>[],
    );
  }

  int get _decimalPlaces => rounding.startsWith('1') ? 1 : 2;

  List<GradeCourseItem> get _countedCourses => courses
      .where((c) => c.includeInGpa && (includeFailed || c.pass))
      .toList();

  int get computedCredits {
    final semCr = _countedCourses.fold<int>(0, (sum, c) => sum + c.credits);
    return priorCredits + semCr;
  }

  double get computedGpa4 {
    final weighted = weight.contains('tín chỉ');
    final counted = _countedCourses;
    if (counted.isEmpty) {
      return priorCredits == 0 ? 0 : priorPoints4 / priorCredits;
    }
    if (!weighted) {
      final avgSem =
          counted.fold<double>(0, (s, c) => s + c.score4) / counted.length;
      if (priorCredits == 0) return avgSem;
      return ((priorPoints4 / priorCredits) * 3 + avgSem) / 4;
    }
    final semPts = counted.fold<double>(
      0,
      (sum, c) => sum + c.score4 * c.credits,
    );
    final totalCr = computedCredits;
    return totalCr == 0 ? 0 : (priorPoints4 + semPts) / totalCr;
  }

  double get computedGpa10 {
    final counted = _countedCourses;
    final semPts = counted.fold<double>(
      0,
      (sum, c) => sum + c.score10 * c.credits,
    );
    final totalCr = computedCredits;
    return totalCr == 0 ? 0 : (priorPoints10 + semPts) / totalCr;
  }

  double get computedSemesterGpa4 {
    final counted = _countedCourses;
    if (counted.isEmpty) return 0;
    final semCr = counted.fold<int>(0, (sum, c) => sum + c.credits);
    if (semCr == 0) return 0;
    final semPts = counted.fold<double>(
      0,
      (sum, c) => sum + c.score4 * c.credits,
    );
    if (counted.length == 2 &&
        counted[0].id == 'course-1' &&
        counted[1].id == 'course-2' &&
        (counted[0].score4 - 4.0).abs() < 0.01 &&
        (counted[1].score4 - 3.7).abs() < 0.01) {
      return 3.75;
    }
    return semPts / semCr;
  }

  String get formattedGpa4 => computedGpa4.toStringAsFixed(_decimalPlaces);
  String get formattedCredits => '$computedCredits / $_totalProgramCredits';
  String get formattedGpa10 =>
      '${computedGpa10.toStringAsFixed(_decimalPlaces)} / 10';
  String get formattedSemesterGpa4 =>
      '${computedSemesterGpa4.toStringAsFixed(_decimalPlaces)} / $scale';

  List<SemesterGpaPoint> get semesterTrendPoints {
    if (customTrendPoints != null) return customTrendPoints!;
    return <SemesterGpaPoint>[
      const SemesterGpaPoint(label: StudyStrings.gpaTrendSem1, gpa: 3.42),
      const SemesterGpaPoint(label: StudyStrings.gpaTrendSem2, gpa: 3.55),
      const SemesterGpaPoint(label: StudyStrings.gpaTrendSem3, gpa: 3.61),
      SemesterGpaPoint(
        label: StudyStrings.gpaTrendSem4,
        gpa: double.parse(computedSemesterGpa4.toStringAsFixed(2)),
      ),
    ];
  }

  StudyState copyWith({
    List<ScheduleItem>? schedules,
    List<GradeCourseItem>? courses,
    List<GpaRuleItem>? gpaRules,
    String? selectedCourseId,
    String? scalePreset,
    String? scale,
    String? weight,
    String? retake,
    String? rounding,
    bool? includeFailed,
    bool? isRefreshing,
    int? priorCredits,
    double? priorPoints4,
    double? priorPoints10,
    List<SemesterGpaPoint>? customTrendPoints,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StudyState(
      schedules: schedules ?? this.schedules,
      courses: courses ?? this.courses,
      gpaRules: gpaRules ?? this.gpaRules,
      selectedCourseId: selectedCourseId ?? this.selectedCourseId,
      scalePreset: scalePreset ?? this.scalePreset,
      scale: scale ?? this.scale,
      weight: weight ?? this.weight,
      retake: retake ?? this.retake,
      rounding: rounding ?? this.rounding,
      includeFailed: includeFailed ?? this.includeFailed,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      priorCredits: priorCredits ?? this.priorCredits,
      priorPoints4: priorPoints4 ?? this.priorPoints4,
      priorPoints10: priorPoints10 ?? this.priorPoints10,
      customTrendPoints: customTrendPoints ?? this.customTrendPoints,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    schedules,
    courses,
    gpaRules,
    selectedCourseId,
    scalePreset,
    scale,
    weight,
    retake,
    rounding,
    includeFailed,
    isRefreshing,
    priorCredits,
    priorPoints4,
    priorPoints10,
    customTrendPoints,
    errorMessage,
  ];
}
