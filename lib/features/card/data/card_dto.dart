import 'package:student_card_mobile/core/utils/json_value_parser.dart';

class CardDto {
  static const String cacheKey = 'cache_card_snapshot';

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
    final profile = json['profile'] is Map
        ? Map<String, dynamic>.from(json['profile'] as Map)
        : json;
    final photoB64 = JsonValueParser.asNullableString(json['photo_base64']);
    final retrySec = JsonValueParser.asInt(json['retry_after_sec']);
    final lockMins =
        JsonValueParser.asInt(json['pin_locked_minutes']) ??
        (retrySec != null && retrySec > 0 ? (retrySec / 60).ceil() : null);
    final studentId = JsonValueParser.asString(
      profile['student_code'] ??
          profile['student_id'] ??
          json['student_id'],
    );
    final studentCode = JsonValueParser.asString(profile['student_code']);

    return CardDto(
      cardId: JsonValueParser.asString(json['card_id'] ?? json['id']),
      studentName: JsonValueParser.resolveName(
        <Object?>[
          profile['full_name'],
          profile['student_name'],
          json['student_name'],
        ],
        forbidden: <String>{studentId, studentCode},
      ),
      studentId: studentId,
      email: JsonValueParser.asString(profile['email']),
      className: JsonValueParser.asString(profile['class_name']),
      major: JsonValueParser.asString(profile['major']),
      cohort: JsonValueParser.asString(
        profile['academic_year'] ?? profile['cohort'],
      ),
      serial: JsonValueParser.asString(
        json['serial'] ??
            json['card_serial'] ??
            profile['card_serial'] ??
            profile['serial'],
      ),
      photoBase64: photoB64,
      hasPhoto:
          (json['has_photo'] as bool?) ??
          (photoB64 != null && photoB64.isNotEmpty),
      photoSizeKb:
          JsonValueParser.asDouble(json['photo_size_kb']) ??
          ((JsonValueParser.asDouble(json['photo_bytes']) ?? 0) / 1024),
      remainingPinAttempts:
          JsonValueParser.asInt(
            json['pin_tries_remaining'] ??
                json['attempts_left'] ??
                json['remaining_pin_attempts'],
          ) ??
          9,
      txCounter:
          JsonValueParser.asInt(
            json['transaction_counter'] ?? json['tx_counter'],
          ) ??
          0,
      mustChangePin:
          (json['must_change_pin'] ?? json['must_change_default_pin']) == true,
      pinLockMinutes: lockMins,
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
    'pin_tries_remaining': remainingPinAttempts,
    'transaction_counter': txCounter,
    'must_change_pin': mustChangePin,
    'pin_locked_minutes': pinLockMinutes,
  };
}
