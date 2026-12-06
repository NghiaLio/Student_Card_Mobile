class AuthSessionEntity {
  const AuthSessionEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.studentId,
    required this.cardId,
    required this.walletId,
    required this.mustChangePin,
    this.studentName,
    this.loginIdentifier,
    this.rememberDevice = true,
  });

  final String accessToken;
  final String refreshToken;
  final String studentId;
  final String cardId;
  final String walletId;
  final bool mustChangePin;
  final String? studentName;
  final String? loginIdentifier;
  final bool rememberDevice;
}
