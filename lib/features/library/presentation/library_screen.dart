import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_view.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      body: const AppEmptyView(
        message: 'Your bookmarks and reading history will appear here.',
      ),
    );
  }
}
