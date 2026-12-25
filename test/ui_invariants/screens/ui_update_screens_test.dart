import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/constants/quiz_kind.dart';
import 'package:ai_quiz_app/core/providers/ai_platform_providers.dart';
import 'package:ai_quiz_app/core/providers/app_providers.dart';
import 'package:ai_quiz_app/core/services/ad_service.dart';
import 'package:ai_quiz_app/core/services/voice_interview_entitlement.dart';
import 'package:ai_quiz_app/core/theme/app_theme.dart';
import 'package:ai_quiz_app/core/theme/rivox_palettes.dart';
import 'package:ai_quiz_app/data/local/models/ai_provider_config.dart';
import 'package:ai_quiz_app/data/local/models/learner_profile.dart';
import 'package:ai_quiz_app/data/local/models/learning_path.dart';
import 'package:ai_quiz_app/data/local/models/question.dart';
import 'package:ai_quiz_app/data/local/models/quiz_session.dart';
import 'package:ai_quiz_app/data/local/models/user_profile.dart';
import 'package:ai_quiz_app/data/local/repositories/goal_progress_repository.dart';
import 'package:ai_quiz_app/data/local/repositories/knowledge_repository.dart';
import 'package:ai_quiz_app/data/local/repositories/learner_repository.dart';
import 'package:ai_quiz_app/data/local/repositories/profile_repository.dart';
import 'package:ai_quiz_app/data/local/repositories/provider_repository.dart';
import 'package:ai_quiz_app/data/local/repositories/quiz_repository.dart';
import 'package:ai_quiz_app/data/local/repositories/stats_repository.dart';
import 'package:ai_quiz_app/data/ml/recommendation_engine.dart';
import 'package:ai_quiz_app/data/remote/ai/learning_orchestrator.dart';
import 'package:ai_quiz_app/features/career/presentation/voice_interview_hub_screen.dart';
import 'package:ai_quiz_app/features/history/presentation/history_screen.dart';
import 'package:ai_quiz_app/features/onboarding/presentation/splash_screen.dart';
import 'package:ai_quiz_app/features/quiz/presentation/results_screen.dart';
import 'package:ai_quiz_app/features/shell/presentation/you_screen.dart';
import 'package:ai_quiz_app/shared/widgets/bottom_native_ad_slot.dart';
import 'package:ai_quiz_app/shared/widgets/share_card.dart';

import '../invariants.dart';
import '../pump_screen.dart';

class _FakeGoalProgressRepo extends Fake implements GoalProgressRepository {
  _FakeGoalProgressRepo(this.themes);
  final List<String> themes;

  @override
  Future<List<String>> interviewDrillThemes({int limit = 6}) async => themes;
}

class _FakeKnowledgeRepo extends Fake implements KnowledgeRepository {
  _FakeKnowledgeRepo({this.hasResume = true});
  final bool hasResume;

  @override
  Future<bool> hasIndexedType(String goalMode, String type) async =>
      hasResume && type == 'resume';
}

class _FakeLearnerRepo extends Fake implements LearnerRepository {
  @override
  Future<LearnerProfile> getOrCreateProfile() async =>
      LearnerProfile()
        ..goalMode = 'career'
        ..goalContext =
            'Staff Distributed Systems & Platform Reliability Architect';

  @override
  Future<LearningPath?> getPath(String uuid) async => null;
}

class _FakeHistoryQuizRepo extends Fake implements QuizRepository {
  _FakeHistoryQuizRepo({required this.sessions, required this.totalCount});
  final List<QuizSession> sessions;
  final int totalCount;

  @override
  Future<int> countHistory({
    String? search,
    String? difficulty,
    String? quizKind,
    DateTime? from,
    DateTime? to,
  }) async => totalCount;

  @override
  Future<List<QuizSession>> getHistory({
    String? search,
    String? difficulty,
    String? quizKind,
    DateTime? from,
    DateTime? to,
    int offset = 0,
    int limit = 20,
  }) async {
    if (offset >= sessions.length) return [];
    final end = (offset + limit).clamp(0, sessions.length);
    return sessions.sublist(offset, end);
  }
}

class _FakeResultsQuizRepo extends Fake implements QuizRepository {
  _FakeResultsQuizRepo(this.session, this.questions);
  final QuizSession session;
  final List<Question> questions;

  @override
  Future<QuizSession?> getSession(String uuid) async => session;

  @override
  Future<List<Question>> getQuestions(String quizUuid) async => questions;

  @override
  Future<void> reconcileStimulusAnswers({
    required List<Question> questions,
    QuizSession? session,
  }) async {}
}

