import 'package:student_card_mobile/core/storage/stored_session_data.dart';

abstract class SecureSessionStorage {
  Future<StoredSessionData> readSession();

  Future<void> writeSession(StoredSessionData data);

  Future<void> writeMustChangePin({required bool value});

  Future<void> clearSession();
}
