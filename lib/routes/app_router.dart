import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:student_card_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

abstract final class AppRouter {
  static GoRouter create() {
    return GoRouter(
      initialLocation: AppRoutes.login,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (context, state) => const DashboardPage(),
        ),
      ],
    );
  }
}
