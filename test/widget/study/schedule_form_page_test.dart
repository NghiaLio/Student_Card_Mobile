import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/presentation/pages/schedule_form_page.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

void main() {
  Future<void> pumpForm(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.scheduleForm,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.scheduleForm,
          builder: (context, state) => const ScheduleFormPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('ScheduleFormPage renders banner, type tabs and class form', (
    tester,
  ) async {
    await pumpForm(tester);
    expect(find.text(StudyStrings.scheduleFormTitle), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormAiBannerTitle), findsOneWidget);
    expect(
      find.text(StudyStrings.scheduleFormAiBannerSubtitle),
      findsOneWidget,
    );
    expect(find.text(StudyStrings.scheduleFormTypeClass), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormTypeExam), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormSubjectLabel), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormSubjectValue), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormCodeValue), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormGroupValue), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormDateClassLabel), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormStartValue), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormEndValue), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormRoomClassLabel), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormLecturerLabel), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormRepeatTitle), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormCancel), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormSave), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>(StudyKeys.scheduleFormRepeatCheckbox)),
      findsOneWidget,
    );
  });

  testWidgets('ScheduleFormPage switches to exam type labels', (tester) async {
    await pumpForm(tester);
    await tester.tap(find.text(StudyStrings.scheduleFormTypeExam));
    await tester.pumpAndSettle();
    expect(find.text(StudyStrings.scheduleFormDateExamLabel), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormRoomExamLabel), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormSeatLabel), findsOneWidget);
    expect(find.text(StudyStrings.scheduleFormSeatValue), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>(StudyKeys.scheduleFormRepeatCheckbox)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
