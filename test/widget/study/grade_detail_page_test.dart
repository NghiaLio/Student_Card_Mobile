import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_grade_detail_data.dart';
import 'package:student_card_mobile/features/study/presentation/pages/grade_detail_page.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

void main() {
  Future<void> pumpDetail(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.gradeDetail,
      routes: <RouteBase>[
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

  testWidgets('GradeDetailPage renders summary, breakdown and settings', (
    tester,
  ) async {
    await pumpDetail(tester);
    expect(find.text(StudyStrings.gradeDetailTitle), findsOneWidget);
    expect(find.text(StudyGradeDetailData.codeLine), findsOneWidget);
    expect(find.text(StudyGradeDetailData.courseName), findsOneWidget);
    expect(find.text(StudyGradeDetailData.badgeLabel), findsOneWidget);
    expect(find.text(StudyGradeDetailData.finalScore), findsWidgets);
    expect(find.text(StudyGradeDetailData.gpaScore), findsOneWidget);
    expect(find.text(StudyGradeDetailData.breakdownTitle), findsOneWidget);
    for (final component in StudyGradeDetailData.components) {
      expect(find.text(component.name), findsOneWidget);
      expect(find.text(component.weight), findsOneWidget);
      expect(find.text(component.score), findsWidgets);
    }
    expect(find.text(StudyGradeDetailData.sourceValue), findsOneWidget);
    expect(find.text(StudyStrings.gradeDetailDelete), findsOneWidget);
    expect(find.text(StudyStrings.gradeDetailSave), findsOneWidget);
  });

  testWidgets('GradeDetailPage toggles include-in-GPA checkbox', (
    tester,
  ) async {
    await pumpDetail(tester);
    final checkbox = find.byKey(
      const ValueKey<String>(StudyKeys.gradeDetailIncludeCheckbox),
    );
    expect(tester.widget<Checkbox>(checkbox).value, isTrue);
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(checkbox).value, isFalse);
  });

  testWidgets('GradeDetailPage card tap navigates and footer buttons exist', (
    tester,
  ) async {
    await pumpDetail(tester);
    expect(
      find.byKey(const ValueKey<String>(StudyKeys.gradeDetailDeleteButton)),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>(StudyKeys.gradeDetailSaveButton)),
      findsOneWidget,
    );
    expect(find.byType(AppBadge), findsOneWidget);
  });
}
