import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/core/network/api_client.dart';
import 'package:student_card_mobile/core/network/session_store.dart';

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => onFetch(options);
}

ResponseBody _jsonBody(Map<String, dynamic> data, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: const <String, List<String>>{
      Headers.contentTypeHeader: <String>['application/json'],
    },
  );
}

void main() {
  test(
    'concurrent 401 responses share a single refresh call and rotate tokens',
    () async {
      final session = SessionStore()
        ..saveFromLogin(
          studentId: 'stu-1',
          cardId: 'card-1',
          walletId: 'wallet-1',
          accessToken: 'expired_access',
          refreshToken: 'initial_refresh',
        );

      var refreshCalls = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = _FakeHttpClientAdapter((options) async {
          if (options.path == '/api/auth/refresh') {
            refreshCalls += 1;
            await Future<void>.delayed(const Duration(milliseconds: 20));
            return _jsonBody(<String, dynamic>{
              'access_token': 'fresh_access',
              'refresh_token': 'rotated_refresh',
            }, 200);
          }
          final auth = options.headers['Authorization'];
          if (auth == 'Bearer fresh_access') {
            return _jsonBody(<String, dynamic>{'ok': true, 'path': options.path}, 200);
          }
          return _jsonBody(<String, dynamic>{'error': 'unauthorized'}, 401);
        });

      final client = ApiClient(sessionStore: session, dio: dio);
      final results = await Future.wait<Map<String, dynamic>>(<Future<Map<String, dynamic>>>[
        client.getMap('/api/wallets/wallet-1'),
        client.getMap('/api/cards/card-1'),
      ]);

      expect(refreshCalls, 1);
      expect(session.accessToken, 'fresh_access');
      expect(session.refreshToken, 'rotated_refresh');
      expect(results[0]['ok'], isTrue);
      expect(results[1]['ok'], isTrue);
    },
  );

  test(
    '401 on refresh clears session immediately to force logout',
    () async {
      final session = SessionStore()
        ..saveFromLogin(
          studentId: 'stu-1',
          cardId: 'card-1',
          walletId: 'wallet-1',
          accessToken: 'expired_access',
          refreshToken: 'revoked_refresh',
        );

      var refreshCalls = 0;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = _FakeHttpClientAdapter((options) async {
          if (options.path == '/api/auth/refresh') {
            refreshCalls += 1;
            return _jsonBody(<String, dynamic>{
              'error': 'refresh token expired or revoked',
            }, 401);
          }
          return _jsonBody(<String, dynamic>{'error': 'unauthorized'}, 401);
        });

      final client = ApiClient(sessionStore: session, dio: dio);
      await expectLater(
        () => client.getMap('/api/wallets/wallet-1'),
        throwsA(anything),
      );

      expect(refreshCalls, 1);
      expect(session.hasSession, isFalse);
      expect(session.accessToken, isNull);
      expect(session.refreshToken, isNull);
    },
  );
}
