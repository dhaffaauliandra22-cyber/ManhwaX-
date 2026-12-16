import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_providers.dart';
import '../../../core/error/result.dart';
import '../data/discovery_repository_impl.dart';
import '../domain/comic.dart';
import '../domain/discovery_repository.dart';

final discoveryRepositoryProvider = Provider<DiscoveryRepository>((ref) {
  return DiscoveryRepositoryImpl(ref.watch(dioProvider));
});

final class DiscoveryState {
  const DiscoveryState({
    this.items = const [],
    this.isLoading = false,
    this.error,
    this.page = 1,
    this.hasNext = false,
  });

  final List<Comic> items;
  final bool isLoading;
  final String? error;
  final int page;
  final bool hasNext;

  DiscoveryState copyWith({
    List<Comic>? items,
    bool? isLoading,
    String? error,
    int? page,
    bool? hasNext,
  }) {
    return DiscoveryState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      page: page ?? this.page,
      hasNext: hasNext ?? this.hasNext,
    );
  }
}

class DiscoveryNotifier extends StateNotifier<DiscoveryState> {
  DiscoveryNotifier(this.repository) : super(const DiscoveryState()) {
    loadFirstPage();
  }

  final DiscoveryRepository repository;
  Timer? _debounce;
  String _query = '';
  bool _disposed = false;

  Future<void> loadFirstPage({String query = ''}) async {
    _query = query;
    state = state.copyWith(isLoading: true, error: null, page: 1);
    try {
      final result = await _fetchPage(page: 1).timeout(
        const Duration(seconds: 25),
      );
      if (_disposed) return;
      result.fold(
        success: (items) {
          state = state.copyWith(
            items: items,
            isLoading: false,
            page: 1,
            hasNext: items.length == 24,
          );
        },
        failure: (failure) {
          state = state.copyWith(isLoading: false, error: failure.message);
        },
      );
    } on TimeoutException {
      if (_disposed) return;
      state = state.copyWith(
        isLoading: false,
        error: 'MangaDex timed out. Check your connection and retry.',
      );
    } on Exception {
      if (_disposed) return;
      state = state.copyWith(
        isLoading: false,
        error: 'Unable to load comics. Check your connection and retry.',
      );
    }
  }

  void onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        loadFirstPage(query: query);
      }
    });
  }

  Future<void> loadNextPage() async {
    if (state.isLoading || !state.hasNext) return;
    state = state.copyWith(isLoading: true);
    final nextPage = state.page + 1;
    try {
      final result = await _fetchPage(page: nextPage).timeout(
        const Duration(seconds: 25),
      );
      if (_disposed) return;
      result.fold(
        success: (items) {
          final seen = state.items.map((item) => item.id).toSet();
          final appended =
              items.where((item) => !seen.contains(item.id)).toList();
          state = state.copyWith(
            items: [...state.items, ...appended],
            isLoading: false,
            page: nextPage,
            hasNext: items.length == 24,
          );
        },
        failure: (failure) {
          state = state.copyWith(isLoading: false, error: failure.message);
        },
      );
    } on TimeoutException {
      if (_disposed) return;
      state = state.copyWith(
        isLoading: false,
        error: 'MangaDex timed out. Check your connection and retry.',
      );
    } on Exception {
      if (_disposed) return;
      state = state.copyWith(
        isLoading: false,
        error: 'Unable to load comics. Check your connection and retry.',
      );
    }
  }

  Future<Result<List<Comic>>> _fetchPage({required int page}) {
    return _query.isEmpty
        ? repository.getComics(page: page, perPage: 24)
        : repository.search(query: _query, page: page);
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}

final discoveryProvider =
    StateNotifierProvider<DiscoveryNotifier, DiscoveryState>((ref) {
  final repository = ref.watch(discoveryRepositoryProvider);
  return DiscoveryNotifier(repository);
});
