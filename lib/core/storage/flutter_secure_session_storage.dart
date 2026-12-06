import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:student_card_mobile/core/storage/secure_session_storage.dart';
import 'package:student_card_mobile/core/storage/stored_session_data.dart';

class FlutterSecureSessionStorage implements SecureSessionStorage {
  FlutterSecureSessionStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _kAccessToken = 'session_access_token';
  static const String _kRefreshToken = 'session_refresh_token';
  static const String _kStudentId = 'session_student_id';
  static const String _kCardId = 'session_card_id';
  static const String _kWalletId = 'session_wallet_id';
  static const String _kStudentName = 'session_student_name';
  static const String _kLoginIdentifier = 'session_login_identifier';
  static const String _kMustChangePin = 'session_must_change_pin';
  static const String _kRememberDevice = 'session_remember_device';

  final FlutterSecureStorage _storage;

  @override
  Future<StoredSessionData> readSession() async {
    final values = await _storage.readAll();
    return StoredSessionData(
      studentId: values[_kStudentId],
      cardId: values[_kCardId],
      walletId: values[_kWalletId],
      studentName: values[_kStudentName],
      accessToken: values[_kAccessToken],
      refreshToken: values[_kRefreshToken],
      loginIdentifier: values[_kLoginIdentifier],
      mustChangePin: values[_kMustChangePin] == 'true',
      rememberDevice: values[_kRememberDevice] != 'false',
    );
  }

  @override
  Future<void> writeSession(StoredSessionData data) async {
    await Future.wait(<Future<void>>[
      _writeOrDelete(_kStudentId, data.studentId),
      _writeOrDelete(_kCardId, data.cardId),
      _writeOrDelete(_kWalletId, data.walletId),
      _writeOrDelete(_kStudentName, data.studentName),
      _writeOrDelete(_kAccessToken, data.accessToken),
      _writeOrDelete(_kRefreshToken, data.refreshToken),
      _writeOrDelete(_kLoginIdentifier, data.loginIdentifier),
      _storage.write(
        key: _kMustChangePin,
        value: data.mustChangePin.toString(),
      ),
      _storage.write(
        key: _kRememberDevice,
        value: data.rememberDevice.toString(),
      ),
    ]);
  }

  @override
  Future<void> writeMustChangePin({required bool value}) {
    return _storage.write(key: _kMustChangePin, value: value.toString());
  }

  @override
  Future<void> clearSession() async {
    await Future.wait(<Future<void>>[
      _storage.delete(key: _kAccessToken),
      _storage.delete(key: _kRefreshToken),
      _storage.delete(key: _kStudentId),
      _storage.delete(key: _kCardId),
      _storage.delete(key: _kWalletId),
      _storage.delete(key: _kStudentName),
      _storage.delete(key: _kMustChangePin),
    ]);
  }

  Future<void> _writeOrDelete(String key, String? value) {
    if (value == null || value.isEmpty) {
      return _storage.delete(key: key);
    }
    return _storage.write(key: key, value: value);
  }
}
