import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_secure_session_storage.dart';
import 'package:student_card_mobile/core/storage/secure_session_storage.dart';
import 'package:student_card_mobile/core/storage/stored_session_data.dart';
import 'package:student_card_mobile/features/auth/data/auth_login_dto.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_state.dart';

export 'package:student_card_mobile/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    SessionStore? sessionStore,
    SecureSessionStorage? secureStorage,
    AppCacheStorage? cacheStorage,
  }) : _sessionStore = sessionStore ?? SessionStore(),
       _secureStorage = secureStorage ?? InMemorySecureSessionStorage(),
       _cacheStorage = cacheStorage ?? InMemoryAppCacheStorage(),
       super(const AuthState()) {
    _sessionStore.addListener(_onSessionStoreChanged);
  }

  final SessionStore _sessionStore;
  final SecureSessionStorage _secureStorage;
  final AppCacheStorage _cacheStorage;

  void _onSessionStoreChanged() {
    if (isClosed) return;
    if (state.mustChangePin != _sessionStore.mustChangePin) {
      unawaited(_secureStorage.writeMustChangePin(value: _sessionStore.mustChangePin));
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
    if (!skipDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    if (isClosed) return false;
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
    final dto = AuthLoginResponseDto.fromJson(<String, dynamic>{
      'access_token': 'demo_access_token',
      'refresh_token': 'demo_refresh_token',
      'student_id': _resolveStudentCode(trimmedId),
      'card_id': 'card-sv20260001',
      'wallet_id': 'wallet-sv20260001',
      'must_change_pin': false,
    });
    _applySession(dto, loginIdentifier: trimmedId);
    return true;
  }

  Future<bool> loginWithBiometricOrNfc({bool skipDelay = false}) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    if (!skipDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    if (isClosed) return false;
    final dto = AuthLoginResponseDto.fromJson(<String, dynamic>{
      'access_token': 'demo_access_token',
      'refresh_token': 'demo_refresh_token',
      'student_id': _resolveStudentCode(state.studentId),
      'card_id': 'card-sv20260001',
      'wallet_id': 'wallet-sv20260001',
      'must_change_pin': false,
    });
    _applySession(dto, loginIdentifier: state.studentId);
    return true;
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

  String _resolveStudentCode(String identifier) {
    final lower = identifier.trim().toLowerCase();
    if (lower.startsWith('sv') && lower.contains('@')) {
      return lower.split('@').first.toUpperCase();
    }
    return identifier.trim().toUpperCase();
  }
}
