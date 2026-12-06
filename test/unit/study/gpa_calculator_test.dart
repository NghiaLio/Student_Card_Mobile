import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/features/study/domain/gpa_calculator.dart';

void main() {
  test('BR-STUDY-004 · calculates weighted GPA outside presentation state', () {
    final courses = <GpaCourseScore>[
      (
        id: 'course-a',
        credits: 3,
        score4: 4,
        score10: 9,
        includeInGpa: true,
        passed: true,
      ),
      (
        id: 'course-b',
        credits: 1,
        score4: 2,
        score10: 5,
        includeInGpa: true,
        passed: true,
      ),
    ];

    expect(
      GpaCalculator.computedGpa4(
        courses: courses,
        includeFailed: true,
        weightedByCredits: true,
        priorCredits: 0,
        priorPoints4: 0,
      ),
      3.5,
    );
    expect(
      GpaCalculator.computedGpa4(
        courses: courses,
        includeFailed: true,
        weightedByCredits: false,
        priorCredits: 0,
        priorPoints4: 0,
      ),
      3,
    );
  });
}
