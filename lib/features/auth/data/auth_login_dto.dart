import 'package:student_card_mobile/core/utils/json_value_parser.dart';

class AuthLoginResponseDto {
  const AuthLoginResponseDto({
    required this.accessToken,
    required this.refreshToken,
    required this.studentId,
    required this.cardId,
    required this.walletId,
    required this.mustChangePin,
    this.studentCode,
    this.studentName,
    this.email,
    this.className,
    this.major,
    this.faculty,
    this.academicYear,
  });

  factory AuthLoginResponseDto.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : json;
    final student = json['student'] is Map
        ? Map<String, dynamic>.from(json['student'] as Map)
        : json;
    final studentId = JsonValueParser.asString(
      student['id'] ?? json['student_id'] ?? user['student_id'],
    );
    final studentCode = JsonValueParser.asNullableString(
      student['student_code'] ?? json['student_code'],
    );
    final studentName = JsonValueParser.resolveName(
      <Object?>[
        user['full_name'],
        user['student_name'],
        student['full_name'],
        student['student_name'],
      ],
      forbidden: <String>{studentId, studentCode ?? ''},
    );

    return AuthLoginResponseDto(
      accessToken: JsonValueParser.asString(json['access_token']),
      refreshToken: JsonValueParser.asString(json['refresh_token']),
      studentId: studentId,
      cardId: JsonValueParser.asString(
        student['primary_card_id'] ?? json['card_id'] ?? user['card_id'],
      ),
      walletId: JsonValueParser.asString(
        json['wallet_id'] ?? student['wallet_id'] ?? user['wallet_id'],
      ),
      mustChangePin:
          (json['must_change_pin'] ??
              student['must_change_pin'] ??
              json['must_change_default_pin']) ==
          true,
      studentCode: studentCode,
      studentName: studentName.isEmpty ? null : studentName,
      email: JsonValueParser.asNullableString(user['email']),
      className: JsonValueParser.asNullableString(student['class_name']),
      major: JsonValueParser.asNullableString(student['major']),
      faculty: JsonValueParser.asNullableString(student['faculty']),
      academicYear: JsonValueParser.asNullableString(student['academic_year']),
    );
  }

  final String accessToken;
  final String refreshToken;
  final String studentId;
  final String cardId;
  final String walletId;
  final bool mustChangePin;
  final String? studentCode;
  final String? studentName;
  final String? email;
  final String? className;
  final String? major;
  final String? faculty;
  final String? academicYear;
}
