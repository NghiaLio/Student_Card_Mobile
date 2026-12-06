class SessionStore {
  String? studentId;
  String? cardId;
  String? walletId;
  String? accessToken;
  String? refreshToken;
  bool mustChangePin = false;

  bool get hasSession =>
      (studentId?.isNotEmpty ?? false) && (accessToken?.isNotEmpty ?? false);

  void saveFromLogin({
    required String studentId,
    required String cardId,
    required String walletId,
    String? accessToken,
    String? refreshToken,
    bool mustChangePin = false,
  }) {
    this.studentId = studentId;
    this.cardId = cardId;
    this.walletId = walletId;
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
    this.mustChangePin = mustChangePin;
  }

  void clear() {
    studentId = null;
    cardId = null;
    walletId = null;
    accessToken = null;
    refreshToken = null;
    mustChangePin = false;
  }
}
