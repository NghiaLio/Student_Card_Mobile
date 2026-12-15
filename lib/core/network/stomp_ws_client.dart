import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/logging/app_logger.dart';
import 'package:student_card_mobile/core/network/session_store.dart';

/// Lightweight STOMP 1.2 over WebSocket client matching `StompBroker` on BE.
class StompWsClient {
  StompWsClient({required SessionStore sessionStore})
    : _sessionStore = sessionStore;

  final SessionStore _sessionStore;
  WebSocket? _socket;
  StreamSubscription<dynamic>? _subscription;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  static Uri buildWebSocketUri({String? baseUrl}) {
    final base = Uri.parse(baseUrl ?? ApiConfig.baseUrl);
    final scheme = base.scheme == 'https' ? 'wss' : 'ws';
    final normalizedPath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    return base.replace(scheme: scheme, path: '$normalizedPath/ws');
  }

  /// Extracts decoded JSON maps from raw STOMP frames containing `MESSAGE`.
  static List<Map<String, dynamic>> parseMessageBodies(String raw) {
    final results = <Map<String, dynamic>>[];
    for (final chunk in raw.split('\x00')) {
      final trimmed = chunk.replaceAll('\r\n', '\n').trimLeft();
      if (trimmed.isEmpty) continue;
      final splitIdx = trimmed.indexOf('\n\n');
      final headerBlock = splitIdx >= 0
          ? trimmed.substring(0, splitIdx)
          : trimmed;
      final command = headerBlock.split('\n').first.trim().toUpperCase();
      if (command != 'MESSAGE') continue;
      final body = splitIdx >= 0 ? trimmed.substring(splitIdx + 2).trim() : '';
      if (body.isEmpty) continue;
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map<String, dynamic>) {
          results.add(decoded);
        } else if (decoded is Map) {
          results.add(Map<String, dynamic>.from(decoded));
        }
      } on Object catch (e) {
        AppLogger.root.w('STOMP message JSON parse failed: $e');
      }
    }
    return results;
  }

  Future<void> connectAndSubscribe({
    required String destination,
    required void Function(Map<String, dynamic> payload) onMessage,
    void Function()? onConnected,
    void Function(Object error)? onError,
    void Function()? onDone,
  }) async {
    await disconnect();
    final uri = buildWebSocketUri();
    final token = _sessionStore.accessToken;
    final headers = <String, dynamic>{
      'ngrok-skip-browser-warning': 'true',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    try {
      final socket = await WebSocket.connect(uri.toString(), headers: headers);
      _socket = socket;

      _subscription = socket.listen(
        (dynamic data) {
          final text = data is List<int>
              ? utf8.decode(data)
              : data.toString();
          if (text.contains('CONNECTED\n') || text.contains('CONNECTED\r\n')) {
            _isConnected = true;
            _sendFrame(
              command: 'SUBSCRIBE',
              headers: <String, String>{
                'id': 'sub-0',
                'destination': destination,
              },
            );
            onConnected?.call();
          }
          parseMessageBodies(text).forEach(onMessage);
        },
        onError: (Object err) {
          _isConnected = false;
          onError?.call(err);
        },
        onDone: () {
          _isConnected = false;
          onDone?.call();
        },
      );

      _sendFrame(
        command: 'CONNECT',
        headers: <String, String>{
          'accept-version': '1.2',
          'heart-beat': '10000,10000',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      );
    } on Object catch (e) {
      _isConnected = false;
      onError?.call(e);
    }
  }

  void _sendFrame({
    required String command,
    required Map<String, String> headers,
  }) {
    final socket = _socket;
    if (socket == null) return;
    final buffer = StringBuffer()..writeln(command);
    for (final entry in headers.entries) {
      buffer.writeln('${entry.key}:${entry.value}');
    }
    buffer
      ..writeln()
      ..write('\x00');
    socket.add(buffer.toString());
  }

  Future<void> disconnect() async {
    _isConnected = false;
    await _subscription?.cancel();
    _subscription = null;
    final socket = _socket;
    _socket = null;
    if (socket != null) {
      try {
        _sendDisconnectFrame(socket);
        await socket.close();
      } on Object catch (_) {}
    }
  }

  void _sendDisconnectFrame(WebSocket socket) {
    try {
      socket.add('DISCONNECT\n\n\x00');
    } on Object catch (_) {}
  }
}