class _FakeStatsRepo extends Fake implements StatsRepository {
  _FakeStatsRepo(this.stats);
  final DashboardStats stats;

  @override
  Future<DashboardStats> getDashboardStats() async => stats;
}

class _FailingProfileRepo extends Fake implements ProfileRepository {
  @override
  Future<UserProfile?> getProfile() async => throw StateError('db read failed');
}

class _FakeProviderRepo extends Fake implements ProviderRepository {
  @override
  Future<AiProviderConfig?> ensureBuiltInSeeded() async => null;
}

class _FakeLearningOrchestrator extends Fake implements LearningOrchestrator {
  @override
  Future<void> ensureStrategies() async {}
}

class _FakeRecommendationEngine extends Fake implements RecommendationEngine {
  @override
  Future<void> refreshRecommendations() async {}
}

class _FakeAdService extends ChangeNotifier implements AdService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

QuizSession _sampleSession({
  required String uuid,
  required String topic,
  String quizKind = QuizKind.quick,
  int count = 5,
  int correct = 4,
  double accuracy = 80,
  double? avgWpm,
  int? fillers,
}) {
  return QuizSession()
    ..uuid = uuid
    ..topic = topic
    ..difficulty = 'hard'
    ..questionType = quizKind == QuizKind.interview ? 'interview' : 'mcq'
    ..questionCount = count
    ..language = 'English'
    ..randomizeQuestions = false
    ..randomizeOptions = false
    ..generateExplanations = true
    ..score = correct
    ..correctCount = correct
    ..wrongCount = count - correct
    ..accuracy = accuracy
    ..scorePercent = accuracy
    ..timeTakenSeconds = 185
    ..startedAt = DateTime(2026, 12, 20, 10, 0)
    ..completedAt = DateTime(2026, 12, 20, 10, 3)
    ..source = 'solo'
    ..quizKind = quizKind
    ..avgWordsPerMinute = avgWpm
    ..totalFillerWords = fillers;
}

DashboardStats _sampleStats({int xp = 1284}) => DashboardStats(
  quizzesAttempted: 12,
  accuracy: 84,
  averageScore: 84,
  topicsCovered: 7,
  totalQuestionsSolved: 64,
  currentStreak: 12,
  longestStreak: 14,
  weeklyActivity: const [],
  activityTrend: const [],
  difficultyDistribution: const {},
  topicBreakdown: const {},
  recentQuizzes: const [],
  xp: xp,
  thisWeekXp: 180,
  weekPlace: 1,
  activeToday: true,
);

List<Override> _adOverrides() => [
  adServiceProvider.overrideWith((ref) => _FakeAdService()),
  adSlotBuilderProvider.overrideWithValue(
    (context, slotId, epoch) => const SizedBox.shrink(),
  ),
];

Widget _withDisabledAnimations(Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child,
  ),
);

