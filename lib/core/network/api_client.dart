import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/error/api_exception.dart';
import 'package:student_card_mobile/core/logging/app_logger.dart';
import 'package:student_card_mobile/core/network/session_store.dart';
import 'package:student_card_mobile/shared/strings/app_strings.dart';
import 'package:uuid/uuid.dart';

class ApiClient {
  ApiClient({
    required SessionStore sessionStore,
    Dio? dio,
  }) : _session = sessionStore,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: ApiConfig.baseUrl,
               connectTimeout: ApiConfig.connectTimeout,
               receiveTimeout: ApiConfig.receiveTimeout,
               headers: const <String, Object?>{
                 'Content-Type': 'application/json; charset=utf-8',
                 'Accept': 'application/json',
                 'Accept-Language': 'vi-VN',
                 'ngrok-skip-browser-warning': 'true',
               },
             ),
           ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _session.accessToken;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers.putIfAbsent('X-Request-Id', _uuid.v4);
          options.extra['_startMs'] = DateTime.now().millisecondsSinceEpoch;
          final reqBody = _formatPayload(options.data);
          _log.d(
            reqBody.isEmpty
                ? '→ ${options.method} ${_shortPath(options.uri)}'
                : '→ ${options.method} ${_shortPath(options.uri)}\n  req: $reqBody',
          );
          handler.next(options);
        },
        onResponse: (response, handler) {
          final ms = _elapsedMs(response.requestOptions);
          final resBody = _formatPayload(response.data);
          _log.i(
            resBody.isEmpty
                ? '← ${response.statusCode} ${response.requestOptions.method} '
                      '${_shortPath(response.requestOptions.uri)} (${ms}ms)'
                : '← ${response.statusCode} ${response.requestOptions.method} '
                      '${_shortPath(response.requestOptions.uri)} (${ms}ms)\n  res: $resBody',
          );
          handler.next(response);
        },
        onError: (error, handler) async {
          final ms = _elapsedMs(error.requestOptions);
          final code = error.response?.statusCode ?? error.type.name;
          final errBody = _formatPayload(error.response?.data);
          _log.w(
            errBody.isEmpty
                ? '✖ $code ${error.requestOptions.method} '
                      '${_shortPath(error.requestOptions.uri)} (${ms}ms)'
                : '✖ $code ${error.requestOptions.method} '
                      '${_shortPath(error.requestOptions.uri)} (${ms}ms)\n  res: $errBody',
          );
          if (await _tryRefreshAndRetry(error, handler)) {
            return;
          }
          handler.next(error);
        },
      ),
    );
  }

  final SessionStore _session;
  final Dio _dio;
  final Uuid _uuid = const Uuid();
  final Logger _log = AppLogger.tagged('API');
  bool _isRefreshing = false;

  String _shortPath(Uri uri) =>
      uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;

  int _elapsedMs(RequestOptions options) {
    final start = options.extra['_startMs'];
    if (start is int) {
      return DateTime.now().millisecondsSinceEpoch - start;
    }
    return 0;
  }

  String _formatPayload(Object? data) {
    if (data == null) return '';
    if (data is FormData) {
      return 'FormData(files: ${data.files.length}, fields: ${data.fields.length})';
    }
    try {
      final sanitized = _sanitize(data);
      final encoded = jsonEncode(sanitized);
      if (encoded == '{}' || encoded == '[]' || encoded == '""') return '';
      return encoded.length > 600
          ? '${encoded.substring(0, 600)}...(${encoded.length} chars)'
          : encoded;
    } on Object {
      return data.toString();
    }
  }

  Object? _sanitize(Object? value) {
    if (value is Map) {
      return <String, Object?>{
        for (final entry in value.entries)
          entry.key.toString(): _sanitizeField(
            entry.key.toString(),
            entry.value,
          ),
      };
    }
    if (value is List) {
      return value.map(_sanitize).toList();
    }
    if (value is String && value.length > 300) {
      return '${value.substring(0, 120)}...(${value.length} chars)';
    }
    return value;
  }

  Object? _sanitizeField(String key, Object? value) {
    final lower = key.toLowerCase();
    if (lower == 'password' ||
        lower == 'pin' ||
        lower == 'old_pin' ||
        lower == 'new_pin') {
      return '***';
    }
    if (lower == 'photo_base64' && value is String && value.length > 40) {
      return 'base64(${value.length} chars)';
    }
    return _sanitize(value);
  }

  Future<bool> _tryRefreshAndRetry(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final status = error.response?.statusCode;
    final path = error.requestOptions.path;
    final refreshToken = _session.refreshToken;
    if (status != 401 ||
        _isRefreshing ||
        refreshToken == null ||
        refreshToken.isEmpty ||
        path.contains('/auth/login') ||
        path.contains('/auth/refresh') ||
        path.contains('/verify-pin')) {
      return false;
    }

    _isRefreshing = true;
    try {
      final refreshRes = await _dio.post<dynamic>(
        '/api/auth/refresh',
        data: <String, dynamic>{'refresh_token': refreshToken},
      );
      final body = _asMap(refreshRes.data);
      final newAccess = body['access_token']?.toString();
      final newRefresh = body['refresh_token']?.toString();
      if (newAccess == null || newAccess.isEmpty) {
        return false;
      }
      _session.accessToken = newAccess;
      if (newRefresh != null && newRefresh.isNotEmpty) {
        _session.refreshToken = newRefresh;
      }

      final retriedOptions = error.requestOptions;
      retriedOptions.headers['Authorization'] = 'Bearer $newAccess';
      final retried = await _dio.fetch<dynamic>(retriedOptions);
      handler.resolve(retried);
      return true;
    } on Object {
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  Future<Map<String, dynamic>> getMap(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return _asMap(response.data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<List<dynamic>> getList(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return _asList(response.data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> postMap(
    String path, {
    Object? data,
    String? idempotencyKey,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: data,
        options: idempotencyKey == null
            ? null
            : Options(
                headers: <String, Object?>{'X-Idempotency-Key': idempotencyKey},
              ),
      );
      return _asMap(response.data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required String filePath,
    String fieldName = 'file',
  }) async {
    try {
      final formData = FormData.fromMap(<String, dynamic>{
        fieldName: await MultipartFile.fromFile(filePath),
      });
      final response = await _dio.post<dynamic>(path, data: formData);
      return _asMap(response.data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> putMap(String path, {Object? data}) async {
    try {
      final response = await _dio.put<dynamic>(path, data: data);
      return _asMap(response.data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> patchMap(String path, {Object? data}) async {
    try {
      final response = await _dio.patch<dynamic>(path, data: data);
      return _asMap(response.data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> deleteMap(String path, {Object? data}) async {
    try {
      final response = await _dio.delete<dynamic>(path, data: data);
      return _asMap(response.data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }

  List<dynamic> _asList(dynamic data) {
    if (data is List<dynamic>) return data;
    return <dynamic>[];
  }

  ApiException _mapDioError(DioException error) {
    final status = error.response?.statusCode;
    if (status == 500) {
      return ApiException(
        code: 'INTERNAL_SERVER_ERROR',
        message: AppStrings.systemError,
        statusCode: status,
      );
    }
    final data = error.response?.data;
    if (data is Map) {
      return ApiException.fromJson(
        Map<String, dynamic>.from(data),
        statusCode: error.response?.statusCode,
      );
    }
    return ApiException(
      code: 'NETWORK_ERROR',
      message: error.message ?? 'Không thể kết nối tới máy chủ.',
      statusCode: error.response?.statusCode,
    );
  }
}
