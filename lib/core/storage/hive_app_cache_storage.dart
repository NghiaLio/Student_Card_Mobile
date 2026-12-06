import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:student_card_mobile/core/storage/app_cache_storage.dart';

class HiveAppCacheStorage implements AppCacheStorage {
  static const String _boxName = 'student_card_cache';

  Box<String>? _box;

  @override
  Future<void> init() async {
    if (_box != null && _box!.isOpen) return;
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
  }

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final box = _box;
    if (box == null || !box.isOpen) return null;
    final raw = box.get(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
      return null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> value) async {
    final box = _box;
    if (box == null || !box.isOpen) return;
    await box.put(key, jsonEncode(value));
  }

  @override
  Future<void> delete(String key) async {
    final box = _box;
    if (box == null || !box.isOpen) return;
    await box.delete(key);
  }

  @override
  Future<void> clearAll() async {
    final box = _box;
    if (box == null || !box.isOpen) return;
    await box.clear();
  }
}
