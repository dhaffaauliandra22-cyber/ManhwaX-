import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_providers.dart';
import '../data/session_repository.dart';
import '../domain/bookmark_entry.dart';
import '../domain/reading_history_entry.dart';
import '../domain/user_profile.dart';

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepository(
    dio: ref.watch(backendDioProvider),
    storage: ref.watch(secureSessionStorageProvider),
  );
});

final currentUserProvider = FutureProvider<UserProfile?>((ref) {
  return ref.watch(sessionRepositoryProvider).currentUser();
});

final readingHistoryProvider = FutureProvider<List<ReadingHistoryEntry>>((ref) {
  return ref.watch(sessionRepositoryProvider).getHistory();
});

final bookmarksProvider = FutureProvider<List<BookmarkEntry>>((ref) {
  return ref.watch(sessionRepositoryProvider).getBookmarks();
});
