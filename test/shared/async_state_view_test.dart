import 'package:ai_quiz_app/core/error/app_exception.dart';
import 'package:ai_quiz_app/core/theme/app_theme.dart';
import 'package:ai_quiz_app/l10n/app_localizations.dart';
import 'package:ai_quiz_app/shared/widgets/async_state_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('shows loading indicator when loading is true', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const AsyncStateView(
          loading: true,
          child: Text('Loaded content'),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loaded content'), findsNothing);
  });

  testWidgets('shows friendly error, Retry callback, and details toggle', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      _wrap(
        AsyncStateView(
          loading: false,
          error: StateError('low level socket failure 0x42'),
          onRetry: () => retried = true,
          child: const Text('Loaded content'),
        ),
      ),
    );

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.textContaining('0x42'), findsNothing);

    await tester.tap(find.text('Show details'));
    await tester.pumpAndSettle();
    expect(find.textContaining('0x42'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(retried, isTrue);
  });

  testWidgets('maps NoInternetException to friendly offline copy', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const AsyncStateView(
          loading: false,
          error: NoInternetException(),
          child: Text('Loaded content'),
        ),
      ),
    );
    expect(
      find.text(
        'No internet connection. Check your network and try again.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows empty widget when isEmpty is true', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const AsyncStateView(
          loading: false,
          isEmpty: true,
          empty: Text('Nothing yet'),
          child: Text('Loaded content'),
        ),
      ),
    );
    expect(find.text('Nothing yet'), findsOneWidget);
    expect(find.text('Loaded content'), findsNothing);
  });

  testWidgets('shows child when data is ready', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const AsyncStateView(
          loading: false,
          child: Text('Loaded content'),
        ),
      ),
    );
    expect(find.text('Loaded content'), findsOneWidget);
  });
}
