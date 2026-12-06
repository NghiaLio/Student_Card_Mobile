import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/study/analytics/study_keys.dart';
import 'package:student_card_mobile/features/study/data/study_grading_config_data.dart';
import 'package:student_card_mobile/features/study/presentation/pages/gpa_config_page.dart';
import 'package:student_card_mobile/features/study/strings/study_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

void main() {
  Future<void> pumpConfig(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.gpaConfig,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.gpaConfig,
          builder: (context, state) => const GpaConfigPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('GpaConfigPage renders selects, checkbox and rules table', (
    tester,
  ) async {
    await pumpConfig(tester);
    expect(find.text(StudyStrings.gpaConfigTitle), findsOneWidget);
    expect(find.text(StudyStrings.gpaConfigGeneralTitle), findsOneWidget);
    expect(find.byType(AppSelectField), findsNWidgets(5));
    expect(find.byType(Checkbox), findsOneWidget);
    expect(find.text(StudyStrings.gpaConfigRulesTitle), findsOneWidget);
    expect(find.text(StudyStrings.gpaConfigAddLevel), findsOneWidget);
    for (final rule in StudyGradingConfigData.scaleRules) {
      expect(find.text(rule.from), findsWidgets);
      expect(find.text(rule.letter), findsOneWidget);
    }
    expect(
      find.text('Đạt'),
      findsNWidgets(
        StudyGradingConfigData.scaleRules.where((rule) => rule.pass).length,
      ),
    );
    expect(find.text('Rớt'), findsOneWidget);
    expect(find.text(StudyStrings.gpaConfigSave), findsOneWidget);
  });

  testWidgets('GpaConfigPage toggles include-failed checkbox', (
    tester,
  ) async {
    await pumpConfig(tester);
    final checkbox = find.byKey(
      const ValueKey<String>(
        '${StudyKeys.gpaConfigScreen}.include_failed',
      ),
    );
    expect(
      tester.widget<Checkbox>(checkbox).value,
      isTrue,
    );
    await tester.tap(checkbox);
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(checkbox).value, isFalse);
  });
}
