import '../../../core/error/result.dart';
import 'comic.dart';

abstract interface class DiscoveryRepository {
  Future<Result<List<Comic>>> getComics({
    required int page,
    required int perPage,
  });

  Future<Result<List<Comic>>> search({
    required String query,
    required int page,
  });
}
