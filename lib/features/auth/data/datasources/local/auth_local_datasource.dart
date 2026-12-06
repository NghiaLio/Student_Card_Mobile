import 'package:student_card_mobile/core/storage/app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_app_cache_storage.dart';
import 'package:student_card_mobile/core/storage/in_memory_secure_session_storage.dart';
import 'package:student_card_mobile/core/storage/secure_session_storage.dart';
import 'package:student_card_mobile/core/storage/stored_session_data.dart';
import 'package:student_card_mobile/features/auth/domain/entities/auth_session_entity.dart';

class AuthLocalDataSource {
  AuthLocalDataSource({
    SecureSessionStorage? secureStorage,
    AppCacheStorage? cacheStorage,
  }) : _secureStorage = secureStorage ?? InMemorySecureSessionStorage(),
       _cacheStorage = cacheStorage ?? InMemoryAppCacheStorage();

  final SecureSessionStorage _secureStorage;
  final AppCacheStorage _cacheStorage;

  Future<AuthSessionEntity?> readRestoredSession() async {
    final stored = await _secureStorage.readSession();
    if (!stored.hasValidSession) {
      return AuthSessionEntity(
        accessToken: '',
        refreshToken: '',
        studentId: '',
        cardId: '',
        walletId: '',
        mustChangePin: false,
        loginIdentifier: stored.loginIdentifier,
        rememberDevice: stored.rememberDevice,
      );
    }
    return AuthSessionEntity(
      accessToken: stored.accessToken ?? '',
      refreshToken: stored.refreshToken ?? '',
      studentId: stored.studentId ?? '',
      cardId: stored.cardId ?? '',
      walletId: stored.walletId ?? '',
      studentName: stored.studentName,
      mustChangePin: stored.mustChangePin,
      loginIdentifier: stored.loginIdentifier,
      rememberDevice: stored.rememberDevice,
    );
  }

  Future<String?> readRefreshToken() async {
    final stored = await _secureStorage.readSession();
    return stored.refreshToken;
  }

  Future<void> saveSession(AuthSessionEntity session) async {
    if (!session.rememberDevice) {
      await _secureStorage.clearSession();
      return;
    }
    await _secureStorage.writeSession(
      StoredSessionData(
        studentId: session.studentId,
        cardId: session.cardId,
        walletId: session.walletId,
        studentName: session.studentName,
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
        loginIdentifier: session.loginIdentifier,
        mustChangePin: session.mustChangePin,
        rememberDevice: true,
      ),
    );
  }

  Future<void> writeMustChangePin({required bool value}) {
    return _secureStorage.writeMustChangePin(value: value);
  }

  Future<void> clearAll() async {
    await _secureStorage.clearSession();
    await _cacheStorage.clearAll();
  }
}
