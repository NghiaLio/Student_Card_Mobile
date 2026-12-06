import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_ai_import_data.dart';
import 'package:student_card_mobile/features/study/presentation/pages/ai_import_page.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

void main() {
  Future<void> pumpAiImport(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.aiImport,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.aiImport,
          builder: (context, state) => const AiImportPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('AiImportPage renders summary, preview rows and footer', (
    tester,
  ) async {
    await pumpAiImport(tester);
    expect(find.text(StudyStrings.aiImportTitle), findsOneWidget);
    expect(find.text(StudyStrings.aiImportSubtitle), findsOneWidget);
    expect(find.text(StudyAiImportData.fileName), findsOneWidget);
    expect(find.text(StudyAiImportData.quotaNote), findsOneWidget);
    expect(
      find.text(StudyAiImportData.semesterValue),
      findsOneWidget,
    );
    expect(find.text(StudyAiImportData.modeValue), findsOneWidget);
    expect(find.text(StudyAiImportData.previewTitle), findsOneWidget);
    expect(find.text(StudyAiImportData.validBadge), findsOneWidget);
    expect(find.text(StudyStrings.aiImportCancel), findsOneWidget);
    expect(find.text(StudyStrings.aiImportConfirm), findsOneWidget);
    expect(find.byType(AppBadge), findsOneWidget);
    for (final record in StudyAiImportData.rows) {
      expect(find.text(record.name), findsOneWidget);
      expect(find.text(record.meta), findsOneWidget);
    }
    expect(find.text(StudyAiImportData.newBadge), findsNWidgets(3));
  });

  testWidgets('AiImportPage toggles row checkboxes', (tester) async {
    await pumpAiImport(tester);
    final checkboxes = find.byType(Checkbox);
    expect(checkboxes, findsNWidgets(StudyAiImportData.rows.length));
    for (final checkbox in checkboxes.evaluate()) {
      expect((checkbox.widget as Checkbox).value, isTrue);
    }
    final firstKey = find.byKey(
      const ValueKey<String>(
        '${StudyKeys.aiImportRowCheckbox}0',
      ),
    );
    await tester.tap(firstKey);
    await tester.pumpAndSettle();
    expect((tester.widget(firstKey) as Checkbox).value, isFalse);
    await tester.tap(firstKey);
    await tester.pumpAndSettle();
    expect((tester.widget(firstKey) as Checkbox).value, isTrue);
    expect(tester.takeException(), isNull);
  });
}
