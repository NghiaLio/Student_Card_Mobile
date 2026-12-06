import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:student_card_mobile/features/card/presentation/pages/card_page.dart';
import 'package:student_card_mobile/features/card/presentation/pages/card_photo_page.dart';
import 'package:student_card_mobile/features/card/presentation/pages/card_profile_page.dart';
import 'package:student_card_mobile/features/card/presentation/pages/pin_change_page.dart';
import 'package:student_card_mobile/features/card/presentation/pages/pin_verify_page.dart';
import 'package:student_card_mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:student_card_mobile/features/study/presentation/pages/ai_import_page.dart';
import 'package:student_card_mobile/features/study/presentation/pages/gpa_config_page.dart';
import 'package:student_card_mobile/features/study/presentation/pages/grade_detail_page.dart';
import 'package:student_card_mobile/features/study/presentation/pages/grades_page.dart';
import 'package:student_card_mobile/features/study/presentation/pages/schedule_form_page.dart';
import 'package:student_card_mobile/features/study/presentation/pages/study_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/payment_confirm_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/payment_failure_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/payment_success_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/qr_scan_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_top_up_page.dart';
import 'package:student_card_mobile/features/wallet/presentation/pages/wallet_vietqr_page.dart';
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
        GoRoute(
          path: AppRoutes.card,
          builder: (context, state) => const CardPage(),
        ),
        GoRoute(
          path: AppRoutes.pinVerify,
          builder: (context, state) => PinVerifyPage(
            onVerified: state.extra == 'payment'
                ? () => context.go(AppRoutes.paySuccess)
                : null,
          ),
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
          path: AppRoutes.study,
          builder: (context, state) => const StudyPage(),
        ),
        GoRoute(
          path: AppRoutes.grades,
          builder: (context, state) => const GradesPage(),
        ),
        GoRoute(
          path: AppRoutes.gradeDetail,
          builder: (context, state) => const GradeDetailPage(),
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
          builder: (context, state) => const ScheduleFormPage(),
        ),
        GoRoute(
          path: AppRoutes.wallet,
          builder: (context, state) => const WalletPage(),
        ),
        GoRoute(
          path: AppRoutes.walletTopUp,
          builder: (context, state) => const WalletTopUpPage(),
        ),
        GoRoute(
          path: AppRoutes.walletVietQr,
          builder: (context, state) => const WalletVietQrPage(),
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
