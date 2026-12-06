import 'package:student_card_mobile/core/storage/secure_session_storage.dart';
import 'package:student_card_mobile/core/storage/stored_session_data.dart';

class InMemorySecureSessionStorage implements SecureSessionStorage {
  StoredSessionData _data = const StoredSessionData(
    studentId: null,
    cardId: null,
    walletId: null,
    accessToken: null,
    refreshToken: null,
    loginIdentifier: null,
    mustChangePin: false,
    rememberDevice: true,
  );

  @override
  Future<StoredSessionData> readSession() async => _data;

  @override
  Future<void> writeSession(StoredSessionData data) async {
    _data = data;
  }

  @override
  Future<void> writeMustChangePin({required bool value}) async {
    _data = StoredSessionData(
      studentId: _data.studentId,
      cardId: _data.cardId,
      walletId: _data.walletId,
      studentName: _data.studentName,
      accessToken: _data.accessToken,
      refreshToken: _data.refreshToken,
      loginIdentifier: _data.loginIdentifier,
      mustChangePin: value,
      rememberDevice: _data.rememberDevice,
    );
  }

  @override
  Future<void> clearSession() async {
    _data = StoredSessionData(
      studentId: null,
      cardId: null,
      walletId: null,
      accessToken: null,
      refreshToken: null,
      loginIdentifier: _data.loginIdentifier,
      mustChangePin: false,
      rememberDevice: _data.rememberDevice,
    );
  }
}
