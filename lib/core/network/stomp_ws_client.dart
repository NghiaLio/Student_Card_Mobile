import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/network/stomp_frame_parser.dart';

typedef StompSocketConnector =
    Future<WebSocket> Function(String url, Map<String, dynamic> headers);

/// Lightweight STOMP 1.2 over WebSocket client matching `StompBroker` on BE.
class StompWsClient {
  StompWsClient({
    required SessionStore sessionStore,
    StompSocketConnector? connector,
    List<Duration>? reconnectBackoffs,
    Duration? heartbeatInterval,
  }) : _sessionStore = sessionStore,
       _connector =
           connector ??
           ((url, headers) => WebSocket.connect(url, headers: headers)),
       _reconnectBackoffs =
           reconnectBackoffs ??
           const <Duration>[
             Duration(seconds: 1),
             Duration(seconds: 2),
             Duration(seconds: 5),
             Duration(seconds: 10),
           ],
       _heartbeatInterval = heartbeatInterval ?? const Duration(seconds: 10);

  final SessionStore _sessionStore;
  final StompSocketConnector _connector;
  final List<Duration> _reconnectBackoffs;
  final Duration _heartbeatInterval;

  final Map<String, void Function(Map<String, dynamic>)> _listeners =
      <String, void Function(Map<String, dynamic>)>{};
  final Map<String, String> _subIds = <String, String>{};
  int _nextSubSeq = 0;

  WebSocket? _socket;
  StreamSubscription<dynamic>? _subscription;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  bool _isConnected = false;
  bool _isConnecting = false;
  bool _manualDisconnect = false;

  void Function()? _onConnected;
  void Function(Object error)? _onError;
  void Function()? _onDone;

  bool get isConnected => _isConnected;

  static Uri buildWebSocketUri({String? baseUrl}) {
    final base = Uri.parse(baseUrl ?? ApiConfig.baseUrl);
    final scheme = base.scheme == 'https' ? 'wss' : 'ws';
    final normalizedPath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    return base.replace(scheme: scheme, path: '$normalizedPath/ws');
  }

  static List<Map<String, dynamic>> parseMessageBodies(String raw) {
    return StompFrameParser.parseMessages(raw).map((m) => m.body).toList();
  }

  Future<void> connectAndSubscribe({
    required String destination,
    required void Function(Map<String, dynamic> payload) onMessage,
    void Function()? onConnected,
    void Function(Object error)? onError,
    void Function()? onDone,
  }) async {
    await disconnect();
    _onConnected = onConnected;
    _onError = onError;
    _onDone = onDone;
    await subscribe(destination: destination, onMessage: onMessage);
  }

  Future<void> subscribe({
    required String destination,
    required void Function(Map<String, dynamic> payload) onMessage,
    void Function()? onConnected,
    void Function(Object error)? onError,
  }) async {
    if (onConnected != null) _onConnected = onConnected;
    if (onError != null) _onError = onError;
    _manualDisconnect = false;
    _listeners[destination] = onMessage;
    final subId = _subIds.putIfAbsent(destination, () => 'sub-${_nextSubSeq++}');

    if (_isConnected) {
      _sendFrame(
        command: 'SUBSCRIBE',
        headers: <String, String>{'id': subId, 'destination': destination},
      );
      return;
    }
    if (!_isConnecting) {
      await _openConnection();
    }
  }

  void unsubscribe(String destination) {
    final subId = _subIds.remove(destination);
    _listeners.remove(destination);
    if (_isConnected && subId != null) {
      _sendFrame(command: 'UNSUBSCRIBE', headers: <String, String>{'id': subId});
    }
  }

  Future<void> reconnectIfNeeded() async {
    if (_listeners.isEmpty || _isConnected || _isConnecting) return;
    _manualDisconnect = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    await _openConnection();
  }

