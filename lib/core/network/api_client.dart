import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import 'package:student_card_mobile/core/config/api_config.dart';
import 'package:student_card_mobile/core/error/api_exception.dart';
import 'package:student_card_mobile/core/logging/app_logger.dart';
import 'package:student_card_mobile/core/network/api_log_formatter.dart';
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
                 'Accept': 'application/json',
                 'Accept-Language': 'vi-VN',
                 'ngrok-skip-browser-warning': 'true',
               },
             ),
           ),
       _refreshDio = Dio(
         BaseOptions(
           baseUrl: dio?.options.baseUrl ?? ApiConfig.baseUrl,
           connectTimeout:
               dio?.options.connectTimeout ?? ApiConfig.connectTimeout,
           receiveTimeout:
               dio?.options.receiveTimeout ?? ApiConfig.receiveTimeout,
           headers: const <String, Object?>{
             'Content-Type': 'application/json; charset=utf-8',
             'Accept': 'application/json',
             'Accept-Language': 'vi-VN',
             'ngrok-skip-browser-warning': 'true',
           },
         ),
       ) {
    if (dio != null) {
      _refreshDio.httpClientAdapter = dio.httpClientAdapter;
    }
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _session.accessToken;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers.putIfAbsent('X-Request-Id', _uuid.v4);
          options.extra['_startMs'] = DateTime.now().millisecondsSinceEpoch;
          final reqBody = ApiLogFormatter.formatPayload(options.data);
          _log.d(
            reqBody.isEmpty
                ? '→ ${options.method} ${ApiLogFormatter.shortPath(options.uri)}'
                : '→ ${options.method} ${ApiLogFormatter.shortPath(options.uri)}\n  req: $reqBody',
          );
          handler.next(options);
        },
        onResponse: (response, handler) {
          final ms = ApiLogFormatter.elapsedMs(response.requestOptions);
          final resBody = ApiLogFormatter.formatPayload(response.data);
          _log.i(
            resBody.isEmpty
                ? '← ${response.statusCode} ${response.requestOptions.method} '
                      '${ApiLogFormatter.shortPath(response.requestOptions.uri)} (${ms}ms)'
                : '← ${response.statusCode} ${response.requestOptions.method} '
                      '${ApiLogFormatter.shortPath(response.requestOptions.uri)} (${ms}ms)\n  res: $resBody',
          );
          handler.next(response);
        },
        onError: (error, handler) async {
          final ms = ApiLogFormatter.elapsedMs(error.requestOptions);
          final code = error.response?.statusCode ?? error.type.name;
          final errBody = ApiLogFormatter.formatPayload(error.response?.data);
          final errDetail = errBody.isNotEmpty
              ? '\n  res: $errBody'
              : (error.message != null && error.message!.isNotEmpty
                    ? '\n  err: ${error.message}'
                    : (error.error != null ? '\n  err: ${error.error}' : ''));
          _log.w(
            '✖ $code ${error.requestOptions.method} '
            '${ApiLogFormatter.shortPath(error.requestOptions.uri)} (${ms}ms)$errDetail',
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
  final Dio _refreshDio;
  final Uuid _uuid = const Uuid();
  final Logger _log = AppLogger.tagged('API');
  Future<String?>? _refreshFuture;

  static const List<String> _noRefreshPaths = <String>[
    '/auth/login',
    '/auth/refresh',
    '/auth/forgot-password',
    '/auth/verify-reset-otp',
    '/auth/reset-password',
    '/cards/forgot-pin',
    '/verify-pin',
  ];

  Future<bool> _tryRefreshAndRetry(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final status = error.response?.statusCode;
    final path = error.requestOptions.path;
    final isAuthEndpoint = _noRefreshPaths.any(path.contains);
    if (status != 401 ||
        isAuthEndpoint ||
        error.requestOptions.extra['_retriedAfterRefresh'] == true) {
      return false;
    }

    final refreshToken = _session.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      if (_session.hasSession) _session.clear();
      return false;
    }

    final future = _refreshFuture ??= _performRefresh(refreshToken);
    final newAccess = await future;
    if (newAccess == null || newAccess.isEmpty) return false;

    try {
      final retriedOptions = error.requestOptions;
      retriedOptions.extra['_retriedAfterRefresh'] = true;
      retriedOptions.headers['Authorization'] = 'Bearer $newAccess';
      final retried = await _dio.fetch<dynamic>(retriedOptions);
      handler.resolve(retried);
      return true;
    } on Object {
      return false;
    }
  }

  Future<String?> _performRefresh(String refreshToken) async {
    try {
      final refreshRes = await _refreshDio.post<dynamic>(
        '/api/auth/refresh',
        data: <String, dynamic>{'refresh_token': refreshToken},
      );
      final body = _asMap(refreshRes.data);
      final newAccess = body['access_token']?.toString();
      final newRefresh = body['refresh_token']?.toString();
      if (newAccess == null || newAccess.isEmpty) return null;
      _session.updateTokens(accessToken: newAccess, refreshToken: newRefresh);
      return newAccess;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) _session.clear();
      return null;
    } on Object {
      return null;
    } finally {
      _refreshFuture = null;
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
    final file = File(filePath);
    final bytes = await file.readAsBytes();
    final rawName = file.uri.pathSegments.isNotEmpty
        ? file.uri.pathSegments.last
        : 'upload.bin';
    final safeName = rawName.replaceAll('"', '_');
    final encoded = base64Encode(bytes);

    _log.d(
      'File upload (JSON base64): file=$safeName '
      'bytes=${bytes.length} b64=${encoded.length} '
      'host=${_dio.options.baseUrl}',
    );

    final token = _session.accessToken;
    final body = <String, dynamic>{
      'filename': safeName,
      'content_base64': encoded,
    };

    for (var attempt = 1; attempt <= 2; attempt++) {
      final uploadDio = Dio(
        BaseOptions(
          baseUrl: _dio.options.baseUrl,
          connectTimeout: ApiConfig.connectTimeout,
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 90),
          headers: <String, Object?>{
            'Accept': 'application/json',
            'Accept-Language': 'vi-VN',
            'ngrok-skip-browser-warning': 'true',
            if (token != null && token.isNotEmpty)
              'Authorization': 'Bearer $token',
          },
        ),
      );
      try {
        final response = await uploadDio.post<dynamic>(
          path,
          data: body,
          options: Options(
            contentType: Headers.jsonContentType,
            persistentConnection: false,
          ),
        );
        return _asMap(response.data);
      } on DioException catch (e) {
        final shouldRetry =
            attempt == 1 && e.type == DioExceptionType.connectionError;
        _log.w(
          '✖ ${e.response?.statusCode ?? e.type.name} POST $path '
          '(attempt $attempt) err=${e.message ?? e.error}',
        );
        if (shouldRetry) {
          await Future<void>.delayed(const Duration(milliseconds: 500));
          continue;
        }
        throw _mapDioError(e);
      } finally {
        uploadDio.close();
      }
    }
    throw const ApiException(
      code: 'NETWORK_ERROR',
      message: 'Không thể tải tệp lên máy chủ. Vui lòng thử lại.',
    );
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
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return ApiException(
        code: 'TIMEOUT',
        message: 'Kết nối tới máy chủ quá hạn. Vui lòng thử lại.',
        statusCode: status,
      );
    }
    if (error.type == DioExceptionType.connectionError) {
      return ApiException(
        code: 'NETWORK_ERROR',
        message: 'Không có kết nối mạng. Vui lòng kiểm tra Internet và thử lại.',
        statusCode: status,
      );
    }
    if (error.type == DioExceptionType.cancel) {
      return ApiException(
        code: 'CANCELLED',
        message: 'Yêu cầu đã bị hủy.',
        statusCode: status,
      );
    }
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
        statusCode: status,
      );
    }
    final fallbackMessage = switch (status) {
      401 => 'Phiên đăng nhập không hợp lệ hoặc đã hết hạn.',
      403 => 'Bạn không có quyền thực hiện thao tác này.',
      404 => 'Không tìm thấy dữ liệu yêu cầu.',
      408 => 'Kết nối tới máy chủ quá hạn. Vui lòng thử lại.',
      429 => 'Bạn thao tác quá nhanh. Vui lòng chờ một lát rồi thử lại.',
      final int code when code >= 500 => AppStrings.systemError,
      _ => 'Không thể kết nối tới máy chủ. Vui lòng thử lại.',
    };
    return ApiException(
      code: 'NETWORK_ERROR',
      message: fallbackMessage,
      statusCode: status,
    );
  }
}
