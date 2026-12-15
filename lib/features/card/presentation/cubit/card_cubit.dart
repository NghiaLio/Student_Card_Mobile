import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/features/card/data/repositories/card_repository_impl.dart';
import 'package:student_card_mobile/features/card/domain/card_pin_validator.dart';
import 'package:student_card_mobile/features/card/domain/entities/card_entity.dart';
import 'package:student_card_mobile/features/card/domain/repositories/card_repository.dart';
import 'package:student_card_mobile/features/card/presentation/cubit/card_state.dart';

export 'package:student_card_mobile/features/card/presentation/cubit/card_state.dart';

class CardCubit extends Cubit<CardState> {
  CardCubit({
    CardRepository? repository,
    SessionStore? sessionStore,
  }) : _repository = repository ?? CardRepositoryImpl(),
       _sessionStore = sessionStore ?? SessionStore(),
       super(CardState.initial());

  final CardRepository _repository;
  final SessionStore _sessionStore;

  Future<void> restoreFromCache() async {
    final cached = await _repository.readCachedCard();
    if (cached == null || isClosed) return;
    applyEntity(cached);
  }

  Future<void> loadCard() async {
    if (ApiConfig.useMockApi) return;
    final result = await _repository.readCard();
    if (isClosed) return;
    if (!result.isSuccess || result.data == null) {
      emit(state.copyWith(errorMessage: result.errorMessage));
      return;
    }
    applyEntity(result.data!);
  }

  String? get activeCardPinSession =>
      _sessionStore.getValidCardPinSession(state.cardId);

  Duration? get cardPinSessionRemaining =>
      _sessionStore.getCardPinSessionRemaining(state.cardId);

  void clearCardPinSession() => _sessionStore.clearCardPinSession();

  void clearError() {
    if (state.errorMessage != null) {
      emit(state.copyWith(clearError: true));
    }
  }

  Future<Map<String, dynamic>?> fetchPaymentQr() async {
    if (ApiConfig.useMockApi) return null;
    final result = await _repository.generatePaymentQr();
    return result.isSuccess ? result.data : null;
  }

  void _persist() {
    unawaited(_repository.saveCachedCard(state.toEntity()));
  }

  void applyEntity(CardEntity entity) {
    emit(state.copyFromEntity(entity));
    _sessionStore.setMustChangePin(value: entity.mustChangePin);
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
      emit(state.copyWith(mustChangePin: true, lastPinErrorCode: '9A0D'));
      _persist();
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
    _persist();
  }

  Future<bool> verifyPin(String pin) async {
    if (state.mustChangePin) {
      emit(state.copyWith(lastPinErrorCode: '9A0D'));
      return false;
    }
    if (!ApiConfig.useMockApi) {
      final outcome = await _repository.verifyPin(pin);
      if (isClosed) return false;
      if (outcome.verified) {
        _sessionStore.saveCardPinSession(cardId: state.cardId, pin: pin);
        emit(
          state.copyWith(
            remainingPinAttempts: 9,
            clearPinLock: true,
            clearPinErrorCode: true,
          ),
        );
        _persist();
        return true;
      }
      if (outcome.mustChangePin) {
        _sessionStore.clearCardPinSession();
        markMustChangePin(errorCode: outcome.errorCode ?? '9A0D');
        return false;
      }
      _sessionStore.clearCardPinSession();
      handlePinErrorCode(
        outcome.errorCode ?? 'INVALID_PIN',
        remainingAttempts: outcome.remainingAttempts,
        lockMinutes: outcome.lockMinutes,
      );
      return false;
    }

    if (state.remainingPinAttempts <= 0) {
      return false;
    }
    if (pin == state.currentPin) {
      _sessionStore.saveCardPinSession(cardId: state.cardId, pin: pin);
      emit(
        state.copyWith(
          remainingPinAttempts: 9,
          clearPinLock: true,
          clearPinErrorCode: true,
        ),
      );
      return true;
    }
    _sessionStore.clearCardPinSession();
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

  Future<String?> changePin({
    required String currentPin,
    required String newPin,
    required String confirmPin,
  }) async {
    final validationError = CardPinValidator.validateChangePin(
      currentPin: currentPin,
      newPin: newPin,
      confirmPin: confirmPin,
      expectedPin: state.currentPin,
    );
    if (validationError != null) return validationError;

    if (!ApiConfig.useMockApi) {
      final result = await _repository.changePin(
        oldPin: currentPin,
        newPin: newPin,
      );
      if (isClosed) return null;
      if (!result.isSuccess) {
        return result.errorMessage ?? 'Không thể đổi mã PIN.';
      }
    }

    _sessionStore
      ..setMustChangePin(value: false)
      ..saveCardPinSession(cardId: state.cardId, pin: newPin);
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

  Future<String?> updateProfile({
    required String email,
    required String className,
    required String major,
    required String pin,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedClass = className.trim();
    final trimmedMajor = major.trim();
    final validationError = CardPinValidator.validateProfile(
      email: trimmedEmail,
      className: trimmedClass,
      major: trimmedMajor,
      pin: pin,
      expectedPin: state.currentPin,
    );
    if (validationError != null) return validationError;
    if (!ApiConfig.useMockApi) {
      final result = await _repository.updateProfile(
        pin: pin,
        email: trimmedEmail,
        className: trimmedClass,
        major: trimmedMajor,
      );
      if (isClosed) return null;
      if (!result.isSuccess) {
        _sessionStore.clearCardPinSession();
        return result.errorMessage ?? 'Không thể cập nhật hồ sơ thẻ.';
      }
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

  Future<String?> updatePhoto({
    required String pin,
    String? photoBase64,
    String? photoPath,
    double? sizeKb,
  }) async {
    if (ApiConfig.useMockApi && pin != state.currentPin) {
      return 'Mã PIN xác thực không đúng (PIN demo: ${state.currentPin}).';
    }
    var resolvedSizeKb = sizeKb ?? state.photoSizeKb;
    if (!ApiConfig.useMockApi) {
      final payload = photoBase64 ?? state.photoBase64 ?? '';
      final result = await _repository.updatePhoto(
        pin: pin,
        photoBase64: payload,
      );
      if (isClosed) return null;
      if (!result.isSuccess) {
        _sessionStore.clearCardPinSession();
        return result.errorMessage ?? 'Không thể cập nhật ảnh thẻ.';
      }
      if ((result.data ?? 0) > 0) {
        resolvedSizeKb = result.data! / 1024;
      }
    }
    emit(
      state.copyWith(
        photoBase64: photoBase64 ?? state.photoBase64,
        photoPath: photoPath ?? state.photoPath,
        photoSizeKb: resolvedSizeKb,
        hasPhoto: true,
      ),
    );
    _persist();
    return null;
  }

  Future<String?> deletePhoto({required String pin}) async {
    if (ApiConfig.useMockApi && pin != state.currentPin) {
      return 'Mã PIN xác thực không đúng (PIN demo: ${state.currentPin}).';
    }
    if (!ApiConfig.useMockApi) {
      final result = await _repository.deletePhoto(pin: pin);
      if (isClosed) return null;
      if (!result.isSuccess) {
        _sessionStore.clearCardPinSession();
        return result.errorMessage ?? 'Không thể xóa ảnh thẻ.';
      }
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
