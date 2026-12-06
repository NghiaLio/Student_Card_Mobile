class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.remainingPinAttempts,
    this.lockMinutes,
    this.lockedUntil,
  });

  factory ApiException.fromJson(
    Map<String, dynamic> json, {
    int? statusCode,
  }) {
    final rawCode =
        (json['error_code'] ?? json['code'] ?? 'UNKNOWN_ERROR').toString();
    final rawMessage =
        (json['message'] ?? json['detail'] ?? 'Đã xảy ra lỗi kết nối.')
            .toString();
    final attempts = json['remaining_pin_attempts'];
    final lockMins = json['lock_minutes'];
    final lockedUntil = json['locked_until']?.toString();

    return ApiException(
      code: rawCode,
      message: rawMessage,
      statusCode: statusCode,
      remainingPinAttempts: attempts is num ? attempts.toInt() : null,
      lockMinutes: lockMins is num ? lockMins.toInt() : null,
      lockedUntil: lockedUntil,
    );
  }

  final String code;
  final String message;
  final int? statusCode;
  final int? remainingPinAttempts;
  final int? lockMinutes;
  final String? lockedUntil;

  bool get isMustChangePin => code == '9A0D' || code == 'MUST_CHANGE_PIN';

  @override
  String toString() => 'ApiException($code, status: $statusCode): $message';
}
