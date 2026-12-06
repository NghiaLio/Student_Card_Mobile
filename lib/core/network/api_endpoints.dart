import 'package:student_card_mobile/core/network/session_store.dart';

class ApiEndpoints {
  const ApiEndpoints(this._session);

  final SessionStore _session;

  String get _studentId => _session.studentId ?? '';
  String get _cardId => _session.cardId ?? '';
  String get _walletId => _session.walletId ?? '';

  // Auth
  String get login => '/auth/login';
  String get refresh => '/auth/refresh';
  String get nfcBiometric => '/auth/nfc-biometric';
  String get forgotPassword => '/auth/forgot-password';
  String get logout => '/auth/logout';

  // Dashboard & Study (scoped by studentId)
  String get dashboardSummary => '/students/$_studentId/dashboard';
  String get schedules => '/students/$_studentId/schedules';
  String scheduleById(String id) => '/students/$_studentId/schedules/$id';
  String get aiImportParse => '/students/$_studentId/ai-import/parse';
  String get aiImportCommit => '/students/$_studentId/ai-import/commit';
  String get grades => '/students/$_studentId/grades';
  String get gradeCourses => '/students/$_studentId/grades/courses';
  String gradeCourseById(String courseId) =>
      '/students/$_studentId/grades/courses/$courseId';
  String get gpaConfig => '/students/$_studentId/gpa-config';

  // Card (scoped by cardId)
  String get cardDetail => '/cards/$_cardId';
  String get cardPaymentQr => '/cards/$_cardId/payment-qr';
  String get cardPinVerify => '/cards/$_cardId/pin/verify';
  String get cardPinChange => '/cards/$_cardId/pin';
  String get cardProfile => '/cards/$_cardId/profile';
  String get cardPhoto => '/cards/$_cardId/photo';

  // Wallet & Payment (scoped by walletId)
  String get walletDetail => '/wallets/$_walletId';
  String get walletTransactions => '/wallets/$_walletId/transactions';
  String get walletCardPayments => '/wallets/$_walletId/card-payments';
  String get walletTopUps => '/wallets/$_walletId/top-ups';
  String walletTopUpStatus(String txCode) =>
      '/wallets/$_walletId/top-ups/$txCode/status';
  String walletTopUpRegenerate(String txCode) =>
      '/wallets/$_walletId/top-ups/$txCode/regenerate';
  String get paymentResolve => '/payments/resolve';
  String get paymentExecute => '/payments/execute';
}
