import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:student_card_mobile/features/auth/domain/entities/auth_session_entity.dart';
import 'package:student_card_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:student_card_mobile/features/auth/presentation/cubit/auth_state.dart';

export 'package:student_card_mobile/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    AuthRepository? repository,
    SessionStore? sessionStore,
  }) : _repository = repository ?? AuthRepositoryImpl(),
       _sessionStore = sessionStore ?? SessionStore(),
       super(AuthState.initial()) {
    _sessionStore.addListener(_onSessionStoreChanged);
  }

  final AuthRepository _repository;
  final SessionStore _sessionStore;

  void _onSessionStoreChanged() {
    if (isClosed) return;
    if (state.isAuthenticated && !_sessionStore.hasSession) {
      unawaited(_repository.logout(null));
      emit(
        state.copyWith(
          isAuthenticated: false,
          clearSession: true,
          clearError: true,
        ),
      );
      return;
    }
    if (state.isAuthenticated &&
        _sessionStore.hasSession &&
        (state.accessToken != _sessionStore.accessToken ||
            state.refreshToken != _sessionStore.refreshToken)) {
      final nextAccess = _sessionStore.accessToken ?? '';
      final nextRefresh = _sessionStore.refreshToken ?? '';
      emit(
        state.copyWith(
          accessToken: nextAccess,
          refreshToken: nextRefresh,
          mustChangePin: _sessionStore.mustChangePin,
        ),
      );
      unawaited(
        _repository.saveSession(
          AuthSessionEntity(
            accessToken: nextAccess,
            refreshToken: nextRefresh,
            studentId: _sessionStore.studentId ?? state.resolvedStudentId ?? '',
            cardId: _sessionStore.cardId ?? state.cardId ?? '',
            walletId: _sessionStore.walletId ?? state.walletId ?? '',
            studentName: state.studentName,
            mustChangePin: _sessionStore.mustChangePin,
            loginIdentifier: state.studentId,
            rememberDevice: state.rememberDevice,
          ),
        ),
      );
      return;
    }
    if (state.mustChangePin != _sessionStore.mustChangePin) {
      unawaited(
        _repository.writeMustChangePin(value: _sessionStore.mustChangePin),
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
    final stored = await _repository.restoreSession();
    if (isClosed || stored == null) return;
    if (stored.studentId.isEmpty || stored.accessToken.isEmpty) {
      emit(
        state.copyWith(
          studentId: stored.loginIdentifier ?? state.studentId,
          rememberDevice: stored.rememberDevice,
        ),
      );
      return;
    }
    _sessionStore.saveFromLogin(
      studentId: stored.studentId,
      cardId: stored.cardId,
      walletId: stored.walletId,
      accessToken: stored.accessToken,
      refreshToken: stored.refreshToken,
      mustChangePin: stored.mustChangePin,
    );
    emit(
      state.copyWith(
        studentId: stored.loginIdentifier ?? state.studentId,
        resolvedStudentId: stored.studentId,
        studentName: stored.studentName,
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
      rememberDevice: state.rememberDevice,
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
    final result = await _repository.loginWithBiometricOrNfc(
      fallbackIdentifier: state.studentId,
      rememberDevice: state.rememberDevice,
      refreshToken: state.refreshToken,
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

  void applySessionEntity(
    AuthSessionEntity session, {
    String? loginIdentifier,
  }) {
    unawaited(_repository.saveSession(session));
    _applySession(session, loginIdentifier: loginIdentifier);
  }

  void clearMustChangePin() {
    emit(state.copyWith(mustChangePin: false));
    _sessionStore.setMustChangePin(value: false);
    unawaited(_repository.writeMustChangePin(value: false));
  }

  void logout() {
    final refreshToken = _sessionStore.refreshToken;
    unawaited(_repository.logout(refreshToken));
    emit(
      state.copyWith(
        isAuthenticated: false,
        isLoading: false,
        clearError: true,
        clearSession: true,
      ),
    );
    _sessionStore.clear();
  }

  void _applySession(
    AuthSessionEntity session, {
    String? loginIdentifier,
  }) {
    final effectiveLoginId = loginIdentifier ?? state.studentId;
    emit(
      state.copyWith(
        studentId: effectiveLoginId,
        resolvedStudentId: session.studentId,
        studentName: session.studentName,
        cardId: session.cardId,
        walletId: session.walletId,
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
        mustChangePin: session.mustChangePin,
        isLoading: false,
        isAuthenticated: true,
        clearError: true,
      ),
    );
    _sessionStore.saveFromLogin(
      studentId: session.studentId,
      cardId: session.cardId,
      walletId: session.walletId,
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      mustChangePin: session.mustChangePin,
    );
  }
}