  Future<void> _openConnection() async {
    if (_isConnecting || _isConnected) return;
    _isConnecting = true;
    await _closeSocketOnly();

    final uri = buildWebSocketUri();
    final token = _sessionStore.accessToken;
    final headers = <String, dynamic>{
      'ngrok-skip-browser-warning': 'true',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    try {
      final socket = await _connector(uri.toString(), headers);
      if (_manualDisconnect) {
        await socket.close();
        _isConnecting = false;
        return;
      }
      _socket = socket;
      _subscription = socket.listen(
        _handleSocketData,
        onError: _handleSocketError,
        onDone: _handleSocketDone,
      );

      final hbMs = _heartbeatInterval.inMilliseconds;
      _sendFrame(
        command: 'CONNECT',
        headers: <String, String>{
          'accept-version': '1.2',
          'heart-beat': '$hbMs,$hbMs',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      );
    } on Object catch (e) {
      _isConnected = false;
      _isConnecting = false;
      _onError?.call(e);
      _scheduleReconnect();
    }
  }

  void _handleSocketData(dynamic data) {
    final text = data is List<int> ? utf8.decode(data) : data.toString();
    if (text.contains('CONNECTED\n') || text.contains('CONNECTED\r\n')) {
      _isConnected = true;
      _isConnecting = false;
      _reconnectAttempt = 0;
      _startHeartbeat();
      for (final entry in _listeners.entries) {
        final subId = _subIds.putIfAbsent(
          entry.key,
          () => 'sub-${_nextSubSeq++}',
        );
        _sendFrame(
          command: 'SUBSCRIBE',
          headers: <String, String>{'id': subId, 'destination': entry.key},
        );
      }
      _onConnected?.call();
    }
    for (final frame in StompFrameParser.parseMessages(text)) {
      final dest = frame.destination;
      if (dest != null && dest.isNotEmpty) {
        _listeners[dest]?.call(frame.body);
      } else {
        for (final listener in _listeners.values.toList()) {
          listener(frame.body);
        }
      }
    }
  }

  void _handleSocketError(Object err) {
    _isConnected = false;
    _isConnecting = false;
    _heartbeatTimer?.cancel();
    _onError?.call(err);
    _scheduleReconnect();
  }

  void _handleSocketDone() {
    _isConnected = false;
    _isConnecting = false;
    _heartbeatTimer?.cancel();
    _onDone?.call();
    _scheduleReconnect();
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    if (_heartbeatInterval <= Duration.zero) return;
    _heartbeatTimer = Timer.periodic(_heartbeatInterval, (_) {
      if (_isConnected && _socket != null) {
        try {
          _socket!.add('\n');
        } on Object catch (_) {}
      }
    });
  }

  void _scheduleReconnect() {
    if (_manualDisconnect || _listeners.isEmpty || _reconnectBackoffs.isEmpty) {
      return;
    }
    if (_reconnectTimer?.isActive ?? false) return;
    final idx = _reconnectAttempt < _reconnectBackoffs.length
        ? _reconnectAttempt
        : _reconnectBackoffs.length - 1;
    final delay = _reconnectBackoffs[idx];
    _reconnectAttempt += 1;
    _reconnectTimer = Timer(delay, () {
      _reconnectTimer = null;
      if (!_manualDisconnect && _listeners.isNotEmpty) {
        unawaited(_openConnection());
      }
    });
  }

  void _sendFrame({
    required String command,
    required Map<String, String> headers,
  }) {
    _socket?.add(
      StompFrameParser.encodeFrame(command: command, headers: headers),
    );
  }

  Future<void> _closeSocketOnly() async {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    await _subscription?.cancel();
    _subscription = null;
    final socket = _socket;
    _socket = null;
    if (socket != null) {
      try {
        socket.add('DISCONNECT\n\n\x00');
        await socket.close();
      } on Object catch (_) {}
    }
  }

  Future<void> disconnect() async {
    _manualDisconnect = true;
    _isConnected = false;
    _isConnecting = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _listeners.clear();
    _subIds.clear();
    await _closeSocketOnly();
  }
}
