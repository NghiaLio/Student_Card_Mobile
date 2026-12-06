import 'package:student_card_mobile/core/utils/json_value_parser.dart';

class CardDto {
  const CardDto({
    required this.cardId,
    required this.studentName,
    required this.studentId,
    required this.email,
    required this.className,
    required this.major,
    required this.cohort,
    required this.serial,
    required this.hasPhoto,
    required this.photoSizeKb,
    required this.remainingPinAttempts,
    required this.txCounter,
    required this.mustChangePin,
    this.photoBase64,
    this.pinLockMinutes,
  });

  factory CardDto.fromJson(Map<String, dynamic> json) {
    final photoB64 = JsonValueParser.asNullableString(json['photo_base64']);
    return CardDto(
      cardId: JsonValueParser.asString(json['card_id']),
      studentName: JsonValueParser.asString(json['student_name']),
      studentId: JsonValueParser.asString(json['student_id']),
      email: JsonValueParser.asString(json['email']),
      className: JsonValueParser.asString(json['class_name']),
      major: JsonValueParser.asString(json['major']),
      cohort: JsonValueParser.asString(json['cohort']),
      serial: JsonValueParser.asString(json['serial']),
      photoBase64: photoB64,
      hasPhoto:
          (json['has_photo'] as bool?) ??
          (photoB64 != null && photoB64.isNotEmpty),
      photoSizeKb: JsonValueParser.asDouble(json['photo_size_kb']) ?? 0,
      remainingPinAttempts:
          JsonValueParser.asInt(json['remaining_pin_attempts']) ?? 9,
      txCounter: JsonValueParser.asInt(json['tx_counter']) ?? 0,
      mustChangePin:
          (json['must_change_pin'] ?? json['must_change_default_pin']) == true,
      pinLockMinutes: JsonValueParser.asInt(json['pin_locked_minutes']),
    );
  }

  final String cardId;
  final String studentName;
  final String studentId;
  final String email;
  final String className;
  final String major;
  final String cohort;
  final String serial;
  final String? photoBase64;
  final bool hasPhoto;
  final double photoSizeKb;
  final int remainingPinAttempts;
  final int txCounter;
  final bool mustChangePin;
  final int? pinLockMinutes;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'card_id': cardId,
    'student_name': studentName,
    'student_id': studentId,
    'email': email,
    'class_name': className,
    'major': major,
    'cohort': cohort,
    'serial': serial,
    'photo_base64': photoBase64,
    'has_photo': hasPhoto,
    'photo_size_kb': photoSizeKb,
    'remaining_pin_attempts': remainingPinAttempts,
    'tx_counter': txCounter,
    'must_change_pin': mustChangePin,
    'pin_locked_minutes': pinLockMinutes,
  };
}
