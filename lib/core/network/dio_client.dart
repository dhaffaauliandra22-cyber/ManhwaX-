import 'package:dio/dio.dart';

import '../config/env_config.dart';
import '../storage/secure_storage.dart';
import 'interceptors/retry_interceptor.dart';

Dio createDio({
  String baseUrl = EnvConfig.apiBaseUrl,
  SecureSessionStorage? sessionStorage,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'User-Agent': 'ManhwaX/1.0 (Android; Flutter)',
      },
    ),
  );
  dio.interceptors
    ..add(RetryInterceptor(dio))
    ..add(
      LogInterceptor(
        requestHeader: false,
        responseHeader: false,
        responseBody: false,
        error: true,
      ),
    );
  if (sessionStorage != null) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await sessionStorage.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }
  return dio;
}
