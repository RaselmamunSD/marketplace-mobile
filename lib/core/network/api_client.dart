import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/app_exception.dart';
import '../storage/token_storage.dart';

class ApiClient {
  ApiClient({
    required TokenStorage tokenStorage,
    Dio? dio,
    this.onUnauthorized,
  })  : _tokenStorage = tokenStorage,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {'Content-Type': 'application/json'},
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['skipAuth'] != true) {
            final token = await _tokenStorage.readAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final isAuthError = error.response?.statusCode == 401;
          final alreadyRetried = error.requestOptions.extra['retried'] == true;
          final skipAuth = error.requestOptions.extra['skipAuth'] == true;

          if (isAuthError && !alreadyRetried && !skipAuth) {
            final refreshed = await _tryRefresh();
            if (refreshed != null) {
              final opts = error.requestOptions;
              opts.extra['retried'] = true;
              opts.headers['Authorization'] = 'Bearer $refreshed';
              try {
                final retryResp = await _dio.fetch(opts);
                return handler.resolve(retryResp);
              } on DioException catch (retryErr) {
                return handler.next(retryErr);
              }
            }
            onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final TokenStorage _tokenStorage;
  final Dio _dio;
  final void Function()? onUnauthorized;
  Future<String?>? _refreshInFlight;

  Future<String?> _tryRefresh() async {
    if (_refreshInFlight != null) return _refreshInFlight;
    _refreshInFlight = () async {
      final refreshToken = await _tokenStorage.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return null;
      try {
        final rawDio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
        final resp = await rawDio.post<Map<String, dynamic>>(
          '/auth/refresh',
          data: {'refresh_token': refreshToken},
        );
        final data = resp.data?['data'] as Map<String, dynamic>?;
        if (data == null) return null;
        final newAccess = data['access_token'] as String;
        final newRefresh = data['refresh_token'] as String;
        await _tokenStorage.saveTokens(
          accessToken: newAccess,
          refreshToken: newRefresh,
        );
        return newAccess;
      } catch (_) {
        await _tokenStorage.clear();
        return null;
      } finally {
        _refreshInFlight = null;
      }
    }();
    return _refreshInFlight;
  }

  AppException _mapError(DioException e) {
    final body = e.response?.data;
    if (body is Map<String, dynamic>) {
      final err = body['error'];
      if (err is Map<String, dynamic>) {
        return AppException(
          code: (err['code'] as String?) ?? 'API_ERROR',
          message: (err['message'] as String?) ?? 'Request failed',
          statusCode: e.response?.statusCode,
        );
      }
    }
    return AppException(
      code: 'NETWORK_ERROR',
      message: e.message ?? 'Unable to reach server.',
      statusCode: e.response?.statusCode,
    );
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    bool skipAuth = false,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: query,
        options: Options(extra: {'skipAuth': skipAuth}),
      );
      return res.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? data,
    bool skipAuth = false,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        path,
        data: data,
        options: Options(extra: {'skipAuth': skipAuth}),
      );
      return res.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Map<String, dynamic>> patch(String path, {Object? data}) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(path, data: data);
      return res.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Map<String, dynamic>> delete(String path) async {
    try {
      final res = await _dio.delete<Map<String, dynamic>>(path);
      return res.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }
}