void main() {
  late Directory tempDocs;

  setUp(() async {
    tempDocs = Directory.systemTemp.createTempSync('rivox_ui_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tempDocs.path,
        );
    await VoiceInterviewEntitlement.instance.resetForDebug();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    if (tempDocs.existsSync()) {
      try {
        tempDocs.deleteSync(recursive: true);
      } catch (_) {}
    }
  });

  group('VoiceInterviewHubScreen invariants & break-ui', () {
    final longThemes = [
      'Distributed consensus, Raft log replication, & multi-region failover',
      'API gateway rate limiting, token buckets, and backpressure cascades',
      'Behavioral & role fit',
    ];
    for (final variant in ScreenVariant.matrix) {
      testWidgets('active state ${variant.name}', (tester) async {
        await pumpScreen(
          tester,
          _withDisabledAnimations(const VoiceInterviewHubScreen()),
          variant: variant,
          overrides: [
            goalProgressRepositoryProvider.overrideWithValue(
              _FakeGoalProgressRepo(longThemes),
            ),
            knowledgeRepositoryProvider.overrideWithValue(
              _FakeKnowledgeRepo(hasResume: true),
            ),
            learnerRepositoryProvider.overrideWithValue(_FakeLearnerRepo()),
          ],
          asyncWarmup: const Duration(milliseconds: 50),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump();
        await expectUiInvariants(
          tester,
          label: 'VoiceInterviewHubScreen active ${variant.name}',
        );
      });
    }

    for (final variant in [
      ScreenVariant.compactLight,
      ScreenVariant.compactDark,
    ]) {
      testWidgets('used/locked state ${variant.name}', (tester) async {
        await tester.runAsync(
          () => VoiceInterviewEntitlement.instance.markFreeSessionUsed(
            personaId: 'tech',
          ),
        );
        await pumpScreen(
          tester,
          _withDisabledAnimations(const VoiceInterviewHubScreen()),
          variant: variant,
          overrides: [
            goalProgressRepositoryProvider.overrideWithValue(
              _FakeGoalProgressRepo(const []),
            ),
            knowledgeRepositoryProvider.overrideWithValue(
              _FakeKnowledgeRepo(hasResume: false),
            ),
            learnerRepositoryProvider.overrideWithValue(_FakeLearnerRepo()),
          ],
          asyncWarmup: const Duration(milliseconds: 50),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump();
        await expectUiInvariants(
          tester,
          label: 'VoiceInterviewHubScreen used ${variant.name}',
        );
      });
    }
  });

  group('YouScreen invariants', () {
    for (final variant in ScreenVariant.matrix) {
      testWidgets('invariants ${variant.name}', (tester) async {
        await pumpScreen(
          tester,
          Scaffold(
            body: Builder(
              builder: (context) => ColoredBox(
                color: Theme.of(context).colorScheme.surface,
                child: const YouScreen(),
              ),
            ),
          ),
          variant: variant,
          overrides: _adOverrides(),
        );
        await tester.pumpAndSettle();
        await expectUiInvariants(
          tester,
          label: 'YouScreen ${variant.name}',
        );
      });
    }
  });

  group('HistoryScreen invariants & break-ui', () {
    final worstCaseSessions = [
      _sampleSession(
        uuid: 'h1',
        topic:
            'Aleksandra Wisniewska-Kowalczyk: Distributed Consensus, Raft, & Fault-Tolerant Replication Architecture',
        quizKind: QuizKind.mock,
        count: 25,
        correct: 21,
        accuracy: 84,
      ),
      _sampleSession(
        uuid: 'h2',
        topic: 'Jo',
        quizKind: QuizKind.interview,
        count: 1,
        correct: 1,
        accuracy: 100,
      ),
      _sampleSession(
        uuid: 'h3',
        topic: 'Module 4: Zero-Downtime Blue/Green Database Schema Migrations',
        quizKind: QuizKind.module,
        count: 10,
        correct: 7,
        accuracy: 70,
      ),
    ];

    for (final variant in ScreenVariant.matrix) {
      testWidgets('large count 1,284 & long names ${variant.name}', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          const HistoryScreen(),
          variant: variant,
          overrides: [
            ..._adOverrides(),
            quizRepositoryProvider.overrideWithValue(
              _FakeHistoryQuizRepo(
                sessions: worstCaseSessions,
                totalCount: 1284,
              ),
            ),
          ],
          asyncWarmup: const Duration(milliseconds: 50),
        );
        await tester.pumpAndSettle();
        await expectUiInvariants(
          tester,
          label: 'HistoryScreen worst-case ${variant.name}',
        );
      });
    }

    for (final scenario in [
      (name: 'empty_0', sessions: <QuizSession>[], count: 0),
      (name: 'single_1', sessions: [worstCaseSessions[1]], count: 1),
    ]) {
      testWidgets('${scenario.name} at 360_text200', (tester) async {
        await pumpScreen(
          tester,
          const HistoryScreen(),
          variant: ScreenVariant.largeText,
          overrides: [
            ..._adOverrides(),
            quizRepositoryProvider.overrideWithValue(
              _FakeHistoryQuizRepo(
                sessions: scenario.sessions,
                totalCount: scenario.count,
              ),
            ),
          ],
          asyncWarmup: const Duration(milliseconds: 50),
        );
        await tester.pumpAndSettle();
        await expectUiInvariants(
          tester,
          label: 'HistoryScreen ${scenario.name}',
        );
      });
    }
  });

  group('ResultsScreen (voiceResults: true) invariants & break-ui', () {
    final voiceSession = _sampleSession(
      uuid: 'voice-res-1',
      topic:
          'Voice interview (Technical · Staff Distributed Systems & Platform Reliability Architect): Raft & Backpressure',
      quizKind: QuizKind.interview,
      count: 6,
      correct: 5,
      accuracy: 83.3,
      avgWpm: 142,
      fillers: 3,
    );
    final voiceQuestions = [
      Question()
        ..quizUuid = 'voice-res-1'
        ..orderIndex = 0
        ..text =
            'Walk through how you diagnose tail-latency amplification across multi-AZ microservice fan-outs without causing cascading retry storms.'
        ..optionsJson = jsonEncode(['__open__'])
        ..correctIndex = 0
        ..type = 'behavioral'
        ..userAnswer =
            'We added adaptive circuit breakers with jittered exponential backoff and client-side token-bucket retry budgets.'
        ..isCorrect = true
        ..aiScore = 0.88
        ..explanation =
            'Strong concrete mention of retry budgets and jittered backoff.',
    ];

    for (final variant in ScreenVariant.matrix) {
      testWidgets('voiceResults tech ${variant.name}', (tester) async {
        final stats = _sampleStats();
        await pumpScreen(
          tester,
          const ResultsScreen(
            quizId: 'voice-res-1',
            voiceInterview: true,
            interviewPersona: 'tech',
          ),
          variant: variant,
          overrides: [
            ..._adOverrides(),
            quizRepositoryProvider.overrideWithValue(
              _FakeResultsQuizRepo(voiceSession, voiceQuestions),
            ),
            statsRepositoryProvider.overrideWithValue(_FakeStatsRepo(stats)),
            dashboardStatsProvider.overrideWith((ref) async => stats),
            learnerRepositoryProvider.overrideWithValue(_FakeLearnerRepo()),
          ],
          asyncWarmup: const Duration(milliseconds: 250),
        );
        await tester.pump(const Duration(milliseconds: 1300));
        await tester.pump();
        await expectUiInvariants(
          tester,
          label: 'ResultsScreen voice tech ${variant.name}',
        );
      });
    }

    for (final variant in [
      ScreenVariant.compactLight,
      ScreenVariant.compactDark,
    ]) {
      testWidgets('voiceResults hr ${variant.name}', (tester) async {
        final stats = _sampleStats();
        await pumpScreen(
          tester,
          const ResultsScreen(
            quizId: 'voice-res-1',
            voiceInterview: true,
            interviewPersona: 'hr',
          ),
          variant: variant,
          overrides: [
            ..._adOverrides(),
            quizRepositoryProvider.overrideWithValue(
              _FakeResultsQuizRepo(voiceSession, voiceQuestions),
            ),
            statsRepositoryProvider.overrideWithValue(_FakeStatsRepo(stats)),
            dashboardStatsProvider.overrideWith((ref) async => stats),
            learnerRepositoryProvider.overrideWithValue(_FakeLearnerRepo()),
          ],
          asyncWarmup: const Duration(milliseconds: 250),
        );
        await tester.pump(const Duration(milliseconds: 1300));
        await tester.pump();
        await expectUiInvariants(
          tester,
          label: 'ResultsScreen voice hr ${variant.name}',
        );
      });
    }
  });

  group('SplashScreen invariants', () {
    for (final variant in ScreenVariant.matrix) {
      testWidgets('error retry state ${variant.name}', (tester) async {
        await pumpScreen(
          tester,
          const SplashScreen(),
          variant: variant,
          overrides: [
            profileRepositoryProvider.overrideWithValue(_FailingProfileRepo()),
            learnerRepositoryProvider.overrideWithValue(_FakeLearnerRepo()),
            providerRepositoryProvider.overrideWithValue(_FakeProviderRepo()),
            learningOrchestratorProvider.overrideWithValue(
              _FakeLearningOrchestrator(),
            ),
            recommendationEngineProvider.overrideWithValue(
              _FakeRecommendationEngine(),
            ),
            statsRepositoryProvider.overrideWithValue(
              _FakeStatsRepo(_sampleStats()),
            ),
          ],
          asyncWarmup: const Duration(milliseconds: 500),
        );
        await tester.pumpAndSettle();
        await expectUiInvariants(
          tester,
          label: 'SplashScreen error ${variant.name}',
        );
      });
    }
  });

  group('ShareCard contrast across all 7 palettes', () {
    double contrastRatio(Color a, Color b) {
      final la = a.computeLuminance();
      final lc = b.computeLuminance();
      return (la > lc ? la + 0.05 : lc + 0.05) /
          (la > lc ? lc + 0.05 : la + 0.05);
    }

    for (final palette in RivoxPalette.values) {
      for (final brightness in Brightness.values) {
        test(
          '${palette.id} ${brightness.name}: ShareCard barColor/onBarColor >= 4.5:1',
          () {
            final scheme = palette.scheme(brightness);
            final bg = AppTheme.barColor(scheme);
            final fg = AppTheme.onBarColor(scheme);
            expect(
              contrastRatio(fg, bg),
              greaterThanOrEqualTo(4.5),
              reason: '${palette.id} ${brightness.name}',
            );
          },
        );
      }
    }

    testWidgets('ShareCard renders without overflow across palettes', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: Center(
            child: buildPathCompletionShareCard(
              pathTitle:
                  'Aleksandra Wisniewska-Kowalczyk: Distributed Systems Mastery',
              moduleCount: 1284,
              currentStreak: 42,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectUiInvariants(tester, label: 'ShareCard worst-case');
    });
  });
}
