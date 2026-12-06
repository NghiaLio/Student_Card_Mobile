import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/study/presentation/pages/study_page.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/shared/components/components.dart';

void main() {
  Future<void> pumpStudy(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const StudyPage()),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('StudyPage renders import bar and schedule tab by default', (
    tester,
  ) async {
    await pumpStudy(tester);
    expect(find.text(StudyStrings.headerTitle), findsOneWidget);
    expect(find.text(StudyStrings.importTitle), findsOneWidget);
    expect(find.text(StudyStrings.aiImport), findsOneWidget);
    expect(find.text(StudyStrings.day1Title), findsOneWidget);
    expect(find.text(StudyStrings.slot1Title), findsOneWidget);
    expect(find.text(StudyStrings.slot1Badge), findsOneWidget);
    expect(find.text(StudyStrings.day2Title), findsOneWidget);
    expect(find.text(StudyStrings.slot3Title), findsOneWidget);
    expect(find.text(StudyStrings.slot1Badge), findsOneWidget);
    expect(find.text(StudyStrings.exam1Badge), findsNothing);
    expect(find.text(StudyStrings.exam2Trailing), findsNothing);
  });

  testWidgets('StudyPage switches to exams tab', (tester) async {
    await pumpStudy(tester);
    await tester.tap(find.text(StudyStrings.tabExams));
    await tester.pumpAndSettle();
    expect(find.text(StudyStrings.exam1Badge), findsOneWidget);
    expect(find.text(StudyStrings.exam2Trailing), findsOneWidget);
    expect(find.text(StudyStrings.slot1Badge), findsNothing);
  });

  testWidgets('StudyPage switches to calendar view and selects days', (
    tester,
  ) async {
    await pumpStudy(tester);
    await tester.tap(find.text(StudyStrings.viewCalendar));
    await tester.pumpAndSettle();
    expect(find.text(StudyStrings.calendarMonthTitle), findsOneWidget);
    expect(find.text(StudyStrings.day5Title), findsOneWidget);
    expect(find.text(StudyStrings.slot1Title), findsOneWidget);

    await tester.tap(find.text('12'));
    await tester.pumpAndSettle();
    expect(find.text(StudyStrings.day12Title), findsOneWidget);
    expect(find.text(StudyStrings.day12ExamTitle), findsOneWidget);

    await tester.tap(find.text('8'));
    await tester.pumpAndSettle();
    expect(find.text(StudyStrings.emptyAgenda), findsOneWidget);
    expect(find.text(StudyStrings.emptyCount), findsOneWidget);

    await tester.tap(find.byTooltip(StudyStrings.nextMonthTooltip));
    await tester.pumpAndSettle();
    expect(find.text('Tháng 1, 2027'), findsOneWidget);
  });

  testWidgets('StudyPage shows bottom navigation', (tester) async {
    await pumpStudy(tester);
    expect(find.byType(AppBottomNav), findsOneWidget);
  });
}
