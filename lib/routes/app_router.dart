import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';
import 'package:student_card_mobile/core/utils/formatters.dart';
import 'package:student_card_mobile/di/service_locator.dart';
import 'package:student_card_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_cubit.dart';
import 'package:student_card_mobile/features/card/presentation/pages/card_page.dart';
import 'package:student_card_mobile/features/card/presentation/pages/card_photo_page.dart';
import 'package:student_card_mobile/features/card/presentation/pages/card_profile_page.dart';
import 'package:student_card_mobile/features/card/presentation/pages/pin_change_page.dart';
import 'package:student_card_mobile/features/card/presentation/pages/pin_verify_page.dart';
import 'package:student_card_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:student_card_mobile/features/study/presentation/cubit/study_cubit.dart';
import 'package:student_card_mobile/features/study/presentation/pages/ai_import_page.dart';
import 'package:student_card_mobile/features/study/presentation/pages/gpa_config_page.dart';
import 'package:student_card_mobile/features/study/presentation/pages/grade_detail_page.dart';
import 'package:student_card_mobile/features/study/presentation/pages/grades_page.dart';
import 'package:student_card_mobile/features/study/presentation/pages/schedule_form_page.dart';
import 'package:student_card_mobile/features/study/presentation/pages/study_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/payment_confirm_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/payment_failure_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/payment_success_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/qr_scan_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_top_up_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_vietqr_page.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

abstract final class AppRouter {
  static GoRouter create() {
    setupServiceLocator();
    return GoRouter(
      initialLocation: AppRoutes.login,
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
            return _MainShellScaffold(navigationShell: navigationShell);
          },
          branches: <StatefulShellBranch>[
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.dashboard,
                  builder: (context, state) =>
                      const DashboardPage(showBottomNav: false),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.card,
                  builder: (context, state) =>
                      const CardPage(showBottomNav: false),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.study,
                  builder: (context, state) =>
                      const StudyPage(showBottomNav: false),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.wallet,
                  builder: (context, state) =>
                      const WalletPage(showBottomNav: false),
                ),
              ],
            ),
          ],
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
              onVerified: () {
                final txNum = cardCubit.incrementTxCounter();
                final ok = walletCubit.executePayment(chipTxCounter: txNum);
                context.go(ok ? AppRoutes.paySuccess : AppRoutes.payFailure);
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
          builder: (context, state) => const CardPhotoPage(),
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
          builder: (context, state) => WalletVietQrPage(
            amount: state.extra is int ? state.extra! as int : null,
          ),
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

class _MainShellScaffold extends StatelessWidget {
  const _MainShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: navigationShell.currentIndex,
        items: const <AppBottomNavItem>[
          AppBottomNavItem(label: AppStrings.navHome, icon: Icons.home),
          AppBottomNavItem(label: AppStrings.navCard, icon: Icons.credit_card),
          AppBottomNavItem(
            label: AppStrings.navStudy,
            icon: Icons.calendar_today,
          ),
          AppBottomNavItem(
            label: AppStrings.navWallet,
            icon: Icons.account_balance_wallet,
          ),
        ],
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
