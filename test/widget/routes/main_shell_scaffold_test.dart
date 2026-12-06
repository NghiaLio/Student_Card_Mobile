import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/routes/main_shell_scaffold.dart';
import 'package:student_card_mobile/shared/components/components.dart';

void main() {
  testWidgets('MainShellScaffold renders shared AppBottomNav and switches tabs', (
    tester,
  ) async {
    setupServiceLocator();
    final router = GoRouter(
      initialLocation: AppRoutes.dashboard,
      routes: <RouteBase>[
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              MainShellScaffold(navigationShell: navigationShell),
          branches: <StatefulShellBranch>[
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.dashboard,
                  builder: (_, _) => const Scaffold(body: Text('Tab Home')),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.card,
                  builder: (_, _) => const Scaffold(body: Text('Tab Card')),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.study,
                  builder: (_, _) => const Scaffold(body: Text('Tab Study')),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.wallet,
                  builder: (_, _) => const Scaffold(body: Text('Tab Wallet')),
                ),
              ],
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppBottomNav), findsOneWidget);
    expect(find.text('Tab Home'), findsOneWidget);

    await tester.tap(find.text(AppStrings.navCard));
    await tester.pumpAndSettle();
    expect(find.text('Tab Card'), findsOneWidget);

    await tester.tap(find.text(AppStrings.navWallet));
    await tester.pumpAndSettle();
    expect(find.text('Tab Wallet'), findsOneWidget);
  });
}
