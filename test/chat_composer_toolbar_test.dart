import 'package:ai_quiz_app/features/chat/presentation/chat_composer_toolbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host({
    bool enabled = true,
    bool sending = false,
    bool busyAttaching = false,
    bool recording = false,
    VoidCallback? onMic,
    VoidCallback? onCamera,
    VoidCallback? onFile,
    VoidCallback? onQuizMe,
    VoidCallback? onSend,
    VoidCallback? onStop,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: ChatComposerToolbar(
            enabled: enabled,
            sending: sending,
            busyAttaching: busyAttaching,
            recording: recording,
            onCamera: onCamera ?? () {},
            onFile: onFile ?? () {},
            onMic: onMic,
            onQuizMe: onQuizMe ?? () {},
            onSend: onSend ?? () {},
            onStop: onStop ?? () {},
          ),
        ),
      ),
    );
  }

  Future<void> pumpNarrow(WidgetTester tester, Widget child) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(child);
  }

  testWidgets('tools stay behind the plus until it is opened', (tester) async {
    await pumpNarrow(tester, host(onMic: () {}));

    expect(find.byTooltip('More tools'), findsOneWidget);
    expect(find.byTooltip('Send'), findsOneWidget);
    expect(find.byTooltip('Take a photo'), findsNothing);

    await tester.tap(find.byTooltip('More tools'));
    await tester.pump();

    expect(find.byTooltip('Close tools'), findsOneWidget);
    expect(find.byTooltip('Take a photo'), findsOneWidget);
    expect(find.byTooltip('Upload a file'), findsOneWidget);
    expect(find.byTooltip('Speak your question'), findsOneWidget);
    expect(find.byTooltip('Live conversation'), findsOneWidget);
    expect(find.byTooltip('Quiz me'), findsOneWidget);
    expect(find.byTooltip('Send'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('camera and file call their own actions', (tester) async {
    var camera = 0;
    var file = 0;
    await pumpNarrow(tester, host(onCamera: () => camera++, onFile: () => file++));

    await tester.tap(find.byTooltip('More tools'));
    await tester.pump();
    await tester.ensureVisible(find.byTooltip('Take a photo'));
    await tester.ensureVisible(find.byTooltip('Upload a file'));
    await tester.pump();
    await tester.tap(find.byTooltip('Take a photo'));
    await tester.tap(find.byTooltip('Upload a file'));
    expect(camera, 1);
    expect(file, 1);
  });

  testWidgets('a photo in progress disables camera and file, and send stays', (tester) async {
    var camera = 0;
    var file = 0;
    var sent = 0;
    await pumpNarrow(
      tester,
      host(
        busyAttaching: true,
        onCamera: () => camera++,
        onFile: () => file++,
        onSend: () => sent++,
      ),
    );

    await tester.tap(find.byTooltip('More tools'));
    await tester.pump();
    await tester.ensureVisible(find.byTooltip('Take a photo'));
    await tester.ensureVisible(find.byTooltip('Upload a file'));
    await tester.pump();
    await tester.tap(find.byTooltip('Take a photo'));
    await tester.tap(find.byTooltip('Upload a file'));
    await tester.tap(find.byTooltip('Send'));
    expect(camera, 0);
    expect(file, 0);
    expect(sent, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('while a reply is in flight the send button stops it', (tester) async {
    var stopped = 0;
    await pumpNarrow(tester, host(sending: true, onStop: () => stopped++));
    expect(find.byTooltip('Stop'), findsOneWidget);
    expect(find.byTooltip('Take a photo'), findsNothing);
    await tester.tap(find.byTooltip('Stop'));
    expect(stopped, 1);
  });
}
