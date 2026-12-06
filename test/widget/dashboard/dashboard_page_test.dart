import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:student_card_mobile/features/dashboard/analytics/dashboard_keys.dart';
import 'package:student_card_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:student_card_mobile/features/dashboard/strings/dashboard_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

void main() {
  Future<void> pumpDashboard(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const DashboardPage()),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('DashboardPage renders wallet summary', (tester) async {
    await pumpDashboard(tester);
    expect(find.text(DashboardStrings.headerName), findsOneWidget);
    expect(find.text(DashboardStrings.headerStudentId), findsOneWidget);
    expect(find.text(DashboardStrings.walletTitle), findsOneWidget);
    expect(find.text(DashboardStrings.walletBadge), findsOneWidget);
    expect(find.text(DashboardStrings.balanceValue), findsOneWidget);
    expect(find.text(DashboardStrings.tapCard), findsOneWidget);
    expect(find.text(DashboardStrings.pay), findsOneWidget);
  });

  testWidgets('DashboardPage renders study and campus sections', (
    tester,
  ) async {
    await pumpDashboard(tester);
    expect(find.text(DashboardStrings.studyTitle), findsOneWidget);
    expect(find.text(DashboardStrings.gpaValue), findsOneWidget);
    expect(find.text(DashboardStrings.nextClassTitle), findsOneWidget);
    expect(find.text(DashboardStrings.nextExamTitle), findsOneWidget);
    expect(find.text(DashboardStrings.campusAcademicTitle), findsOneWidget);
    expect(find.text(DashboardStrings.campusLibraryTitle), findsOneWidget);
    expect(find.text(DashboardStrings.campusScholarshipTitle), findsOneWidget);
  });

  testWidgets('DashboardPage renders bottom navigation', (tester) async {
    await pumpDashboard(tester);
    expect(find.byType(AppBottomNav), findsOneWidget);
    expect(find.text(DashboardStrings.navHome), findsOneWidget);
    expect(find.text(DashboardStrings.navCard), findsOneWidget);
    expect(find.text(DashboardStrings.navStudy), findsOneWidget);
    expect(find.text(DashboardStrings.navWallet), findsOneWidget);
  });

  testWidgets('DashboardPage logout button confirms and returns to login', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: AppRoutes.dashboard,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (context, state) => const DashboardPage(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>(DashboardKeys.logoutButton)),
    );
    await tester.pumpAndSettle();
    expect(find.text(DashboardStrings.logoutConfirmTitle), findsOneWidget);
    await tester.tap(find.text(DashboardStrings.logoutAction));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.loginTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
