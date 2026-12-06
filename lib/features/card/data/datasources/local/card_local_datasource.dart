import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/features/card/data/card_dto.dart';
import 'package:student_card_mobile/features/card/domain/entities/card_entity.dart';

class CardLocalDataSource {
  CardLocalDataSource({AppCacheStorage? cacheStorage})
    : _cacheStorage = cacheStorage ?? InMemoryAppCacheStorage();

  final AppCacheStorage _cacheStorage;

  Future<CardEntity?> readCachedCard() async {
    final json = await _cacheStorage.readJson(CardDto.cacheKey);
    if (json == null) return null;
    final dto = CardDto.fromJson(json);
    return CardEntity(
      cardId: dto.cardId,
      studentName: dto.studentName,
      studentId: dto.studentId,
      email: dto.email,
      className: dto.className,
      major: dto.major,
      cohort: dto.cohort,
      serial: dto.serial,
      photoBase64: dto.photoBase64,
      hasPhoto: dto.hasPhoto,
      photoSizeKb: dto.photoSizeKb,
      remainingPinAttempts: dto.remainingPinAttempts,
      txCounter: dto.txCounter,
      mustChangePin: dto.mustChangePin,
      pinLockMinutes: dto.pinLockMinutes,
    );
  }

  Future<void> saveCachedCard(CardEntity entity) {
    final dto = CardDto(
      cardId: entity.cardId,
      studentName: entity.studentName,
      studentId: entity.studentId,
      email: entity.email,
      className: entity.className,
      major: entity.major,
      cohort: entity.cohort,
      serial: entity.serial,
      photoBase64: entity.photoBase64,
      hasPhoto: entity.hasPhoto,
      photoSizeKb: entity.photoSizeKb,
      remainingPinAttempts: entity.remainingPinAttempts,
      txCounter: entity.txCounter,
      mustChangePin: entity.mustChangePin,
      pinLockMinutes: entity.pinLockMinutes,
    );
    return _cacheStorage.writeJson(CardDto.cacheKey, dto.toJson());
  }
}
