import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_providers.dart';
import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/network_comic_image.dart';
import '../../discovery/data/mangadex_mapper.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({
    required this.comicId,
    required this.chapterId,
    super.key,
  });

  final String comicId;
  final String chapterId;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen>
    with WidgetsBindingObserver {
  bool _loading = true;
  bool _hudVisible = true;
  bool _vertical = true;
  bool _rtl = false;
  int _pageIndex = 0;
  List<String> _pages = const [];
  String? _error;
  Timer? _progressTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _saveProgress();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final response = await dio.get<Map<String, dynamic>>(
        '/at-home/server/${Uri.encodeComponent(widget.chapterId)}',
      );
      if (!mounted) return;
      final body = response.data;
      if (body == null || body['result'] != 'ok') {
        throw const FormatException('MangaDex could not load this chapter.');
      }
      setState(() {
        _pages = MangaDexMapper.pageUrls(body);
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load this chapter.';
        _loading = false;
      });
    }
  }

  void _saveProgress() {
    _progressTimer?.cancel();
  }

  void _scheduleProgressSave(int index) {
    _pageIndex = index;
    _progressTimer?.cancel();
    _progressTimer = Timer(const Duration(seconds: 2), _saveProgress);
  }

  void _toggleHud() {
    setState(() => _hudVisible = !_hudVisible);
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
    if (_pages.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const AppEmptyView(
          message: 'This chapter has no readable pages.',
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: _hudVisible
          ? AppBar(
              title: Text('Page ${_pageIndex + 1} / ${_pages.length}'),
              backgroundColor: Colors.black54,
              actions: [
                PopupMenuButton<String>(
                  onSelected: (value) {
                    setState(() {
                      if (value == 'vertical') {
                        _vertical = true;
                      } else if (value == 'ltr') {
                        _vertical = false;
                        _rtl = false;
                      } else if (value == 'rtl') {
                        _vertical = false;
                        _rtl = true;
                      }
                    });
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'vertical', child: Text('Vertical')),
                    PopupMenuItem(value: 'ltr', child: Text('Horizontal LTR')),
                    PopupMenuItem(value: 'rtl', child: Text('Horizontal RTL')),
                  ],
                ),
              ],
            )
          : null,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggleHud,
        child: _vertical ? _buildVerticalReader() : _buildHorizontalReader(),
      ),
      bottomNavigationBar: _hudVisible
          ? Container(
              color: Colors.black54,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  const Icon(Icons.chevron_left, color: Colors.white),
                  Expanded(
                    child: Slider(
                      value: _pageIndex.clamp(0, _pages.length - 1).toDouble(),
                      max: (_pages.length - 1).toDouble(),
                      onChanged: (value) =>
                          _scheduleProgressSave(value.round()),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white),
                ],
              ),
            )
          : null,
    );
  }

  Widget _buildVerticalReader() {
    return InteractiveViewer(
      minScale: 1,
      maxScale: 3,
      child: ListView.builder(
        cacheExtent: 1500,
        itemCount: _pages.length,
        itemBuilder: (context, index) {
          if ((index - _pageIndex).abs() <= 5) {
            return _ReaderPage(
              url: _pages[index],
              onVisible: () => _scheduleProgressSave(index),
            );
          }
          return const SizedBox(height: 180);
        },
      ),
    );
  }

  Widget _buildHorizontalReader() {
    return PageView.builder(
      reverse: _rtl,
      itemCount: _pages.length,
      onPageChanged: _scheduleProgressSave,
      itemBuilder: (context, index) {
        return InteractiveViewer(
          minScale: 1,
          maxScale: 3,
          child: _ReaderPage(url: _pages[index]),
        );
      },
    );
  }
}

class _ReaderPage extends StatelessWidget {
  const _ReaderPage({required this.url, this.onVisible});

  final String url;
  final VoidCallback? onVisible;

  @override
  Widget build(BuildContext context) {
    onVisible?.call();
    final width = MediaQuery.sizeOf(context).width;
    final memCacheWidth = (width * MediaQuery.devicePixelRatioOf(context)).round();
    return NetworkComicImage(
      url: url,
      width: width,
      fit: BoxFit.fitWidth,
      memCacheWidth: memCacheWidth.clamp(360, 1600),
    );
  }
}
