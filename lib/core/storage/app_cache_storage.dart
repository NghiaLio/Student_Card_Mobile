abstract class AppCacheStorage {
  Future<void> init();

  Future<Map<String, dynamic>?> readJson(String key);

  Future<void> writeJson(String key, Map<String, dynamic> value);

  Future<void> delete(String key);

  Future<void> clearAll();
}
