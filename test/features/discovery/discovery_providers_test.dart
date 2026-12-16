import 'package:flutter_test/flutter_test.dart';
import 'package:manga_reader/core/error/result.dart';
import 'package:manga_reader/features/discovery/domain/comic.dart';
import 'package:manga_reader/features/discovery/domain/discovery_repository.dart';
import 'package:manga_reader/features/discovery/presentation/discovery_providers.dart';

void main() {
  test('shows an error and exits loading when the repository throws', () async {
    final notifier = DiscoveryNotifier(_ThrowingDiscoveryRepository());
    addTearDown(notifier.dispose);

    await notifier.loadFirstPage();

    expect(notifier.state.isLoading, isFalse);
    expect(notifier.state.error, contains('Unable to load comics'));
  });
}

class _ThrowingDiscoveryRepository implements DiscoveryRepository {
  @override
  Future<Result<List<Comic>>> getComics({
    required int page,
    required int perPage,
  }) async {
    throw Exception('network unavailable');
  }

  @override
  Future<Result<List<Comic>>> search({
    required String query,
    required int page,
  }) async {
    throw Exception('network unavailable');
  }
}
