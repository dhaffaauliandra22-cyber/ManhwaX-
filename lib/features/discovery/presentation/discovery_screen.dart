import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_empty_view.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/network_comic_image.dart';
import '../domain/comic.dart';
import 'discovery_providers.dart';

class DiscoveryScreen extends ConsumerWidget {
  const DiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(discoveryProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        actions: [
          IconButton(
            tooltip: 'Library',
            onPressed: () => context.push('/library'),
            icon: const Icon(Icons.bookmark_outline),
          ),
          IconButton(
            tooltip: 'Downloads',
            onPressed: () => context.push('/downloads'),
            icon: const Icon(Icons.download_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search comics',
                border: OutlineInputBorder(),
              ),
              onChanged:
                  ref.read(discoveryProvider.notifier).onQueryChanged,
            ),
          ),
          Expanded(child: _buildContent(context, ref, state)),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    DiscoveryState state,
  ) {
    if (state.isLoading && state.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null && state.items.isEmpty) {
      return AppErrorView(
        message: state.error!,
        onRetry: () => ref.read(discoveryProvider.notifier).loadFirstPage(),
      );
    }
    if (state.items.isEmpty) {
      return const AppEmptyView(
        message: 'No comics found.',
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 600) {
          ref.read(discoveryProvider.notifier).loadNextPage();
        }
        return false;
      },
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.68,
        ),
        itemCount: state.items.length,
        itemBuilder: (context, index) {
          final comic = state.items[index];
          return _ComicCard(comic: comic);
        },
      ),
    );
  }
}

class _ComicCard extends StatelessWidget {
  const _ComicCard({required this.comic});
  final Comic comic;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/comic/${Uri.encodeComponent(comic.id)}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: NetworkComicImage(
                url: comic.coverUrl,
                width: double.infinity,
                memCacheWidth:
                    (MediaQuery.sizeOf(context).width * 0.5 * 2).round(),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            comic.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}
