import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/shared/design_system/design_system.dart';

import 'ui_invariants/pump_screen.dart';

void main() {
  testWidgets('the default AppCard is glass, a coloured one stays tonal, glass:false opts out', (tester) async {
    await pumpScreen(
      tester,
      const Scaffold(
        body: Column(
          children: [
            AppCard(child: Text('plain')),
            AppCard(glass: true, child: Text('glass')),
            AppCard(color: Colors.red, child: Text('coloured')),
            AppCard(glass: false, child: Text('optout')),
          ],
        ),
      ),
    );
    await tester.pump();
    // plain and glass are glass; the coloured card and the opt-out are not.
    expect(find.byType(GlassSurfaceCard), findsNWidgets(2));
    expect(find.text('coloured'), findsOneWidget);
    expect(find.text('optout'), findsOneWidget);
    expect(find.text('plain'), findsOneWidget);
    expect(find.text('glass'), findsOneWidget);
  });

  testWidgets('a tappable glass card taps and announces once', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpScreen(
      tester,
      Scaffold(
        body: AppCard(
          glass: true,
          onTap: () => taps++,
          semanticsLabel: 'Open thing',
          child: const Text('Open thing'),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Open thing'));
    expect(taps, 1);
    expect(find.bySemanticsLabel('Open thing'), findsOneWidget);
    handle.dispose();
  });
}
