import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../features/auth/data/datasource/auth_local_data_source.dart';

class DioClient {
  static const String baseUrl = 'https://pharmacy-eight-sable.vercel.app';

  final AuthLocalDataSource localDataSource;

  late final Dio dio;
  late final Dio refreshDio;

  Future<String?>? _refreshFuture;

  DioClient(this.localDataSource) {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    refreshDio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final path = options.path;

          final isAuthRequest =
              path.contains('/auth/login') ||
              path.contains('/auth/register') ||
              path.contains('/auth/refresh');

          if (!isAuthRequest) {
            final token = await localDataSource.getAccessToken();

            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }

          handler.next(options);
        },
        onError: (error, handler) async {
          final request = error.requestOptions;

          final isUnauthorized = error.response?.statusCode == 401;

          final alreadyRetried = request.extra['retried'] == true;

          final isRefreshRequest = request.path.contains('/auth/refresh');

          final isLoginRequest = request.path.contains('/auth/login');

          if (!isUnauthorized ||
              alreadyRetried ||
              isRefreshRequest ||
              isLoginRequest) {
            return handler.next(error);
          }

          _debugLog('401 received for ${request.method} ${request.path}.');

          try {
            final newAccessToken = await _refreshAccessToken();

            if (newAccessToken == null) {
              _debugLog('Refresh did not return a new access token.');
              return handler.next(error);
            }

            request.headers['Authorization'] = 'Bearer $newAccessToken';
            request.extra['retried'] = true;

            _debugLog('Refresh succeeded. Retrying original request.');
            final response = await dio.fetch(request);

            return handler.resolve(response);
          } catch (refreshError) {
            _debugLog('Refresh/retry failed (${refreshError.runtimeType}).');
            return handler.next(error);
          }
        },
      ),
    );
  }

  Future<String?> _refreshAccessToken() async {
    if (_refreshFuture != null) {
      return _refreshFuture!;
    }

    final future = _performRefresh();
    _refreshFuture = future;

    try {
      return await future;
    } finally {
      _refreshFuture = null;
    }
  }

  Future<String?> _performRefresh() async {
    final refreshToken = await localDataSource.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      _debugLog('No refresh token found.');
      return null;
    }

    try {
      _debugLog('Sending refresh request.');
      final response = await refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      // API responses are wrapped in { data: {...} } in this project.
      // Keep a fallback for endpoints that return the payload directly.
      final dynamic responseBody = response.data;
      if (responseBody is! Map) {
        throw const FormatException('Unexpected refresh response format');
      }

      final dynamic payload = responseBody['data'] ?? responseBody;
      if (payload is! Map) {
        throw const FormatException('Refresh response data is missing');
      }

      final newAccessToken = payload['accessToken'] as String?;
      // Some backend implementations rotate the refresh token, while others
      // return only a new access token. In the latter case keep the old one.
      final newRefreshToken = payload['refreshToken'] as String?;

      if (newAccessToken == null || newAccessToken.isEmpty) {
        throw const FormatException('Refresh response has no access token');
      }

      await localDataSource.saveAccessToken(newAccessToken);
      if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
        await localDataSource.saveRefreshToken(newRefreshToken);
      }

      _debugLog(
        newRefreshToken == null || newRefreshToken.isEmpty
            ? 'New access token saved; existing refresh token retained.'
            : 'New access and refresh tokens saved successfully.',
      );
      return newAccessToken;
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      _debugLog(
        'Refresh endpoint failed with status: ${statusCode ?? 'unknown'}.',
      );

      // Only an explicit invalid/expired refresh token should clear the local
      // session. Network errors and server errors should not destroy tokens.
      if (statusCode == 401 || statusCode == 403) {
        await localDataSource.clearTokens();
      }
      rethrow;
    }
  }

  void _debugLog(String message) {
    if (kDebugMode) {
      debugPrint('[DioClient] $message');
    }
  }
}
