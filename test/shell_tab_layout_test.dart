import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Same layout contract as [DashboardScreen] / [DashboardPageScaffold] in the shell.
Widget _shellTabBody({required String label}) {
  return SizedBox.expand(
    child: Column(
      children: [
        SizedBox(
          height: 112,
          width: double.infinity,
          child: Material(child: Center(child: Text(label))),
        ),
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: Text('$label content')),
            ],
          ),
        ),
      ],
    ),
  );
}

GoRouter _shellRouter() {
  final root = GlobalKey<NavigatorState>();
  final homeKey = GlobalKey<NavigatorState>(debugLabel: 'home');
  final youKey = GlobalKey<NavigatorState>(debugLabel: 'you');
  return GoRouter(
    navigatorKey: root,
    initialLocation: '/dashboard',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => Scaffold(
          body: SizedBox.expand(child: shell),
          bottomNavigationBar: const SizedBox(height: 56),
        ),
        branches: [
          StatefulShellBranch(
            navigatorKey: homeKey,
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (_, _) => _shellTabBody(label: 'Today'),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: youKey,
            routes: [
              GoRoute(
                path: '/you',
                builder: (_, _) => _shellTabBody(label: 'You'),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

void main() {
  testWidgets('shell tab body expands inside indexed stack', (tester) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: _shellRouter()));
    await tester.pumpAndSettle();

    expect(find.text('Today content'), findsOneWidget);
    final scrollBox = tester.renderObject<RenderBox>(find.byType(CustomScrollView));
    expect(scrollBox.size.height, greaterThan(200));
    expect(tester.takeException(), isNull);

    final router = GoRouter.of(tester.element(find.text('Today content')));
    router.go('/you');
    await tester.pumpAndSettle();
    expect(find.text('You content'), findsOneWidget);
  });
}
