import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_providers.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/network_comic_image.dart';
import '../../discovery/data/mangadex_mapper.dart';
import '../../discovery/domain/chapter.dart';
import '../../discovery/domain/comic.dart';

class ComicDetailScreen extends ConsumerStatefulWidget {
  const ComicDetailScreen({required this.comicId, super.key});
  final String comicId;

  @override
  ConsumerState<ComicDetailScreen> createState() => _ComicDetailScreenState();
}

class _ComicDetailScreenState extends ConsumerState<ComicDetailScreen> {
  bool _loading = true;
  String? _error;
  Comic? _comic;
  List<Chapter> _chapters = const [];
  bool _ascending = true;
  bool _bookmarked = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final comicResponse = await dio.get<Map<String, dynamic>>(
        '/manga/${Uri.encodeComponent(widget.comicId)}',
        queryParameters: {'includes[]': ['cover_art']},
      );
      final chapterResponse = await dio.get<Map<String, dynamic>>(
        '/manga/${Uri.encodeComponent(widget.comicId)}/feed',
        queryParameters: {
          'limit': 100,
          'offset': 0,
          'translatedLanguage[]': ['id', 'en'],
          'contentRating[]': ['safe', 'suggestive'],
          'order[chapter]': 'asc',
        },
      );
      if (!mounted) return;
      final comicData = comicResponse.data?['data'];
      final chapterData = chapterResponse.data?['data'];
      if (comicResponse.data?['result'] != 'ok' ||
          chapterResponse.data?['result'] != 'ok' ||
          comicData is! Map ||
          chapterData is! List) {
        throw const FormatException('MangaDex returned an invalid response.');
      }
      setState(() {
        _comic = MangaDexMapper.comic(Map<String, dynamic>.from(comicData));
        _chapters = chapterData
            .whereType<Map>()
            .map((item) => MangaDexMapper.chapter(
                  Map<String, dynamic>.from(item),
                ))
            .whereType<Chapter>()
            .toList(growable: false);
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load comic details.';
        _loading = false;
      });
    }
  }

  void _toggleBookmark() {
    setState(() => _bookmarked = !_bookmarked);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: AppErrorView(message: _error!, onRetry: _load),
      );
    }
    if (_comic == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const AppEmptyView(message: 'Comic details are unavailable.'),
      );
    }

    final comic = _comic!;
    final chapters = List<Chapter>.from(_chapters);
    chapters.sort((a, b) {
      return _ascending
          ? a.number.compareTo(b.number)
          : b.number.compareTo(a.number);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(comic.title),
        actions: [
          IconButton(
            tooltip: _bookmarked ? 'Remove bookmark' : 'Bookmark',
            onPressed: _toggleBookmark,
            icon: Icon(_bookmarked
                ? Icons.bookmark
                : Icons.bookmark_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (comic.coverUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: NetworkComicImage(
                url: comic.coverUrl,
                height: 240,
                fit: BoxFit.contain,
              ),
            ),
          const SizedBox(height: 12),
          Text(comic.title, style: Theme.of(context).textTheme.headlineSmall),
          if (comic.synopsis.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(comic.synopsis),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                '${chapters.length} chapters',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              IconButton(
                tooltip: _ascending
                    ? 'Sort descending'
                    : 'Sort ascending',
                onPressed: () =>
                    setState(() => _ascending = !_ascending),
                icon: const Icon(Icons.sort),
              ),
            ],
          ),
          if (chapters.isEmpty)
            const AppEmptyView(message: 'No chapters are available.')
          else
            ...chapters.map((item) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(item.title.isEmpty
                    ? 'Chapter ${item.number}'
                    : 'Chapter ${item.number} - ${item.title}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(
                  '/reader/${Uri.encodeComponent(widget.comicId)}/${Uri.encodeComponent(item.id)}',
                ),
              );
            }),
        ],
      ),
    );
  }
}
