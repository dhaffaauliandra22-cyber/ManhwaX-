import 'package:dio/dio.dart';
import '../config/env_config.dart';
import 'interceptors/retry_interceptor.dart';

Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: EnvConfig.apiBaseUrl,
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
    ..add(LogInterceptor(
      requestHeader: false,
      responseHeader: false,
      responseBody: false,
      error: true,
    ));
  return dio;
}
