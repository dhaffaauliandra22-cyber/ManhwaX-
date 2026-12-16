import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/discovery/presentation/discovery_screen.dart';
import '../../features/comic_detail/presentation/comic_detail_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/downloads/presentation/downloads_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/reader/presentation/reader_screen.dart';
import '../../features/auth/presentation/auth_screen.dart';
import 'routes.dart';

GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: AppRoutes.discovery,
    routes: [
      GoRoute(
        path: AppRoutes.discovery,
        builder: (context, state) => const DiscoveryScreen(),
      ),
      GoRoute(
        path: AppRoutes.comicDetail,
        builder: (context, state) => ComicDetailScreen(
          comicId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.reader,
        builder: (context, state) {
          final extra = state.extra;
          final metadata = extra is Map<String, dynamic> ? extra : const {};
          return ReaderScreen(
            comicId: state.pathParameters['comicId']!,
            chapterId: state.pathParameters['chapterId']!,
            comicTitle: metadata['comic_title'] is String
                ? metadata['comic_title'] as String
                : '',
            coverUrl: metadata['cover_url'] is String
                ? metadata['cover_url'] as String
                : null,
            chapterNumber: metadata['chapter_number'] is String
                ? metadata['chapter_number'] as String
                : null,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.library,
        builder: (context, state) => const LibraryScreen(),
      ),
      GoRoute(
        path: AppRoutes.downloads,
        builder: (context, state) => const DownloadsScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const AuthScreen(),
      ),
    ],
  );
}
