import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/error/api_exception.dart';
import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/features/auth/data/auth_login_dto.dart';
import 'package:student_card_mobile/features/auth/data/datasources/local/auth_local_datasource.dart';
import 'package:student_card_mobile/features/auth/data/datasources/remote/auth_remote_datasource.dart';
import 'package:student_card_mobile/features/auth/domain/entities/auth_session_entity.dart';
import 'package:student_card_mobile/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    AuthRemoteDataSource? remoteDataSource,
    AuthLocalDataSource? localDataSource,
  }) : _remote = remoteDataSource,
       _local = localDataSource ?? AuthLocalDataSource();

  final AuthRemoteDataSource? _remote;
  final AuthLocalDataSource _local;

  @override
  Future<AuthSessionEntity?> restoreSession() => _local.readRestoredSession();

  @override
  Future<ApiResult<AuthSessionEntity>> login({
    required String identifier,
    required String password,
    required bool rememberDevice,
    bool skipDelay = false,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        final dto = await _remote.login(
          identifier: identifier,
          password: password,
        );
        final entity = _toEntity(
          dto,
          loginIdentifier: identifier,
          rememberDevice: rememberDevice,
        );
        await _local.saveSession(entity);
        return ApiResult<AuthSessionEntity>.success(entity);
      } on ApiException catch (e) {
        return ApiResult<AuthSessionEntity>.failure(e.message, code: e.code);
      }
    }

    if (!skipDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    final dto = AuthLoginResponseDto.fromJson(<String, dynamic>{
      'access_token': 'demo_access_token',
      'refresh_token': 'demo_refresh_token',
      'student_id': _resolveStudentCode(identifier),
      'card_id': 'card-sv20260001',
      'wallet_id': 'wallet-sv20260001',
      'must_change_pin': false,
    });
    final entity = _toEntity(
      dto,
      loginIdentifier: identifier,
      rememberDevice: rememberDevice,
    );
    await _local.saveSession(entity);
    return ApiResult<AuthSessionEntity>.success(entity);
  }

  @override
  Future<ApiResult<AuthSessionEntity>> loginWithBiometricOrNfc({
    required String fallbackIdentifier,
    required bool rememberDevice,
    String? refreshToken,
    bool skipDelay = false,
  }) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        final storedToken = await _local.readRefreshToken();
        final dto = await _remote.loginWithBiometricOrNfc(
          refreshToken: storedToken ?? refreshToken ?? '',
        );
        final entity = _toEntity(
          dto,
          loginIdentifier: fallbackIdentifier,
          rememberDevice: rememberDevice,
        );
        await _local.saveSession(entity);
        return ApiResult<AuthSessionEntity>.success(entity);
      } on ApiException catch (e) {
        return ApiResult<AuthSessionEntity>.failure(e.message, code: e.code);
      }
    }

    if (!skipDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    final dto = AuthLoginResponseDto.fromJson(<String, dynamic>{
      'access_token': 'demo_access_token',
      'refresh_token': 'demo_refresh_token',
      'student_id': _resolveStudentCode(fallbackIdentifier),
      'card_id': 'card-sv20260001',
      'wallet_id': 'wallet-sv20260001',
      'must_change_pin': false,
    });
    final entity = _toEntity(
      dto,
      loginIdentifier: fallbackIdentifier,
      rememberDevice: rememberDevice,
    );
    await _local.saveSession(entity);
    return ApiResult<AuthSessionEntity>.success(entity);
  }

  @override
  Future<void> saveSession(AuthSessionEntity session) =>
      _local.saveSession(session);

  @override
  Future<void> writeMustChangePin({required bool value}) =>
      _local.writeMustChangePin(value: value);

  @override
  Future<ApiResult<String>> requestPasswordReset(String email) async {
    if (!ApiConfig.useMockApi && _remote != null) {
      try {
        final msg = await _remote.requestPasswordReset(email);
        return ApiResult<String>.success(msg);
      } on ApiException catch (e) {
        return ApiResult<String>.failure(e.message, code: e.code);
      }
    }
    return ApiResult<String>.success(
      'Đã gửi hướng dẫn khôi phục tới $email',
    );
  }

  @override
  Future<void> logout(String? refreshToken) async {
    if (!ApiConfig.useMockApi &&
        _remote != null &&
        refreshToken != null &&
        refreshToken.isNotEmpty) {
      try {
        await _remote.logout(refreshToken);
      } on Object {
        // Best-effort token revocation on logout.
      }
    }
    await _local.clearAll();
  }

  AuthSessionEntity _toEntity(
    AuthLoginResponseDto dto, {
    required String loginIdentifier,
    required bool rememberDevice,
  }) => AuthSessionEntity(
    accessToken: dto.accessToken,
    refreshToken: dto.refreshToken,
    studentId: dto.studentId,
    cardId: dto.cardId,
    walletId: dto.walletId,
    mustChangePin: dto.mustChangePin,
    studentName: dto.studentName,
    loginIdentifier: loginIdentifier,
    rememberDevice: rememberDevice,
  );

  String _resolveStudentCode(String identifier) {
    final lower = identifier.trim().toLowerCase();
    if (lower.startsWith('sv') && lower.contains('@')) {
      return lower.split('@').first.toUpperCase();
    }
    return identifier.trim().toUpperCase();
  }
}
