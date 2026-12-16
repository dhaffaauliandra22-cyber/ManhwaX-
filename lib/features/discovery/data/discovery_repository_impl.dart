import 'package:dio/dio.dart';

import '../../../core/error/failures.dart';
import '../../../core/error/result.dart';
import '../domain/comic.dart';
import '../domain/discovery_repository.dart';
import 'comic_dto.dart';

class DiscoveryRepositoryImpl implements DiscoveryRepository {
  DiscoveryRepositoryImpl(this.dio);
  final Dio dio;

  @override
  Future<Result<List<Comic>>> getComics({
    required int page,
    required int perPage,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/api/v1/comics',
        queryParameters: {'page': page, 'per_page': perPage},
      );
      return _parseList(response.data);
    } on DioException catch (error) {
      return Err<List<Comic>>(_mapDioError(error));
    } on FormatException {
      return const Err<List<Comic>>(ParseFailure('The server returned invalid data.'));
    }
  }

  @override
  Future<Result<List<Comic>>> search({
    required String query,
    required int page,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/api/v1/comics',
        queryParameters: {'page': page, 'per_page': 24, 'q': query},
      );
      return _parseList(response.data);
    } on DioException catch (error) {
      return Err<List<Comic>>(_mapDioError(error));
    }
  }

  Result<List<Comic>> _parseList(Map<String, dynamic>? body) {
    if (body == null || body['success'] != true) {
      final error = body?['error'];
      final message = error is Map<String, dynamic> &&
              error['message'] is String
          ? error['message'] as String
          : 'Request failed.';
      return Err<List<Comic>>(NetworkFailure(message));
    }
    final data = body['data'];
    if (data is! List) {
      return const Err<List<Comic>>(ParseFailure('Invalid comic list payload.'));
    }
    final comics = <Comic>[];
    for (final item in data) {
      if (item is Map) {
        comics.add(
          ComicDto.fromJson(Map<String, dynamic>.from(item)).toDomain(),
        );
      }
    }
    return Success<List<Comic>>(List<Comic>.unmodifiable(comics));
  }

  Failure _mapDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    if (statusCode == 401) {
      return const AuthFailure('Authentication required.');
    }
    if (statusCode == 404) {
      return const NotFoundFailure('Requested resource was not found.');
    }
    if (statusCode == 429) {
      return const NetworkFailure('Too many requests. Please wait and retry.');
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return const NetworkFailure('No network connection.');
    }
    return const NetworkFailure('Unable to reach the service.');
  }
}
