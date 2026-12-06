import 'dart:convert';
import 'dart:typed_data';

class PreparedCardPhoto {
  const PreparedCardPhoto({
    required this.path,
    required this.bytes,
    required this.base64,
    required this.sizeKb,
  });

  factory PreparedCardPhoto.fromBytes({
    required String path,
    required Uint8List bytes,
  }) {
    return PreparedCardPhoto(
      path: path,
      bytes: bytes,
      base64: base64Encode(bytes),
      sizeKb: (bytes.length / 1024).clamp(1.0, 14.9),
    );
  }

  final String path;
  final Uint8List bytes;
  final String base64;
  final double sizeKb;
}
