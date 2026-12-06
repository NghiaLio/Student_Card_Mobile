import 'package:student_card_mobile/core/utils/json_value_parser.dart';

class AuthLoginResponseDto {
  const AuthLoginResponseDto({
    required this.accessToken,
    required this.refreshToken,
    required this.studentId,
    required this.cardId,
    required this.walletId,
    required this.mustChangePin,
    this.studentName,
    this.email,
    this.className,
    this.major,
  });

  factory AuthLoginResponseDto.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : json;
    return AuthLoginResponseDto(
      accessToken: JsonValueParser.asString(json['access_token']),
      refreshToken: JsonValueParser.asString(json['refresh_token']),
      studentId: JsonValueParser.asString(
        json['student_id'] ?? user['student_id'],
      ),
      cardId: JsonValueParser.asString(json['card_id'] ?? user['card_id']),
      walletId: JsonValueParser.asString(
        json['wallet_id'] ?? user['wallet_id'],
      ),
      mustChangePin:
          (json['must_change_pin'] ?? json['must_change_default_pin']) == true,
      studentName: JsonValueParser.asNullableString(user['student_name']),
      email: JsonValueParser.asNullableString(user['email']),
      className: JsonValueParser.asNullableString(user['class_name']),
      major: JsonValueParser.asNullableString(user['major']),
    );
  }

  final String accessToken;
  final String refreshToken;
  final String studentId;
  final String cardId;
  final String walletId;
  final bool mustChangePin;
  final String? studentName;
  final String? email;
  final String? className;
  final String? major;
}
