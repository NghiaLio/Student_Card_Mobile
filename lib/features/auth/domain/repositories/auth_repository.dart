import 'package:student_card_mobile/core/result/api_result.dart';
import 'package:student_card_mobile/features/auth/domain/entities/auth_session_entity.dart';

/// Contract for authentication and local session persistence operations.
abstract class AuthRepository {
  /// Restores a previously saved session if valid.
  Future<AuthSessionEntity?> restoreSession();

  /// Authenticates a student with email/MSSV [identifier] and [password].
  Future<ApiResult<AuthSessionEntity>> login({
    required String identifier,
    required String password,
    required bool rememberDevice,
    bool skipDelay = false,
  });

  /// Authenticates using biometric refresh token or NFC card serial.
  Future<ApiResult<AuthSessionEntity>> loginWithBiometricOrNfc({
    required String fallbackIdentifier,
    required bool rememberDevice,
    String? refreshToken,
    bool skipDelay = false,
  });

  /// Persists [session] locally when remember-device is enabled.
  Future<void> saveSession(AuthSessionEntity session);

  /// Updates the persisted `must_change_pin` flag.
  Future<void> writeMustChangePin({required bool value});

  /// Requests a password reset link for [email].
  Future<ApiResult<String>> requestPasswordReset(String email);

  /// Revokes [refreshToken] on the backend and clears local session & cache.
  Future<void> logout(String? refreshToken);
}
