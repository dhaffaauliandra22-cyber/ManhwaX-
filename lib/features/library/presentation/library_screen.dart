import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/network_comic_image.dart';
import '../../auth/domain/bookmark_entry.dart';
import '../../auth/domain/reading_history_entry.dart';
import '../../auth/presentation/session_providers.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: [
          if (session.valueOrNull != null)
            IconButton(
              tooltip: 'Sign out',
              onPressed: () async {
                await ref.read(sessionRepositoryProvider).signOut();
                if (!context.mounted) return;
                ref
                  ..invalidate(currentUserProvider)
                  ..invalidate(readingHistoryProvider)
                  ..invalidate(bookmarksProvider);
              },
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      body: session.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => AppErrorView(
          message: 'Unable to load your account.',
          onRetry: () => ref.invalidate(currentUserProvider),
        ),
        data: (user) {
          if (user == null) {
            return AppEmptyView(
              message: 'Sign in to sync your bookmarks and reading history.',
              action: FilledButton.icon(
                onPressed: () => context.push('/sign-in'),
                icon: const Icon(Icons.login),
                label: const Text('Sign in with Google'),
              ),
            );
          }
          return _AccountLibrary(ref: ref);
        },
      ),
    );
  }
}

class _AccountLibrary extends StatelessWidget {
  const _AccountLibrary({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(readingHistoryProvider);
    final bookmarks = ref.watch(bookmarksProvider);
    return RefreshIndicator(
      onRefresh: () async {
        ref
          ..invalidate(readingHistoryProvider)
          ..invalidate(bookmarksProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Reading history',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          history.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, stackTrace) => _InlineError(
              message: 'Could not load reading history.',
              onRetry: () => ref.invalidate(readingHistoryProvider),
            ),
            data: (items) => items.isEmpty
                ? const Text('No reading history yet.')
                : Column(
                    children: items
                        .map((item) => _HistoryTile(item: item))
                        .toList(growable: false),
                  ),
          ),
          const SizedBox(height: 24),
          Text('Bookmarks', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          bookmarks.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, stackTrace) => _InlineError(
              message: 'Could not load bookmarks.',
              onRetry: () => ref.invalidate(bookmarksProvider),
            ),
            data: (items) => items.isEmpty
                ? const Text('No bookmarks yet.')
                : Column(
                    children: items
                        .map((item) => _BookmarkTile(item: item))
                        .toList(growable: false),
                  ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.item});

  final ReadingHistoryEntry item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: SizedBox(
        width: 48,
        child: NetworkComicImage(url: item.coverUrl),
      ),
      title: Text(
        item.mangaTitle.isEmpty ? item.mangaId : item.mangaTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        'Chapter ${item.chapterNumber ?? '—'} · Page ${item.pageIndex + 1}',
      ),
      onTap: () => context.push(
        '/reader/${Uri.encodeComponent(item.mangaId)}/${Uri.encodeComponent(item.chapterId)}',
        extra: {
          'comic_title': item.mangaTitle,
          'cover_url': item.coverUrl,
          'chapter_number': item.chapterNumber,
        },
      ),
    );
  }
}

class _BookmarkTile extends StatelessWidget {
  const _BookmarkTile({required this.item});

  final BookmarkEntry item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: SizedBox(
        width: 48,
        child: NetworkComicImage(url: item.coverUrl),
      ),
      title: Text(
        item.mangaTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => context.push('/comic/${Uri.encodeComponent(item.mangaId)}'),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onRetry,
      icon: const Icon(Icons.refresh),
      label: Text(message),
    );
  }
}
