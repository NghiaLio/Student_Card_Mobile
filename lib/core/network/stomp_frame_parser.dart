import 'dart:convert';

import 'package:student_card_mobile/core/logging/app_logger.dart';

typedef StompMessageFrame = ({
  String? destination,
  Map<String, dynamic> body,
});

/// Parses and formats STOMP 1.2 protocol frames.
abstract final class StompFrameParser {
  static List<StompMessageFrame> parseMessages(String raw) {
    final results = <StompMessageFrame>[];
    for (final chunk in raw.split('\x00')) {
      final trimmed = chunk.replaceAll('\r\n', '\n').trimLeft();
      if (trimmed.isEmpty) continue;
      final splitIdx = trimmed.indexOf('\n\n');
      final headerBlock = splitIdx >= 0
          ? trimmed.substring(0, splitIdx)
          : trimmed;
      final headerLines = headerBlock.split('\n');
      final command = headerLines.first.trim().toUpperCase();
      if (command != 'MESSAGE') continue;

      String? destination;
      for (final line in headerLines.skip(1)) {
        final colonIdx = line.indexOf(':');
        if (colonIdx <= 0) continue;
        if (line.substring(0, colonIdx).trim().toLowerCase() == 'destination') {
          destination = line.substring(colonIdx + 1).trim();
        }
      }

      final body = splitIdx >= 0 ? trimmed.substring(splitIdx + 2).trim() : '';
      if (body.isEmpty) continue;
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic>) {
          results.add((destination: destination, body: decoded));
        } else if (decoded is Map) {
          results.add((
            destination: destination,
            body: Map<String, dynamic>.from(decoded),
          ));
        }
      } on Object catch (e) {
        AppLogger.root.w('STOMP message JSON parse failed: $e');
      }
    }
    return results;
  }

  static String encodeFrame({
    required String command,
    required Map<String, String> headers,
  }) {
    final buffer = StringBuffer()..writeln(command);
    for (final entry in headers.entries) {
      buffer.writeln('${entry.key}:${entry.value}');
    }
    buffer
      ..writeln()
      ..write('\x00');
    return buffer.toString();
  }
}
