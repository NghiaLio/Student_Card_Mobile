import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/core/network/stomp_ws_client.dart';

class _FakeWebSocket extends Stream<dynamic> implements WebSocket {
  final StreamController<dynamic> incoming =
      StreamController<dynamic>.broadcast();
  final List<String> sentFrames = <String>[];
  bool closed = false;

  @override
  void add(dynamic data) {
    sentFrames.add(data.toString());
  }

  @override
  Future<dynamic> close([int? code, String? reason]) async {
    closed = true;
    await incoming.close();
    return null;
  }

  @override
  StreamSubscription<dynamic> listen(
    void Function(dynamic event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return incoming.stream.listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  group('StompWsClient', () {
    test('builds ws/wss URI from HTTP/HTTPS baseUrl', () {
      expect(
        StompWsClient.buildWebSocketUri(
          baseUrl: 'https://demo.ngrok-free.dev',
        ).toString(),
        'wss://demo.ngrok-free.dev/ws',
      );
      expect(
        StompWsClient.buildWebSocketUri(
          baseUrl: 'http://10.0.2.2:9090/',
        ).toString(),
        'ws://10.0.2.2:9090/ws',
      );
    });

    test('parses STOMP MESSAGE frames into JSON maps', () {
      final raw = <String>[
        'CONNECTED',
        'version:1.2',
        '',
        '\x00MESSAGE',
        'destination:/topic/sepay/TOPUP-1',
        'content-type:application/json',
        '',
        '{"code":"TOPUP-1","paid":true,"status":"MATCHED","balance_after":250000}\x00',
      ].join('\n');
      final messages = StompWsClient.parseMessageBodies(raw);
      expect(messages, hasLength(1));
      expect(messages.first['paid'], isTrue);
      expect(messages.first['status'], 'MATCHED');
      expect(messages.first['balance_after'], 250000);
    });

    test('routes multi-subscriptions and auto-reconnects after drop', () async {
      final sockets = <_FakeWebSocket>[];
      final session = SessionStore()..accessToken = 'jwt-test';
      final client = StompWsClient(
        sessionStore: session,
        reconnectBackoffs: const <Duration>[Duration(milliseconds: 20)],
        heartbeatInterval: Duration.zero,
        connector: (_, _) async {
          final ws = _FakeWebSocket();
          sockets.add(ws);
          return ws;
        },
      );
      addTearDown(client.disconnect);

      final walletEvents = <Map<String, dynamic>>[];
      final sepayEvents = <Map<String, dynamic>>[];

      await client.subscribe(
        destination: '/topic/wallet/w-1',
        onMessage: walletEvents.add,
      );
      expect(sockets, hasLength(1));

      // Server confirms CONNECTED -> subscribes /topic/wallet/w-1
      sockets.first.incoming.add('CONNECTED\nversion:1.2\n\n\x00');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(client.isConnected, isTrue);

      // Add second subscription on the same socket
      await client.subscribe(
        destination: '/topic/sepay/TOPUP-9',
        onMessage: sepayEvents.add,
      );
      expect(sockets, hasLength(1));

      sockets.first.incoming.add(
        'MESSAGE\ndestination:/topic/wallet/w-1\n\n{"balance":500000}\x00',
      );
      sockets.first.incoming.add(
        'MESSAGE\ndestination:/topic/sepay/TOPUP-9\n\n{"paid":true}\x00',
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(walletEvents, hasLength(1));
      expect(walletEvents.first['balance'], 500000);
      expect(sepayEvents, hasLength(1));
      expect(sepayEvents.first['paid'], isTrue);

      // Simulate unexpected socket drop -> client reconnects & re-subscribes both topics
      await sockets.first.close();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(sockets.length, greaterThanOrEqualTo(2));

      sockets[1].incoming.add('CONNECTED\nversion:1.2\n\n\x00');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      final subFrames = sockets[1].sentFrames
          .where((f) => f.startsWith('SUBSCRIBE'))
          .join('\n');
      expect(subFrames, contains('destination:/topic/wallet/w-1'));
      expect(subFrames, contains('destination:/topic/sepay/TOPUP-9'));
    });
  });
}
