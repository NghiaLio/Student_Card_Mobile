import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/error/api_exception.dart';
import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/features/card/data/card_dto.dart';
import 'package:student_card_mobile/features/card/data/datasources/local/card_local_datasource.dart';
import 'package:student_card_mobile/features/card/data/datasources/remote/card_remote_datasource.dart';
import 'package:student_card_mobile/features/card/domain/entities/card_entity.dart';
import 'package:student_card_mobile/features/card/domain/entities/pin_verify_outcome.dart';
import 'package:student_card_mobile/features/card/domain/repositories/card_repository.dart';

class CardRepositoryImpl implements CardRepository {
  CardRepositoryImpl({
    CardRemoteDataSource? remoteDataSource,
    CardLocalDataSource? localDataSource,
  }) : _remote = remoteDataSource,
       _local = localDataSource ?? CardLocalDataSource();

  final CardRemoteDataSource? _remote;
  final CardLocalDataSource _local;

  @override
  Future<CardEntity?> readCachedCard() => _local.readCachedCard();

  @override
  Future<void> saveCachedCard(CardEntity card) => _local.saveCachedCard(card);

  @override
  Future<ApiResult<CardEntity>> readCard() async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        final dto = await _remote.readCard();
        final entity = _toEntity(dto);
        await _local.saveCachedCard(entity);
        return ApiResult<CardEntity>.success(entity);
      } on ApiException catch (e) {
        return ApiResult<CardEntity>.failure(e.message, code: e.code);
      }
    }
    return const ApiResult<CardEntity>.failure('Mock mode', code: 'MOCK_MODE');
  }

  @override
  Future<ApiResult<Map<String, dynamic>>> generatePaymentQr() async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        final json = await _remote.generatePaymentQr();
        return ApiResult<Map<String, dynamic>>.success(json);
      } on ApiException catch (e) {
        return ApiResult<Map<String, dynamic>>.failure(e.message, code: e.code);
      }
    }
    return const ApiResult<Map<String, dynamic>>.failure(
      'Mock mode',
      code: 'MOCK_MODE',
    );
  }

  @override
  Future<PinVerifyOutcome> verifyPin(String pin) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        final json = await _remote.verifyPin(pin);
        final mustChange = json['must_change_pin'] == true;
        return PinVerifyOutcome(
          verified: !mustChange,
          mustChangePin: mustChange,
          errorCode: mustChange ? '9A0D' : null,
        );
      } on ApiException catch (e) {
        return PinVerifyOutcome(
          verified: false,
          remainingAttempts: e.attemptsLeft,
          lockMinutes: e.lockMinutes,
          mustChangePin: e.isMustChangePin,
          errorCode: e.code,
          errorMessage: e.message,
        );
      }
    }
    return const PinVerifyOutcome(verified: true);
  }

  @override
  Future<ApiResult<void>> changePin({
    required String oldPin,
    required String newPin,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        await _remote.changePin(oldPin: oldPin, newPin: newPin);
        return const ApiResult<void>.success(null);
      } on ApiException catch (e) {
        return ApiResult<void>.failure(e.message, code: e.code);
      }
    }
    return const ApiResult<void>.success(null);
  }

  @override
  Future<ApiResult<void>> updateProfile({
    required String pin,
    required String email,
    required String className,
    required String major,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        await _remote.updateProfile(
          pin: pin,
          email: email,
          className: className,
          major: major,
        );
        return const ApiResult<void>.success(null);
      } on ApiException catch (e) {
        return ApiResult<void>.failure(e.message, code: e.code);
      }
    }
    return const ApiResult<void>.success(null);
  }

  @override
  Future<ApiResult<int>> updatePhoto({
    required String pin,
    required String photoBase64,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        final bytes = await _remote.updatePhoto(
          pin: pin,
          photoBase64: photoBase64,
        );
        return ApiResult<int>.success(bytes);
      } on ApiException catch (e) {
        return ApiResult<int>.failure(e.message, code: e.code);
      }
    }
    return const ApiResult<int>.success(0);
  }

  @override
  Future<ApiResult<void>> deletePhoto({required String pin}) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        await _remote.deletePhoto(pin: pin);
        return const ApiResult<void>.success(null);
      } on ApiException catch (e) {
        return ApiResult<void>.failure(e.message, code: e.code);
      }
    }
    return const ApiResult<void>.success(null);
  }

  CardEntity _toEntity(CardDto dto) => CardEntity(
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
