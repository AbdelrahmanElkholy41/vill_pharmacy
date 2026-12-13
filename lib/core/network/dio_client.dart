import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../features/auth/data/datasource/auth_local_data_source.dart';
import '../config/app_config.dart';

class DioClient {
  static const String baseUrl = AppConfig.baseUrl;

  final AuthLocalDataSource localDataSource;

  late final Dio dio;
  late final Dio refreshDio;

  Future<String?>? _refreshFuture;

  final _sessionExpiredController = StreamController<void>.broadcast();

  /// بيصدر لما الجلسة تنتهي فعلًا (الـ refresh token مرفوض أو مفقود).
  /// AuthCubit بيسمعه ويرجّع المستخدم لشاشة الدخول.
  Stream<void> get onSessionExpired => _sessionExpiredController.stream;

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
          final path = request.path;

          final isUnauthorized = error.response?.statusCode == 401;
          final alreadyRetried = request.extra['retried'] == true;

          // طلبات الـ auth نفسها مفيهاش refresh (login/register/refresh/logout)
          final isAuthEndpoint = path.contains('/auth/refresh') ||
              path.contains('/auth/login') ||
              path.contains('/auth/register') ||
              path.contains('/auth/logout');

          if (!isUnauthorized || alreadyRetried || isAuthEndpoint) {
            return handler.next(error);
          }

          _debugLog('401 received for ${request.method} $path.');

          // 1) نجيب access token صالح
          final String? token;
          try {
            token = await _validAccessTokenFor(request);
          } on DioException catch (refreshError) {
            // فشل الـ refresh بسبب الشبكة/السيرفر: نرجّع الخطأ الحقيقي
            // مش "انتهت الجلسة" (الجلسة لسه سليمة).
            final isNetworkProblem = refreshError.response == null;
            return handler.next(isNetworkProblem ? refreshError : error);
          } catch (_) {
            return handler.next(error);
          }

          if (token == null) {
            _debugLog('No valid access token after refresh.');
            return handler.next(error);
          }

          // 2) نعيد الطلب الأصلي
          request.headers['Authorization'] = 'Bearer $token';
          request.extra['retried'] = true;

          // FormData (رفع الصور) بيتقفل بعد أول إرسال، فلازم نسخة جديدة
          final data = request.data;
          if (data is FormData) request.data = data.clone();

          try {
            _debugLog('Retrying original request.');
            final response = await dio.fetch(request);
            return handler.resolve(response);
          } on DioException catch (retryError) {
            // خطأ الطلب المعاد (400/500...) هو اللي يوصل للمستخدم، مش الـ 401 القديم
            return handler.next(retryError);
          }
        },
      ),
    );
  }

  /// لو طلب تاني جدّد الـ token بالفعل (والطلب ده اتبعت بالقديم)
  /// نستخدم الجديد مباشرة بدل refresh تاني. وإلا نعمل refresh.
  Future<String?> _validAccessTokenFor(RequestOptions request) async {
    final sent = request.headers['Authorization'];
    final current = await localDataSource.getAccessToken();

    if (current != null && current.isNotEmpty && sent != 'Bearer $current') {
      _debugLog('Token already refreshed by another request.');
      return current;
    }

    return _refreshAccessToken();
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
      await _expireSession();
      return null;
    }

    try {
      _debugLog('Sending refresh request.');
      final response = await refreshDio.post(
        '/api/v1/auth/refresh',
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

      // الـ refresh token الأول: لو التطبيق اتقفل بينهم، الـ access القديم
      // هيفشل ويتجدد بالـ refresh الجديد، بدل ما نخسر الجلسة.
      if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
        await localDataSource.saveRefreshToken(newRefreshToken);
      }
      await localDataSource.saveAccessToken(newAccessToken);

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
        await _expireSession();
      }
      rethrow;
    }
  }

  /// الجلسة انتهت فعلًا: نمسح البيانات ونبلّغ التطبيق يرجع لشاشة الدخول.
  Future<void> _expireSession() async {
    await localDataSource.clearTokens();
    if (!_sessionExpiredController.isClosed) {
      _sessionExpiredController.add(null);
    }
  }

  void _debugLog(String message) {
    if (kDebugMode) {
      debugPrint('[DioClient] $message');
    }
  }
}
