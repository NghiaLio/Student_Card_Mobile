import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/auth/auth_feature.dart';
import 'package:student_card_mobile/features/card/card_feature.dart';
import 'package:student_card_mobile/features/dashboard/dashboard_feature.dart';
import 'package:student_card_mobile/features/study/study_feature.dart';
import 'package:student_card_mobile/features/wallet/wallet_feature.dart';
import 'package:student_card_mobile/routes/app_route_observer.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/routes/main_shell_scaffold.dart';
import 'package:student_card_mobile/shared/components/components.dart';

abstract final class AppRouter {
  static GoRouter create() {
    setupServiceLocator();
    final authState = sl<AuthCubit>().state;
    final cardState = sl<CardCubit>().state;
    final mustChangeInitial =
        authState.mustChangePin ||
        cardState.mustChangePin ||
        sl<SessionStore>().mustChangePin;
    final initialRoute = authState.isAuthenticated
        ? (mustChangeInitial ? AppRoutes.pinChange : AppRoutes.dashboard)
        : AppRoutes.login;
    return GoRouter(
      initialLocation: initialRoute,
      refreshListenable: sl<SessionStore>(),
      observers: <NavigatorObserver>[AppRouteObserver()],
      redirect: (context, state) {
        final loc = state.matchedLocation;
        final session = sl<SessionStore>();
        if (!ApiConfig.useMockApi && !session.hasSession) {
          return loc == AppRoutes.login ? null : AppRoutes.login;
        }
        final auth = sl<AuthCubit>().state;
        final card = sl<CardCubit>().state;
        final mustChange =
            auth.isAuthenticated &&
            (auth.mustChangePin ||
                card.mustChangePin ||
                session.mustChangePin);
        if (!mustChange) return null;
        if (loc == AppRoutes.pinChange) {
          return null;
        }
        return AppRoutes.pinChange;
      },
      errorBuilder: (context, state) => Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.spacingXl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.explore_off_outlined,
                  size: AppDimensions.statusHeroSize,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                const Text(
                  'Không tìm thấy trang',
                  style: AppTextStyles.headlineMd,
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                Text(
                  state.uri.toString(),
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingLg),
                AppButton(
                  label: 'Về Trang chủ',
                  onPressed: () => context.go(AppRoutes.dashboard),
                ),
              ],
            ),
          ),
        ),
      ),
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginPage(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return MainShellScaffold(navigationShell: navigationShell);
          },
          branches: <StatefulShellBranch>[
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.dashboard,
                  builder: (context, state) => const DashboardPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.card,
                  builder: (context, state) => const CardPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.study,
                  builder: (context, state) => const StudyPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.wallet,
                  builder: (context, state) => const WalletPage(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.cardCode,
          pageBuilder: (context, state) => CustomTransitionPage<void>(
            key: state.pageKey,
            opaque: false,
            barrierDismissible: true,
            barrierColor: AppColors.onBackground.withValues(alpha: 0.5),
            transitionsBuilder: (context, animation, secondary, child) =>
                FadeTransition(opacity: animation, child: child),
            child: const CardCodeDialog(),
          ),
        ),
        GoRoute(
          path: AppRoutes.pinVerify,
          builder: (context, state) {
            final isPayment = state.extra == 'payment';
            if (!isPayment) {
              return const PinVerifyPage();
            }
            final walletCubit = sl<WalletCubit>();
            final cardCubit = sl<CardCubit>();
            final payment = walletCubit.state.pendingPayment;
            final summary =
                'Xác nhận giao dịch ${AppFormatters.formatVnd(payment.amount)} tại ${payment.posCode}';
            return PinVerifyPage(
              transactionSummary: summary,
              onVerifiedWithPin: (pin) async {
                final nextTxNum = cardCubit.state.txCounter + 1;
                final ok = await walletCubit.executePayment(
                  pin: pin,
                  chipTxCounter: nextTxNum,
                );
                if (ok) {
                  cardCubit.incrementTxCounter();
                }
                if (!context.mounted) return;
                if (ok) {
                  context.go(AppRoutes.paySuccess);
                } else {
                  context.pushReplacement(AppRoutes.payFailure);
                }
              },
            );
          },
        ),
        GoRoute(
          path: AppRoutes.pinChange,
          builder: (context, state) => const PinChangePage(),
        ),
        GoRoute(
          path: AppRoutes.cardPhoto,
          builder: (context, state) => const CardProfilePage(),
        ),
        GoRoute(
          path: AppRoutes.cardProfile,
          builder: (context, state) => const CardProfilePage(),
        ),
        GoRoute(
          path: AppRoutes.grades,
          builder: (context, state) => const GradesPage(),
        ),
        GoRoute(
          path: AppRoutes.gradeDetail,
          builder: (context, state) => GradeDetailPage(
            courseId: state.extra is String ? state.extra! as String : null,
          ),
        ),
        GoRoute(
          path: AppRoutes.gpaConfig,
          builder: (context, state) => const GpaConfigPage(),
        ),
        GoRoute(
          path: AppRoutes.aiImport,
          builder: (context, state) => const AiImportPage(),
        ),
        GoRoute(
          path: AppRoutes.scheduleForm,
          builder: (context, state) => ScheduleFormPage(
            initialItem: state.extra is ScheduleItem
                ? state.extra! as ScheduleItem
                : null,
          ),
        ),
        GoRoute(
          path: AppRoutes.walletTopUp,
          builder: (context, state) => const WalletTopUpPage(),
        ),
        GoRoute(
          path: AppRoutes.walletVietQr,
          builder: (context, state) {
            final extra = state.extra;
            final order = extra is TopUpOrderEntity
                ? extra
                : (extra is Map<dynamic, dynamic>
                      ? TopUpOrderEntity.fromJson(
                          Map<String, dynamic>.from(extra),
                        )
                      : null);
            final amount = extra is int
                ? extra
                : (order != null && order.amount > 0 ? order.amount : null);
            return WalletVietQrPage(amount: amount, order: order);
          },
        ),
        GoRoute(
          path: AppRoutes.walletCounterTopUp,
          builder: (context, state) {
            final extra = state.extra;
            final order = extra is TopUpOrderEntity
                ? extra
                : (extra is Map<dynamic, dynamic>
                      ? TopUpOrderEntity.fromJson(
                          Map<String, dynamic>.from(extra),
                        )
                      : null);
            final amount = extra is int
                ? extra
                : (order != null && order.amount > 0 ? order.amount : null);
            return WalletCounterTopUpPage(amount: amount, order: order);
          },
        ),
        GoRoute(
          path: AppRoutes.qrScan,
          builder: (context, state) => const QrScanPage(),
        ),
        GoRoute(
          path: AppRoutes.payConfirm,
          builder: (context, state) => const PaymentConfirmPage(),
        ),
        GoRoute(
          path: AppRoutes.paySuccess,
          builder: (context, state) => const PaymentSuccessPage(),
        ),
        GoRoute(
          path: AppRoutes.payFailure,
          builder: (context, state) => const PaymentFailurePage(),
        ),
      ],
    );
  }
}
