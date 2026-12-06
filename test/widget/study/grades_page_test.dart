import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_grades_data.dart';
import 'package:student_card_mobile/features/study/presentation/pages/grade_detail_page.dart';
import 'package:student_card_mobile/features/study/presentation/pages/grades_page.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

void main() {
  Future<void> pumpGrades(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.grades,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.grades,
          builder: (context, state) => const GradesPage(),
        ),
        GoRoute(
          path: AppRoutes.gradeDetail,
          builder: (context, state) => const GradeDetailPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('GradesPage renders summary, actions and course list', (
    tester,
  ) async {
    await pumpGrades(tester);
    expect(find.text(StudyStrings.gpaTitle), findsOneWidget);
    expect(find.text(StudyStrings.gpaConfigAction), findsOneWidget);
    expect(find.text(StudyGradesData.cumulativeValue), findsOneWidget);
    expect(find.text(StudyGradesData.creditsValue), findsOneWidget);
    expect(find.text(StudyStrings.gpaImportAction), findsOneWidget);
    expect(find.text(StudyStrings.gpaAddSubjectAction), findsOneWidget);
    expect(find.text(StudyGradesData.listTitle), findsOneWidget);
    for (final course in StudyGradesData.courses) {
      expect(find.text(course.name), findsOneWidget);
      expect(find.text(course.letter), findsOneWidget);
    }
  });

  testWidgets('GradesPage toggles course GPA inclusion and recalculates GPA', (
    tester,
  ) async {
    await pumpGrades(tester);
    final excludedCourse = StudyGradesData.courses.last;
    expect(find.text(StudyStrings.gpaExcludeLabel), findsOneWidget);
    expect(find.text('3.68'), findsOneWidget);
    expect(find.text('96 / 132'), findsOneWidget);

    final checkbox = find.byKey(
      ValueKey<String>('${StudyKeys.gpaCourseCheckbox}${excludedCourse.name}'),
    );
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pumpAndSettle();
    expect(find.text(StudyStrings.gpaExcludeLabel), findsNothing);
    expect(find.text(StudyStrings.gpaIncludeLabel), findsNWidgets(3));
    expect(find.text('3.67'), findsOneWidget);
    expect(find.text('97 / 132'), findsOneWidget);
  });

  testWidgets('GradesPage shows AppBadge for each letter grade', (
    tester,
  ) async {
    await pumpGrades(tester);
    expect(
      find.byType(AppBadge),
      findsNWidgets(StudyGradesData.courses.length),
    );
  });

  testWidgets('GradesPage course card tap opens grade detail', (
    tester,
  ) async {
    await pumpGrades(tester);
    final course = StudyGradesData.courses.first;
    await tester.tap(find.text(course.name));
    await tester.pumpAndSettle();
    expect(find.byType(GradeDetailPage), findsOneWidget);
  });
}
