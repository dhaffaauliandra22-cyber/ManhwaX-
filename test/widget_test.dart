import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:manga_reader/app/app.dart';

void main() {
  testWidgets('renders the routed application', (tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const TestHomeScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MangaReaderApp(router: router));

    expect(find.text('MangaReader test route'), findsOneWidget);
  });
}

class TestHomeScreen extends StatelessWidget {
  const TestHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('MangaReader test route')),
    );
  }
}
