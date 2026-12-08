import 'package:ai_quiz_app/core/services/deep_link_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// F27 (BACKLOG B91): `learnanything://<route>` links opened "Page not found"
/// because the router read the first segment as the URI host.
void main() {
  group('customSchemeLocation', () {
    test('host form folds into the path', () {
      expect(customSchemeLocation(Uri.parse('learnanything://quiz/create')), '/quiz/create');
      expect(customSchemeLocation(Uri.parse('learnanything://help')), '/help');
      expect(customSchemeLocation(Uri.parse('learnanything://help/')), '/help');
    });

    test('empty-host form is unchanged', () {
      expect(customSchemeLocation(Uri.parse('learnanything:///quiz/create')), '/quiz/create');
    });

    test('query string survives, including encoded values', () {
      expect(
        customSchemeLocation(
          Uri.parse('learnanything://quiz/create?topic=Python%20lists&count=5'),
        ),
        '/quiz/create?topic=Python%20lists&count=5',
      );
    });

    test('bare scheme opens the dashboard', () {
      expect(customSchemeLocation(Uri.parse('learnanything://')), '/dashboard');
    });

    test('other schemes and plain locations are left alone', () {
      expect(customSchemeLocation(Uri.parse('https://example.com/quiz/create')), isNull);
      expect(customSchemeLocation(Uri.parse('/quiz/create')), isNull);
    });
  });

  group('router redirect', () {
    Future<List<String>> open(WidgetTester tester, String initial) async {
      final seen = <String>[];
      final router = GoRouter(
        initialLocation: initial,
        redirect: (context, state) => customSchemeLocation(state.uri),
        routes: [
          GoRoute(path: '/dashboard', builder: (_, _) => const Text('dashboard')),
          GoRoute(
            path: '/quiz/create',
            builder: (_, state) {
              seen.add(state.uri.toString());
              return const Text('create quiz');
            },
          ),
        ],
        errorBuilder: (_, state) => Text('Page not found: ${state.uri}'),
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      return seen;
    }

    testWidgets('host form reaches the screen with its query', (tester) async {
      final seen = await open(tester, 'learnanything://quiz/create?topic=Python&count=5');
      expect(find.text('create quiz'), findsOneWidget);
      expect(seen.single, '/quiz/create?topic=Python&count=5');
    });

    testWidgets('empty-host form still works', (tester) async {
      await open(tester, 'learnanything:///quiz/create');
      expect(find.text('create quiz'), findsOneWidget);
    });

    testWidgets('unknown route still shows the error page', (tester) async {
      await open(tester, 'learnanything://no-such-route');
      expect(find.textContaining('Page not found'), findsOneWidget);
    });

    testWidgets('non-tab deep link pushes onto back stack; tab deep link switches tab (B80)',
        (tester) async {
      final router = GoRouter(
        initialLocation: '/dashboard',
        routes: [
          GoRoute(path: '/dashboard', builder: (_, _) => const Text('dashboard')),
          GoRoute(path: '/learn', builder: (_, _) => const Text('learn')),
          GoRoute(path: '/quiz/create', builder: (_, _) => const Text('create quiz')),
        ],
      );
      addTearDown(router.dispose);
      DeepLinkHandler.instance.bindRouter(router);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      DeepLinkHandler.instance.handleUriForTest(
        Uri.parse('learnanything://quiz/create'),
      );
      await tester.pumpAndSettle();
      expect(find.text('create quiz'), findsOneWidget);
      expect(router.canPop(), isTrue);

      DeepLinkHandler.instance.handleUriForTest(
        Uri.parse('learnanything://learn'),
      );
      await tester.pumpAndSettle();
      expect(find.text('learn'), findsOneWidget);
      expect(router.canPop(), isFalse);
    });
  });
}
