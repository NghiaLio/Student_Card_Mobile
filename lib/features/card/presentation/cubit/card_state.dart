import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/utils/base64_image_helper.dart';
import 'package:student_card_mobile/features/card/domain/entities/card_entity.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';

class CardState extends Equatable {
  const CardState({
    this.cardId = 'card-sv20260001',
    this.studentName = CardStrings.cardName,
    this.studentId = CardStrings.cardStudentId,
    this.email = CardStrings.profileEmailValue,
    this.className = CardStrings.profileClassValue,
    this.major = CardStrings.profileMajorValue,
    this.cohort = CardStrings.cardCohort,
    this.serial = CardStrings.cardSerial,
    this.photoPath,
    this.photoBase64,
    this.photoBytes,
    this.photoSizeKb = 8.4,
    this.hasPhoto = true,
    this.currentPin = '246810',
    this.remainingPinAttempts = 9,
    this.pinLockMinutes,
    this.mustChangePin = false,
    this.lastPinErrorCode,
    this.errorMessage,
    this.txCounter = 5,
  });

  const CardState.empty()
    : cardId = '',
      studentName = '',
      studentId = '',
      email = '',
      className = '',
      major = '',
      cohort = '',
      serial = '',
      photoPath = null,
      photoBase64 = null,
      photoBytes = null,
      photoSizeKb = 0,
      hasPhoto = false,
      currentPin = '',
      remainingPinAttempts = 9,
      pinLockMinutes = null,
      mustChangePin = false,
      lastPinErrorCode = null,
      errorMessage = null,
      txCounter = 0;

  factory CardState.initial() =>
      ApiConfig.useMockApi ? const CardState() : const CardState.empty();

  static const Set<String> weakPins = <String>{
    '000000',
    '111111',
    '222222',
    '333333',
    '444444',
    '555555',
    '666666',
    '777777',
    '888888',
    '999999',
    '123456',
    '654321',
  };

  final String cardId;
  final String studentName;
  final String studentId;
  final String email;
  final String className;
  final String major;
  final String cohort;
  final String serial;
  final String? photoPath;
  final String? photoBase64;
  final Uint8List? photoBytes;
  final double photoSizeKb;
  final bool hasPhoto;
  final String currentPin;
  final int remainingPinAttempts;
  final int? pinLockMinutes;
  final bool mustChangePin;
  final String? lastPinErrorCode;
  final String? errorMessage;
  final int txCounter;

  String get cardMajorLine => 'CNTT · $className';
  String get photoSizeLabel => '${photoSizeKb.toStringAsFixed(1)} KB / 15 KB';
  String get pinAttemptsLabel =>
      '$remainingPinAttempts / 9 (${(remainingPinAttempts / 3).ceil()} đợt)';
  String get txCounterLabel => 'TX #$txCounter';

  CardState copyFromEntity(CardEntity entity) => copyWith(
    cardId: entity.cardId.isNotEmpty ? entity.cardId : cardId,
    studentName:
        entity.studentName.isNotEmpty ? entity.studentName : studentName,
    studentId: entity.studentId.isNotEmpty ? entity.studentId : studentId,
    email: entity.email.isNotEmpty ? entity.email : email,
    className: entity.className.isNotEmpty ? entity.className : className,
    major: entity.major.isNotEmpty ? entity.major : major,
    cohort: entity.cohort.isNotEmpty ? entity.cohort : cohort,
    serial: entity.serial.isNotEmpty ? entity.serial : serial,
    photoBase64: entity.photoBase64,
    hasPhoto: entity.hasPhoto,
    photoSizeKb: entity.photoSizeKb,
    remainingPinAttempts: entity.remainingPinAttempts,
    txCounter: entity.txCounter,
    mustChangePin: entity.mustChangePin,
    pinLockMinutes: entity.pinLockMinutes,
    clearPinLock: entity.pinLockMinutes == null,
  );

  CardEntity toEntity() => CardEntity(
    cardId: cardId,
    studentName: studentName,
    studentId: studentId,
    email: email,
    className: className,
    major: major,
    cohort: cohort,
    serial: serial,
    photoBase64: photoBase64,
    hasPhoto: hasPhoto,
    photoSizeKb: photoSizeKb,
    remainingPinAttempts: remainingPinAttempts,
    txCounter: txCounter,
    mustChangePin: mustChangePin,
    pinLockMinutes: pinLockMinutes,
  );

  CardState copyWith({
    String? cardId,
    String? studentName,
    String? studentId,
    String? email,
    String? className,
    String? major,
    String? cohort,
    String? serial,
    String? photoPath,
    bool clearPhotoPath = false,
    String? photoBase64,
    bool clearPhotoBase64 = false,
    double? photoSizeKb,
    bool? hasPhoto,
    String? currentPin,
    int? remainingPinAttempts,
    int? pinLockMinutes,
    bool clearPinLock = false,
    bool? mustChangePin,
    String? lastPinErrorCode,
    bool clearPinErrorCode = false,
    String? errorMessage,
    bool clearError = false,
    int? txCounter,
  }) {
    final nextPhotoBase64 = clearPhotoBase64
        ? null
        : (photoBase64 ?? this.photoBase64);
    return CardState(
      cardId: cardId ?? this.cardId,
      studentName: studentName ?? this.studentName,
      studentId: studentId ?? this.studentId,
      email: email ?? this.email,
      className: className ?? this.className,
      major: major ?? this.major,
      cohort: cohort ?? this.cohort,
      serial: serial ?? this.serial,
      photoPath: clearPhotoPath ? null : (photoPath ?? this.photoPath),
      photoBase64: nextPhotoBase64,
      photoBytes: photoBase64 != null || clearPhotoBase64
          ? Base64ImageHelper.tryDecode(nextPhotoBase64)
          : photoBytes,
      photoSizeKb: photoSizeKb ?? this.photoSizeKb,
      hasPhoto: hasPhoto ?? this.hasPhoto,
      currentPin: currentPin ?? this.currentPin,
      remainingPinAttempts: remainingPinAttempts ?? this.remainingPinAttempts,
      pinLockMinutes: clearPinLock
          ? null
          : (pinLockMinutes ?? this.pinLockMinutes),
      mustChangePin: mustChangePin ?? this.mustChangePin,
      lastPinErrorCode: clearPinErrorCode
          ? null
          : (lastPinErrorCode ?? this.lastPinErrorCode),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      txCounter: txCounter ?? this.txCounter,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    cardId,
    studentName,
    studentId,
    email,
    className,
    major,
    cohort,
    serial,
    photoPath,
    photoBase64,
    photoBytes,
    photoSizeKb,
    hasPhoto,
    currentPin,
    remainingPinAttempts,
    pinLockMinutes,
    mustChangePin,
    lastPinErrorCode,
    errorMessage,
    txCounter,
  ];
}
