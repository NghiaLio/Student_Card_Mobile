import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/card/card_feature.dart';
import 'package:student_card_mobile/features/dashboard/analytics/dashboard_keys.dart';
import 'package:student_card_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

void main() {
  testWidgets('AC-DASHBOARD-001 · quick QR opens from the presentation layer', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: AppRoutes.dashboard,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (_, _) => const DashboardPage(),
        ),
        GoRoute(
          path: AppRoutes.cardCode,
          builder: (_, _) => const Scaffold(body: CardCodeDialog()),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>(DashboardKeys.quickQrButton)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CardCodeDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
