import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';

class RetryInterceptor extends Interceptor {
  RetryInterceptor(this.dio);

  final Dio dio;
  final Random _random = Random.secure();

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final statusCode = err.response?.statusCode;
    final retryable =
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError ||
        (statusCode != null && (statusCode == 429 || statusCode >= 500));
    final attempts = err.requestOptions.extra['retry_attempt'] as int? ?? 0;
    if (!retryable || attempts >= 3) {
      handler.next(err);
      return;
    }

    final delay = Duration(
      milliseconds: 400 * (1 << attempts) + _random.nextInt(250),
    );
    err.requestOptions.extra['retry_attempt'] = attempts + 1;
    Timer(delay, () async {
      try {
        final response = await dio.fetch<dynamic>(err.requestOptions);
        handler.resolve(response);
      } on DioException catch (retryError) {
        handler.next(retryError);
      }
    });
  }
}
