import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// HTTP client for the HerHealth backend. Every request carries the signed-in admin's
/// Firebase ID token; the backend checks it and that the account has role ADMIN.
///
/// Base URL: web/desktop default http://localhost:8080, Android emulator http://10.0.2.2:8080.
/// Production: flutter build web --dart-define=API_BASE_URL=https://api.your-domain.com
class ApiClient {
  ApiClient._();

  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  static final Dio dio = _create();

  static Dio _create() {
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
    ));

    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          try {
            final token = await user.getIdToken();
            options.headers['Authorization'] = 'Bearer $token';
          } catch (e) {
            return handler.reject(DioException(
              requestOptions: options,
              type: DioExceptionType.connectionError,
              error: e,
              message: 'Could not get a login token',
            ));
          }
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        // Token expired: refresh once and retry.
        final user = FirebaseAuth.instance.currentUser;
        final retried = error.requestOptions.extra['retried'] == true;
        if (error.response?.statusCode == 401 && user != null && !retried) {
          try {
            final fresh = await user.getIdToken(true);
            final options = error.requestOptions
              ..headers['Authorization'] = 'Bearer $fresh'
              ..extra['retried'] = true;
            return handler.resolve(await dio.fetch(options));
          } catch (_) {
            // fall through
          }
        }
        handler.next(error);
      },
    ));
    return dio;
  }
}
