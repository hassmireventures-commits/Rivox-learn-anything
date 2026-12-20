import 'package:ai_quiz_app/core/knowledge_graph/concept_mastery_map.dart';
import 'package:ai_quiz_app/core/services/learner_memory.dart';
import 'package:ai_quiz_app/shared/widgets/dashboard/concept_mastery_map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

LearnerMemorySnapshot _snapshot({
  String goal = 'NEET Biology & Chemistry',
  List<String> primaryTopics = const [],
  List<LibrarySourceRef> librarySources = const [],
  Map<String, int> topicAccuracy = const {},
  List<String> frequentlyMissed = const [],
  int currentStreak = 4,
  int longestStreak = 9,
}) {
  return LearnerMemorySnapshot(
    goalMode: 'exam_prep',
    goalContextLabel: goal,
    primaryTopics: primaryTopics,
    librarySources: librarySources,
    topicAccuracy: topicAccuracy,
    frequentlyMissed: frequentlyMissed,
    currentStreak: currentStreak,
    longestStreak: longestStreak,
    recentDailyTopics: const [],
    computedAt: DateTime(2026, 12, 16),
  );
}

void main() {
  group('ConceptMasteryMap.fromSnapshot', () {
    test('groups topics into mastered, developing, focus, and untested', () {
      final map = ConceptMasteryMap.fromSnapshot(
        _snapshot(
          primaryTopics: const ['Cell Cycle', 'Genetics', 'Ecology'],
          librarySources: const [
            LibrarySourceRef(title: 'NCERT Biology Ch 4', type: 'notes'),
            LibrarySourceRef(title: 'Organic Summary', type: 'book'),
          ],
          topicAccuracy: const {
            'Cell Cycle': 92,
            'Enzymes': 80,
            'Genetics': 68,
            'Thermodynamics': 50,
            'Photosynthesis': 42,
          },
          frequentlyMissed: const ['Mitosis', 'genetics'],
        ),
      );

      expect(map.mastered.map((n) => n.topic), ['Cell Cycle', 'Enzymes']);
      expect(map.developing.map((n) => n.topic), ['Thermodynamics']);
      // 'genetics' is frequentlyMissed so it moves into focus despite 68%.
      expect(
        map.focus.map((n) => n.topic),
        ['Mitosis', 'Genetics', 'Photosynthesis'],
      );
      expect(map.focus[1].accuracy, 68);
      expect(map.focus[1].isFrequentlyMissed, isTrue);
      expect(map.untested.map((n) => n.topic), ['Ecology']);
      expect(map.librarySourcesCount, 2);
      expect(map.topWeakTopic?.topic, 'Mitosis');
    });

    test('topWeakTopic falls back to developing when focus is empty', () {
      final map = ConceptMasteryMap.fromSnapshot(
        _snapshot(
          topicAccuracy: const {
            'Algebra': 88,
            'Calculus': 62,
            'Vectors': 74,
          },
        ),
      );

      expect(map.focus, isEmpty);
      expect(map.topWeakTopic?.topic, 'Calculus');
    });

    test('returns empty state cleanly when snapshot has no topics', () {
      final map = ConceptMasteryMap.fromSnapshot(_snapshot(goal: ''));

      expect(map.hasAnyNodes, isFalse);
      expect(map.totalMappedTopics, 0);
      expect(map.topWeakTopic, isNull);
    });
  });

  group('ConceptMasteryMap widgets', () {
    testWidgets('summary card displays counts and triggers weak topic CTA', (
      tester,
    ) async {
      final map = ConceptMasteryMap.fromSnapshot(
        _snapshot(
          librarySources: const [
            LibrarySourceRef(title: 'Lecture Notes', type: 'notes'),
          ],
          topicAccuracy: const {
            'Limits': 90,
            'Integrals': 64,
            'Series': 38,
          },
          frequentlyMissed: const ['Series'],
        ),
      );

      var opened = false;
      String? practised;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ConceptMasterySummaryBody(
                map: map,
                onOpenExplorer: () => opened = true,
                onPractiseTopic: (topic) => practised = topic,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Concept Mastery Map'), findsOneWidget);
      expect(find.text('1 source'), findsOneWidget);
      expect(find.text('Mastered 1'), findsOneWidget);
      expect(find.text('Developing 1'), findsOneWidget);
      expect(find.text('Focus 1'), findsOneWidget);

      await tester.tap(find.text('Practise weak topic'));
      await tester.pump();
      expect(practised, 'Series');

      await tester.tap(find.text('Explore map'));
      await tester.pump();
      expect(opened, isTrue);
    });

    testWidgets('explorer sheet renders tiers and routes weak topic CTA', (
      tester,
    ) async {
      final map = ConceptMasteryMap.fromSnapshot(
        _snapshot(
          librarySources: const [
            LibrarySourceRef(title: 'Biology Notes', type: 'notes'),
          ],
          topicAccuracy: const {
            'Osmosis': 85,
            'Mitosis': 70,
            'Krebs Cycle': 40,
          },
          frequentlyMissed: const ['Krebs Cycle'],
        ),
      );

      String? practised;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ConceptMasteryExplorerSheet(
              map: map,
              onPractiseTopic: (topic) => practised = topic,
            ),
          ),
        ),
      );

      expect(find.text('Focus needed (1)'), findsOneWidget);
      await tester.tap(find.text('Practise weak topic').first);
      await tester.pump();
      expect(practised, 'Krebs Cycle');

      await tester.scrollUntilVisible(
        find.text('Developing (50% to 79%) (1)'),
        200,
      );
      expect(find.text('Developing (50% to 79%) (1)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Mastered (80%+) (1)'),
        200,
      );
      expect(find.text('Mastered (80%+) (1)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Connected Library (1 source)'),
        200,
      );
      expect(find.text('Connected Library (1 source)'), findsOneWidget);
    });

    testWidgets('explorer sheet shows empty state when no topics exist', (
      tester,
    ) async {
      final map = ConceptMasteryMap.fromSnapshot(_snapshot(goal: ''));
      var started = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ConceptMasteryExplorerSheet(
              map: map,
              onPractiseTopic: (_) {},
              onStartQuiz: () => started = true,
            ),
          ),
        ),
      );

      expect(find.text('Your concept map is ready to grow'), findsOneWidget);
      await tester.tap(find.text('Start a quiz'));
      await tester.pump();
      expect(started, isTrue);
    });
  });
}
