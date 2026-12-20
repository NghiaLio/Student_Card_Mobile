import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

abstract final class ApiLogFormatter {
  static String shortPath(Uri uri) =>
      uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;

  static int elapsedMs(RequestOptions options) {
    final start = options.extra['_startMs'];
    return start is int ? DateTime.now().millisecondsSinceEpoch - start : 0;
  }

  static String formatPayload(Object? data) {
    if (data == null) return '';
    if (data is FormData) {
      return 'FormData(files: ${data.files.length}, fields: ${data.fields.length})';
    }
    if (data is Uint8List) {
      return 'Binary(${data.length} bytes)';
    }
    try {
      final encoded = jsonEncode(_sanitize(data));
      if (encoded == '{}' || encoded == '[]' || encoded == '""') return '';
      return encoded.length > 600
          ? '${encoded.substring(0, 600)}...(${encoded.length} chars)'
          : encoded;
    } on Object {
      return data.toString();
    }
  }

  static Object? _sanitize(Object? value) {
    if (value is Map) {
      return <String, Object?>{
        for (final entry in value.entries)
          entry.key.toString(): _sanitizeField(
            entry.key.toString(),
            entry.value,
          ),
      };
    }
    if (value is List) return value.map(_sanitize).toList();
    if (value is String && value.length > 300) {
      return '${value.substring(0, 120)}...(${value.length} chars)';
    }
    return value;
  }

  static Object? _sanitizeField(String key, Object? value) {
    final lower = key.toLowerCase();
    if (lower == 'password' ||
        lower == 'pin' ||
        lower == 'old_pin' ||
        lower == 'new_pin') {
      return '***';
    }
    if ((lower == 'photo_base64' || lower == 'content_base64') &&
        value is String &&
        value.length > 40) {
      return 'base64(${value.length} chars)';
    }
    return _sanitize(value);
  }
}
