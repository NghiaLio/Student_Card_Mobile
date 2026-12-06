import 'dart:convert';
import 'dart:typed_data';

abstract final class Base64ImageHelper {
  static Uint8List? tryDecode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final normalized = raw.contains(',') ? raw.split(',').last : raw;
      return base64Decode(normalized.trim());
    } on FormatException {
      return null;
    }
  }
}
