import 'package:student_card_mobile/core/network/session_store.dart';

class ApiEndpoints {
  const ApiEndpoints(this._session);

  final SessionStore _session;

  String get _studentId => _session.studentId ?? '';
  String get _cardId => _session.cardId ?? '';
  String get _walletId => _session.walletId ?? '';

  // Auth
  String get login => '/api/auth/login';
  String get refresh => '/api/auth/refresh';
  String get nfcBiometric => '/api/auth/nfc-biometric';
  String get forgotPassword => '/api/auth/forgot-password';
  String get verifyResetOtp => '/api/auth/verify-reset-otp';
  String get resetPassword => '/api/auth/reset-password';
  String get logout => '/api/auth/logout';

  // Home / Dashboard / Campus Links
  String get dashboardSummary => '/api/students/$_studentId/dashboard';
  String get campusLinks => '/api/campus-links';

  // Card
  String get cardLifecycleList => '/api/card-lifecycle';
  String get cardRead => '/api/cards/$_cardId/read';
  String get cardOnCardStatus => '/api/card-lifecycle/$_cardId/on-card-status';
  String get cardPaymentQr => '/api/cards/$_cardId/payment-qr';
  String get cardPinVerify => '/api/cards/$_cardId/verify-pin';
  String get cardDetails => '/api/cards/$_cardId/details';
  String get cardPinChange => '/api/cards/$_cardId/change-pin';
  String get cardForgotPin => '/api/cards/forgot-pin';
  String get cardProfile => '/api/cards/$_cardId/profile';
  String get cardPhoto => '/api/cards/$_cardId/photo';

  // Wallet & Payment
  String get walletByStudent => '/api/wallets';
  String get walletTopUpConfig => '/api/wallets/top-up-config';
  String get walletTransactions => '/api/wallets/$_walletId/transactions';
  String get walletCardPayments => '/api/payments/student/$_studentId';
  String get walletTopUps => '/api/wallets/$_walletId/top-ups';
  String get walletActiveTopUp => '/api/wallets/$_walletId/top-ups/active';
  String walletTopUpStatus(String txCode) =>
      '/api/wallets/top-ups/$txCode/status';
  String walletTopUpConfirm(String txCode) =>
      '/api/wallets/top-ups/$txCode/confirm';
  String walletTopUpRegenerate(String txCode) =>
      '/api/wallets/top-ups/$txCode/regenerate';
  String get paymentResolve => '/api/payments/resolve';
  String get paymentExecute => '/api/payments/execute';

  // Study
  String get schedules => '/api/students/$_studentId/schedules';
  String scheduleById(String id) => '/api/students/$_studentId/schedules/$id';
  String get exams => '/api/students/$_studentId/exams';
  String examById(String id) => '/api/students/$_studentId/exams/$id';
  String studyImport(String target) => '/api/students/$_studentId/$target/import';
  String studyImportCommit(String target) =>
      '/api/students/$_studentId/$target/import/commit';
  String get grades => '/api/students/$_studentId/grades';
  String gradeById(String gradeId) => '/api/students/$_studentId/grades/$gradeId';
  String get gpaSummary => '/api/students/$_studentId/gpa';
  String get gpaTrend => '/api/students/$_studentId/gpa/trend';
  String get gradingConfig => '/api/students/$_studentId/grading-config';
}
