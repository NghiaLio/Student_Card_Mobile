import 'package:student_card_mobile/core/utils/json_value_parser.dart';

class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.attemptsLeft,
    this.blocked = false,
    this.tempLocked = false,
    this.pinLockedUntil,
    this.retryAfterSec,
    this.statusWord,
    this.mustChangePin = false,
  });

  factory ApiException.fromJson(
    Map<String, dynamic> json, {
    int? statusCode,
  }) {
    final statusWord = JsonValueParser.asNullableString(json['status_word']);
    final rawCode = JsonValueParser.asString(
      statusWord ?? json['error_code'] ?? json['code'],
      defaultValue: 'UNKNOWN_ERROR',
    );
    final rawMessage = JsonValueParser.asString(
      json['error'] ?? json['message'] ?? json['detail'],
      defaultValue: 'Đã xảy ra lỗi kết nối.',
    );

    return ApiException(
      code: rawCode,
      message: rawMessage,
      statusCode: statusCode,
      attemptsLeft: JsonValueParser.asInt(
        json['attempts_left'] ?? json['remaining_pin_attempts'],
      ),
      blocked: json['blocked'] == true,
      tempLocked: json['temp_locked'] == true,
      pinLockedUntil: JsonValueParser.asNullableString(json['pin_locked_until']),
      retryAfterSec: JsonValueParser.asInt(json['retry_after_sec']),
      statusWord: statusWord,
      mustChangePin:
          json['must_change_pin'] == true ||
          statusWord == '9A0D' ||
          rawCode == '9A0D' ||
          rawCode == 'MUST_CHANGE_PIN',
    );
  }

  final String code;
  final String message;
  final int? statusCode;
  final int? attemptsLeft;
  final bool blocked;
  final bool tempLocked;
  final String? pinLockedUntil;
  final int? retryAfterSec;
  final String? statusWord;
  final bool mustChangePin;

  int? get lockMinutes => retryAfterSec != null && retryAfterSec! > 0
      ? (retryAfterSec! / 60).ceil()
      : null;

  bool get isMustChangePin =>
      mustChangePin || statusWord == '9A0D' || code == '9A0D';

  @override
  String toString() => 'ApiException($code, status: $statusCode): $message';
}
