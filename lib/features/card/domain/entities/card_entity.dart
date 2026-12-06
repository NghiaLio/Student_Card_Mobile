class CardEntity {
  const CardEntity({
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
}
