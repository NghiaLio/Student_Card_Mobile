import 'package:student_card_mobile/features/card/data/card_dto.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_state.dart';

abstract final class CardCacheMapper {
  static Map<String, dynamic> toJson(CardState state) => CardDto(
    cardId: state.cardId,
    studentName: state.studentName,
    studentId: state.studentId,
    email: state.email,
    className: state.className,
    major: state.major,
    cohort: state.cohort,
    serial: state.serial,
    photoBase64: state.photoBase64,
    hasPhoto: state.hasPhoto,
    photoSizeKb: state.photoSizeKb,
    remainingPinAttempts: state.remainingPinAttempts,
    txCounter: state.txCounter,
    mustChangePin: state.mustChangePin,
    pinLockMinutes: state.pinLockMinutes,
  ).toJson();

  static CardState applyDto(CardState state, CardDto dto) => state.copyWith(
    cardId: dto.cardId.isNotEmpty ? dto.cardId : state.cardId,
    studentName:
        dto.studentName.isNotEmpty ? dto.studentName : state.studentName,
    studentId: dto.studentId.isNotEmpty ? dto.studentId : state.studentId,
    email: dto.email.isNotEmpty ? dto.email : state.email,
    className: dto.className.isNotEmpty ? dto.className : state.className,
    major: dto.major.isNotEmpty ? dto.major : state.major,
    cohort: dto.cohort.isNotEmpty ? dto.cohort : state.cohort,
    serial: dto.serial.isNotEmpty ? dto.serial : state.serial,
    photoBase64: dto.photoBase64,
    hasPhoto: dto.hasPhoto,
    photoSizeKb: dto.photoSizeKb,
    remainingPinAttempts: dto.remainingPinAttempts,
    txCounter: dto.txCounter,
    mustChangePin: dto.mustChangePin,
    pinLockMinutes: dto.pinLockMinutes,
    clearPinLock: dto.pinLockMinutes == null,
  );
}
