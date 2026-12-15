import 'package:flutter_test/flutter_test.dart';
import 'package:student_card_mobile/core/network/stomp_ws_client.dart';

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
  });
}
