import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_secure_session_storage.dart';
import 'package:student_card_mobile/core/storage/secure_session_storage.dart';
import 'package:student_card_mobile/core/storage/stored_session_data.dart';
import 'package:student_card_mobile/features/auth/data/auth_login_dto.dart';
import 'package:student_card_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:student_card_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_state.dart';

export 'package:student_card_mobile/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    AuthRepository? repository,
    SessionStore? sessionStore,
    SecureSessionStorage? secureStorage,
    AppCacheStorage? cacheStorage,
  }) : _repository = repository ?? const AuthRepositoryImpl(),
       _sessionStore = sessionStore ?? SessionStore(),
       _secureStorage = secureStorage ?? InMemorySecureSessionStorage(),
       _cacheStorage = cacheStorage ?? InMemoryAppCacheStorage(),
       super(AuthState.initial()) {
    _sessionStore.addListener(_onSessionStoreChanged);
  }

  final AuthRepository _repository;
  final SessionStore _sessionStore;
  final SecureSessionStorage _secureStorage;
  final AppCacheStorage _cacheStorage;

  void _onSessionStoreChanged() {
    if (isClosed) return;
    if (state.mustChangePin != _sessionStore.mustChangePin) {
      unawaited(
        _secureStorage.writeMustChangePin(value: _sessionStore.mustChangePin),
      );
      emit(state.copyWith(mustChangePin: _sessionStore.mustChangePin));
    }
  }

  @override
  Future<void> close() {
    _sessionStore.removeListener(_onSessionStoreChanged);
    return super.close();
  }

  Future<void> restoreSession() async {
    final stored = await _secureStorage.readSession();
    if (isClosed) return;
    if (!stored.hasValidSession) {
      emit(
        state.copyWith(
          studentId: stored.loginIdentifier ?? state.studentId,
          rememberDevice: stored.rememberDevice,
        ),
      );
      return;
    }
    _sessionStore.saveFromLogin(
      studentId: stored.studentId!,
      cardId: stored.cardId ?? '',
      walletId: stored.walletId ?? '',
      accessToken: stored.accessToken,
      refreshToken: stored.refreshToken,
      mustChangePin: stored.mustChangePin,
    );
    emit(
      state.copyWith(
        studentId: stored.loginIdentifier ?? state.studentId,
        resolvedStudentId: stored.studentId,
        cardId: stored.cardId,
        walletId: stored.walletId,
        accessToken: stored.accessToken,
        refreshToken: stored.refreshToken,
        mustChangePin: stored.mustChangePin,
        rememberDevice: stored.rememberDevice,
        isAuthenticated: true,
        clearError: true,
      ),
    );
  }

  void toggleRememberDevice({bool? value}) {
    emit(state.copyWith(rememberDevice: value ?? !state.rememberDevice));
  }

  Future<bool> login({
    required String studentId,
    required String password,
    bool skipDelay = false,
  }) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    final trimmedId = studentId.trim();
    if (trimmedId.isEmpty || password.length < 6) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Vui lòng nhập MSSV/Email và mật khẩu tối thiểu 6 ký tự.',
        ),
      );
      return false;
    }

    final result = await _repository.login(
      identifier: trimmedId,
      password: password,
      skipDelay: skipDelay,
    );
    if (isClosed) return false;
    if (!result.isSuccess || result.data == null) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: result.errorMessage ?? 'Đăng nhập thất bại.',
        ),
      );
      return false;
    }
    _applySession(result.data!, loginIdentifier: trimmedId);
    return true;
  }

  Future<bool> loginWithBiometricOrNfc({bool skipDelay = false}) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    final stored = await _secureStorage.readSession();
    final result = await _repository.loginWithBiometricOrNfc(
      fallbackIdentifier: state.studentId,
      refreshToken: stored.refreshToken ?? state.refreshToken,
      skipDelay: skipDelay,
    );
    if (isClosed) return false;
    if (!result.isSuccess || result.data == null) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: result.errorMessage ?? 'Xác thực sinh trắc học thất bại.',
        ),
      );
      return false;
    }
    _applySession(result.data!, loginIdentifier: state.studentId);
    return true;
  }

  Future<String> requestPasswordReset(String email) async {
    final result = await _repository.requestPasswordReset(email.trim());
    if (!result.isSuccess) {
      throw StateError(result.errorMessage ?? 'Không thể gửi yêu cầu.');
    }
    return result.data ?? '';
  }

  void applyLoginResponse(AuthLoginResponseDto dto, {String? loginIdentifier}) {
    _applySession(dto, loginIdentifier: loginIdentifier);
  }

  void clearMustChangePin() {
    _sessionStore.setMustChangePin(value: false);
    unawaited(_secureStorage.writeMustChangePin(value: false));
    emit(state.copyWith(mustChangePin: false));
  }

  void logout() {
    final refreshToken = _sessionStore.refreshToken;
    unawaited(_repository.logout(refreshToken));
    _sessionStore.clear();
    unawaited(_secureStorage.clearSession());
    unawaited(_cacheStorage.clearAll());
    emit(
      state.copyWith(
        isAuthenticated: false,
        isLoading: false,
        clearError: true,
        clearSession: true,
      ),
    );
  }

  void _applySession(
    AuthLoginResponseDto dto, {
    String? loginIdentifier,
  }) {
    final effectiveLoginId = loginIdentifier ?? state.studentId;
    _sessionStore.saveFromLogin(
      studentId: dto.studentId,
      cardId: dto.cardId,
      walletId: dto.walletId,
      accessToken: dto.accessToken,
      refreshToken: dto.refreshToken,
      mustChangePin: dto.mustChangePin,
    );
    if (state.rememberDevice) {
      unawaited(
        _secureStorage.writeSession(
          StoredSessionData(
            studentId: dto.studentId,
            cardId: dto.cardId,
            walletId: dto.walletId,
            accessToken: dto.accessToken,
            refreshToken: dto.refreshToken,
            loginIdentifier: effectiveLoginId,
            mustChangePin: dto.mustChangePin,
            rememberDevice: true,
          ),
        ),
      );
    } else {
      unawaited(_secureStorage.clearSession());
    }
    emit(
      state.copyWith(
        studentId: effectiveLoginId,
        resolvedStudentId: dto.studentId,
        cardId: dto.cardId,
        walletId: dto.walletId,
        accessToken: dto.accessToken,
        refreshToken: dto.refreshToken,
        mustChangePin: dto.mustChangePin,
        isLoading: false,
        isAuthenticated: true,
        clearError: true,
      ),
    );
  }
}
