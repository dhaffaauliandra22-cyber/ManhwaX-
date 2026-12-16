import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_view.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Downloads'),
        actions: [
          IconButton(
            tooltip: 'Delete all downloads',
            onPressed: null,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: const AppEmptyView(
        message: 'No downloaded chapters.',
      ),
    );
  }
}
