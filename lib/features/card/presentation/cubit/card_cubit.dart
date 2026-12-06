import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/features/card/data/card_dto.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_state.dart';

export 'package:student_card_mobile/features/card/presentation/cubit/card_state.dart';

class CardCubit extends Cubit<CardState> {
  CardCubit({
    AppCacheStorage? cacheStorage,
    SessionStore? sessionStore,
  }) : _cacheStorage = cacheStorage ?? InMemoryAppCacheStorage(),
       _sessionStore = sessionStore ?? SessionStore(),
       super(const CardState());

  final AppCacheStorage _cacheStorage;
  final SessionStore _sessionStore;

  Future<void> restoreFromCache() async {
    final json = await _cacheStorage.readJson(CardDto.cacheKey);
    if (json == null || isClosed) return;
    applyFromDto(CardDto.fromJson(json));
  }

  void _persist() {
    final dto = CardDto(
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
    );
    unawaited(_cacheStorage.writeJson(CardDto.cacheKey, dto.toJson()));
  }

  void applyFromDto(CardDto dto) {
    emit(
      state.copyWith(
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
      ),
    );
    _sessionStore.setMustChangePin(value: dto.mustChangePin);
    _persist();
  }

  void markMustChangePin({bool value = true, String? errorCode}) {
    _sessionStore.setMustChangePin(value: value);
    emit(
      state.copyWith(
        mustChangePin: value,
        lastPinErrorCode: errorCode,
        clearPinErrorCode: errorCode == null,
      ),
    );
    _persist();
  }

  void handlePinErrorCode(
    String errorCode, {
    int? remainingAttempts,
    int? lockMinutes,
  }) {
    if (errorCode == '9A0D' || errorCode == 'MUST_CHANGE_PIN') {
      _sessionStore.setMustChangePin(value: true);
      emit(
        state.copyWith(
          mustChangePin: true,
          lastPinErrorCode: '9A0D',
        ),
      );
      return;
    }
    final nextAttempts = remainingAttempts ?? state.remainingPinAttempts;
    final resolvedLock =
        lockMinutes ??
        (nextAttempts == 3 ? 15 : (nextAttempts == 6 ? 5 : null));
    emit(
      state.copyWith(
        remainingPinAttempts: nextAttempts,
        pinLockMinutes: resolvedLock,
        clearPinLock: resolvedLock == null,
        lastPinErrorCode: errorCode,
      ),
    );
  }

  bool verifyPin(String pin) {
    if (state.mustChangePin) {
      emit(state.copyWith(lastPinErrorCode: '9A0D'));
      return false;
    }
    if (state.remainingPinAttempts <= 0) {
      return false;
    }
    if (pin == state.currentPin) {
      emit(
        state.copyWith(
          remainingPinAttempts: 9,
          clearPinLock: true,
          clearPinErrorCode: true,
        ),
      );
      return true;
    }
    final nextAttempts = (state.remainingPinAttempts - 1).clamp(0, 9);
    final lockMinutes = nextAttempts == 6
        ? 5
        : (nextAttempts == 3 ? 15 : null);
    emit(
      state.copyWith(
        remainingPinAttempts: nextAttempts,
        pinLockMinutes: lockMinutes,
        clearPinLock: lockMinutes == null,
        lastPinErrorCode: 'INVALID_PIN',
      ),
    );
    return false;
  }

  String? changePin({
    required String currentPin,
    required String newPin,
    required String confirmPin,
  }) {
    if (currentPin.length != 6 ||
        newPin.length != 6 ||
        confirmPin.length != 6) {
      return 'Vui lòng nhập đầy đủ 6 chữ số cho cả 3 ô PIN.';
    }
    if (currentPin != state.currentPin) {
      return 'Mã PIN hiện tại không đúng (PIN mặc định: ${state.currentPin}).';
    }
    if (newPin == currentPin) {
      return 'Mã PIN mới không được trùng với mã PIN hiện tại.';
    }
    if (CardState.weakPins.contains(newPin)) {
      return 'Không được dùng mã PIN yếu (000000, 111111, 123456, 654321...).';
    }
    if (newPin != confirmPin) {
      return 'Xác nhận mã PIN mới không khớp.';
    }
    _sessionStore.setMustChangePin(value: false);
    emit(
      state.copyWith(
        currentPin: newPin,
        remainingPinAttempts: 9,
        mustChangePin: false,
        clearPinLock: true,
        clearPinErrorCode: true,
      ),
    );
    _persist();
    return null;
  }

  String? updateProfile({
    required String email,
    required String className,
    required String major,
    required String pin,
  }) {
    final trimmedEmail = email.trim();
    final trimmedClass = className.trim();
    final trimmedMajor = major.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmedEmail)) {
      return 'Email sinh viên không đúng định dạng.';
    }
    if (trimmedClass.isEmpty || trimmedMajor.isEmpty) {
      return 'Vui lòng điền đầy đủ lớp sinh hoạt và chuyên ngành.';
    }
    if (pin != state.currentPin) {
      return 'Mã PIN xác thực không đúng (PIN demo: ${state.currentPin}).';
    }
    emit(
      state.copyWith(
        email: trimmedEmail,
        className: trimmedClass,
        major: trimmedMajor,
      ),
    );
    _persist();
    return null;
  }

  String? updatePhoto({
    required String pin,
    String? photoBase64,
    String? photoPath,
    double? sizeKb,
  }) {
    if (pin != state.currentPin) {
      return 'Mã PIN xác thực không đúng (PIN demo: ${state.currentPin}).';
    }
    emit(
      state.copyWith(
        photoBase64: photoBase64 ?? state.photoBase64,
        photoPath: photoPath ?? state.photoPath,
        photoSizeKb: sizeKb ?? state.photoSizeKb,
        hasPhoto: true,
      ),
    );
    _persist();
    return null;
  }

  String? deletePhoto({required String pin}) {
    if (pin != state.currentPin) {
      return 'Mã PIN xác thực không đúng (PIN demo: ${state.currentPin}).';
    }
    emit(
      state.copyWith(
        clearPhotoBase64: true,
        clearPhotoPath: true,
        photoSizeKb: 0,
        hasPhoto: false,
      ),
    );
    _persist();
    return null;
  }

  int incrementTxCounter() {
    final next = state.txCounter + 1;
    emit(state.copyWith(txCounter: next));
    _persist();
    return next;
  }
}
