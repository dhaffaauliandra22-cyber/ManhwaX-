import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_providers.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';

class ComicDetailScreen extends ConsumerStatefulWidget {
  const ComicDetailScreen({required this.comicId, super.key});
  final String comicId;

  @override
  ConsumerState<ComicDetailScreen> createState() => _ComicDetailScreenState();
}

class _ComicDetailScreenState extends ConsumerState<ComicDetailScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _comic;
  List<dynamic> _chapters = const [];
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
      final comicResponse =
          await dio.get<Map<String, dynamic>>('/api/v1/comics/${widget.comicId}');
      final chapterResponse =
          await dio.get<Map<String, dynamic>>('/api/v1/comics/${widget.comicId}/chapters');
      if (!mounted) return;
      final comicData = comicResponse.data?['data'];
      final chapterData = chapterResponse.data?['data'];
      setState(() {
        _comic = comicData is Map
            ? Map<String, dynamic>.from(comicData)
            : null;
        _chapters = chapterData is List
            ? List<dynamic>.from(chapterData)
            : const [];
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

    final title = _comic!['title'] is String
        ? _comic!['title'] as String
        : 'Untitled';
    final synopsis = _comic!['synopsis'] is String
        ? _comic!['synopsis'] as String
        : '';
    final chapters = List<dynamic>.from(_chapters);
    chapters.sort((a, b) {
      final aNumber = a is Map && a['number'] is num
          ? (a['number'] as num).toDouble()
          : 0.0;
      final bNumber = b is Map && b['number'] is num
          ? (b['number'] as num).toDouble()
          : 0.0;
      return _ascending
          ? aNumber.compareTo(bNumber)
          : bNumber.compareTo(aNumber);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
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
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          if (synopsis.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(synopsis),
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
              final chapter = item is Map
                  ? Map<String, dynamic>.from(item)
                  : const <String, dynamic>{};
              final chapterId =
                  chapter['id'] is String ? chapter['id'] as String : '';
              final number =
                  chapter['number'] is num ? chapter['number'].toString() : '';
              final chapterTitle =
                  chapter['title'] is String ? chapter['title'] as String : '';
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(chapterTitle.isEmpty
                    ? 'Chapter $number'
                    : 'Chapter $number - $chapterTitle'),
                trailing: const Icon(Icons.chevron_right),
                onTap: chapterId.isEmpty
                    ? null
                    : () => context.push(
                        '/reader/${Uri.encodeComponent(widget.comicId)}/${Uri.encodeComponent(chapterId)}'),
              );
            }),
        ],
      ),
    );
  }
}
