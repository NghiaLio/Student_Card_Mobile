class StoredSessionData {
  const StoredSessionData({
    required this.studentId,
    required this.cardId,
    required this.walletId,
    required this.accessToken,
    required this.refreshToken,
    required this.loginIdentifier,
    required this.mustChangePin,
    required this.rememberDevice,
    this.studentName,
  });

  final String? studentId;
  final String? cardId;
  final String? walletId;
  final String? accessToken;
  final String? refreshToken;
  final String? loginIdentifier;
  final String? studentName;
  final bool mustChangePin;
  final bool rememberDevice;

  bool get hasValidSession =>
      rememberDevice &&
      (studentId?.isNotEmpty ?? false) &&
      (accessToken?.isNotEmpty ?? false);
}
