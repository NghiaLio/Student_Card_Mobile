import 'package:student_card_mobile/core/storage/app_cache_storage.dart';

class InMemoryAppCacheStorage implements AppCacheStorage {
  final Map<String, Map<String, dynamic>> _store =
      <String, Map<String, dynamic>>{};

  @override
  Future<void> init() async {}

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final value = _store[key];
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> value) async {
    _store[key] = Map<String, dynamic>.from(value);
  }

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clearAll() async {
    _store.clear();
  }
}
