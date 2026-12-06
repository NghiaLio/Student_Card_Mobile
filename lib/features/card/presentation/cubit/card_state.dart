import 'package:equatable/equatable.dart';

import 'package:student_card_mobile/features/card/strings/card_strings.dart';

class CardState extends Equatable {
  const CardState({
    this.studentName = CardStrings.cardName,
    this.studentId = CardStrings.cardStudentId,
    this.email = CardStrings.profileEmailValue,
    this.className = CardStrings.profileClassValue,
    this.major = CardStrings.profileMajorValue,
    this.cohort = CardStrings.cardCohort,
    this.serial = CardStrings.cardSerial,
    this.photoPath,
    this.photoSizeKb = 8.4,
    this.hasPhoto = true,
    this.currentPin = '246810',
    this.remainingPinAttempts = 9,
    this.txCounter = 5,
  });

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

  final String studentName;
  final String studentId;
  final String email;
  final String className;
  final String major;
  final String cohort;
  final String serial;
  final String? photoPath;
  final double photoSizeKb;
  final bool hasPhoto;
  final String currentPin;
  final int remainingPinAttempts;
  final int txCounter;

  String get cardMajorLine => 'CNTT · $className';
  String get photoSizeLabel => '${photoSizeKb.toStringAsFixed(1)} KB / 15 KB';
  String get pinAttemptsLabel =>
      '$remainingPinAttempts / 9 (${(remainingPinAttempts / 3).ceil()} đợt)';
  String get txCounterLabel => 'TX #$txCounter';

  CardState copyWith({
    String? studentName,
    String? studentId,
    String? email,
    String? className,
    String? major,
    String? cohort,
    String? serial,
    String? photoPath,
    bool clearPhotoPath = false,
    double? photoSizeKb,
    bool? hasPhoto,
    String? currentPin,
    int? remainingPinAttempts,
    int? txCounter,
  }) {
    return CardState(
      studentName: studentName ?? this.studentName,
      studentId: studentId ?? this.studentId,
      email: email ?? this.email,
      className: className ?? this.className,
      major: major ?? this.major,
      cohort: cohort ?? this.cohort,
      serial: serial ?? this.serial,
      photoPath: clearPhotoPath ? null : (photoPath ?? this.photoPath),
      photoSizeKb: photoSizeKb ?? this.photoSizeKb,
      hasPhoto: hasPhoto ?? this.hasPhoto,
      currentPin: currentPin ?? this.currentPin,
      remainingPinAttempts: remainingPinAttempts ?? this.remainingPinAttempts,
      txCounter: txCounter ?? this.txCounter,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    studentName,
    studentId,
    email,
    className,
    major,
    cohort,
    serial,
    photoPath,
    photoSizeKb,
    hasPhoto,
    currentPin,
    remainingPinAttempts,
    txCounter,
  ];
}
