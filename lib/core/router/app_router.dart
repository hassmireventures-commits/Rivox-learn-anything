import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'route_path_observer.dart';
import '../locale/app_localizations_ext.dart';
import '../services/daily_content_service.dart';
import '../services/deep_link_handler.dart';

import '../../features/career/presentation/drill_create_screen.dart';
import '../../features/career/presentation/resume_screener_screen.dart';
import '../../features/career/presentation/skill_matrix_screen.dart';
import '../../features/career/presentation/spoken_practice_screen.dart';
import '../../features/career/presentation/voice_interview_hub_screen.dart';
import '../../features/settings/presentation/backup_settings_screen.dart';
import '../../features/chat/presentation/chat_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/exam/presentation/mock_create_screen.dart';
import '../../features/exam/presentation/study_plan_screen.dart';
import '../../features/history/presentation/history_screen.dart';
import '../../features/learn/presentation/daily_content_detail_screen.dart';
import '../../features/learn/presentation/flashcard_review_screen.dart';
import '../../features/learn/presentation/learn_screen.dart';
import '../../features/learn/presentation/path_detail_screen.dart';
import '../../features/learn/presentation/resource_webview_args.dart';
import '../../features/learn/presentation/resource_webview_screen.dart';
import '../../features/learn/presentation/saved_articles_screen.dart';
import '../../features/learn/presentation/video_search_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/quiz/presentation/create_quiz_screen.dart';
import '../../features/quiz/presentation/quiz_play_screen.dart';
import '../../features/quiz/presentation/results_screen.dart';
import '../../features/settings/presentation/providers_screen.dart';
import '../../features/settings/presentation/settings_hub.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/shell/presentation/you_screen.dart';
import '../../features/legal/presentation/legal_document_screen.dart';
import '../../features/guidance/presentation/help_center_screen.dart';
import '../../features/library/presentation/camera_scan_screen.dart';
import '../../features/library/presentation/my_library_screen.dart';
import '../../features/library/presentation/scan_to_quiz_contract.dart';
import '../../features/notifications/presentation/news_reader_screen.dart';
import '../../features/notifications/presentation/quick_question_screen.dart';
import '../../shared/design_system/rivox_button.dart';
import '../../shared/design_system/rivox_empty_state.dart';
import '../../features/support/presentation/support_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorHomeKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _shellNavigatorAskKey = GlobalKey<NavigatorState>(debugLabel: 'ask');
final _shellNavigatorLearnKey = GlobalKey<NavigatorState>(debugLabel: 'learn');
final _shellNavigatorYouKey = GlobalKey<NavigatorState>(debugLabel: 'you');

/// Zero-duration cut - used only for /splash and /welcome (no spatial context).
///
/// [state] is required so every page carries a real `name:` (its resolved
/// path) — this is what makes [RoutePathObserver] a reliable, general
/// "what screen is on top" signal for imperative pushes, which go_router's
/// own `currentConfiguration.uri` does not reliably update for.
Page<void> _instantPage({
  required Widget child,
  required GoRouterState state,
  LocalKey? key,
}) {
  return CustomTransitionPage<void>(
    key: key,
    name: state.uri.toString(),
    child: child,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        child,
  );
}

/// Standard push - delegates to the platform transition defined in AppTheme.
/// All content routes (quiz, settings, paths, results, …) use this.
Page<void> _pushPage({
  required Widget child,
  required GoRouterState state,
  LocalKey? key,
}) {
  return MaterialPage<void>(key: key, name: state.uri.toString(), child: child);
}

/// Defers touching `FirebaseAnalytics.instance` until a navigation event
/// actually happens, and no-ops until `Firebase.initializeApp()` has
/// resolved. `appRouter` below is a top-level `final`, first evaluated from
/// `main.dart` before `runApp()` — well before Firebase finishes
/// initializing (deferred to `initializeOptionalServices()`, which runs
/// only after `runApp()`). Building `FirebaseAnalyticsObserver` eagerly at
/// that point throws synchronously (`Firebase.app()` has no app yet),
/// aborting `main()` before `runApp()` is ever reached.
class _DeferredAnalyticsObserver extends NavigatorObserver {
  FirebaseAnalyticsObserver? _delegate;

  FirebaseAnalyticsObserver? get _observer {
    if (_delegate != null) return _delegate;
    if (Firebase.apps.isEmpty) return null;
    return _delegate = FirebaseAnalyticsObserver(
      analytics: FirebaseAnalytics.instance,
    );
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _observer?.didPush(route, previousRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _observer?.didPop(route, previousRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _observer?.didRemove(route, previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _observer?.didReplace(newRoute: newRoute, oldRoute: oldRoute);
}

final appRouter = GoRouter(
  initialLocation: '/splash',
  navigatorKey: _rootNavigatorKey,
  // Fold `learnanything://<route>` (host = first segment) into a plain location,
  // otherwise the router finds no route and shows "Page not found" (F27).
  redirect: (context, state) => customSchemeLocation(state.uri),
  observers: [
    // No-op network-wise while Firebase Analytics collection is disabled
    // (default, until the learner opts in via Settings — see
    // app_bootstrap.dart) — the SDK itself gates outgoing calls, so this
    // observer is safe to keep always-registered.
    _DeferredAnalyticsObserver(),
    RoutePathObserver(),
  ],
  routes: [
    GoRoute(
      path: '/splash',
      pageBuilder: (context, state) =>
          _instantPage(child: const SplashScreen(), state: state),
    ),
    GoRoute(
      path: '/welcome',
      pageBuilder: (context, state) =>
          _instantPage(child: const WelcomeScreen(), state: state),
    ),
    GoRoute(path: '/history', redirect: (context, state) => '/you'),
    GoRoute(path: '/chat', redirect: (context, state) => '/ask'),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          navigatorKey: _shellNavigatorHomeKey,
          routes: [
            GoRoute(
              path: '/dashboard',
              // Deliberately no `name:` here (unlike _pushPage/_instantPage) —
              // see RoutePathObserver's doc comment: shell-tab pages must
              // stay unnamed so `currentRoutePath` reliably means "nothing
              // pushed on top of a shell tab" regardless of which tab is
              // active or how tabs were switched.
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: DashboardScreen()),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorAskKey,
          routes: [
            GoRoute(
              path: '/ask',
              pageBuilder: (context, state) {
                final prompt = state.uri.queryParameters['prompt'];
                return NoTransitionPage(
                  child: ChatScreen(initialPrompt: prompt),
                );
              },
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorLearnKey,
          routes: [
            GoRoute(
              path: '/learn',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: LearnScreen()),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _shellNavigatorYouKey,
          routes: [
            GoRoute(
              path: '/you',
              pageBuilder: (context, state) =>
                  const NoTransitionPage(child: YouScreen()),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/saved-articles',
      pageBuilder: (context, state) =>
          _pushPage(child: const SavedArticlesScreen(), state: state),
    ),
    GoRoute(
      path: '/flashcards',
      pageBuilder: (context, state) {
        final goal = state.uri.queryParameters['goal'];
        return _pushPage(
          child: FlashcardReviewScreen(goalMode: goal),
          state: state,
        );
      },
    ),
    GoRoute(
      path: '/resource',
      pageBuilder: (context, state) {
        final extra = state.extra;
        late final String url;
        late final String title;
        late final String topic;
        if (extra is ResourceWebViewArgs) {
          url = extra.url;
          title = extra.title;
          topic = extra.topic;
        } else {
          url = (state.uri.queryParameters['url'] ?? '').trim();
          title = (state.uri.queryParameters['title'] ?? 'Resource').trim();
          topic = (state.uri.queryParameters['topic'] ?? '').trim();
        }
        return _pushPage(
          child: ResourceWebViewScreen(
            url: url,
            title: title.isEmpty ? 'Resource' : title,
            topic: topic,
          ),
          state: state,
        );
      },
    ),
    GoRoute(
      path: '/news',
      pageBuilder: (context, state) => _pushPage(
        child: NewsReaderScreen(
          url: (state.uri.queryParameters['u'] ?? '').trim(),
          title: (state.uri.queryParameters['t'] ?? '').trim(),
        ),
        state: state,
      ),
    ),
    GoRoute(
      path: '/daily-content',
      pageBuilder: (context, state) {
        final extra = state.extra;
        DailyContentPack? pack;
        DailyContentItem? item;
        if (extra is DailyContentPack) {
          pack = extra;
        } else if (extra is DailyContentItem) {
          item = extra;
        }
        return _pushPage(
          child: DailyContentDetailScreen(initialPack: pack, initialItem: item),
          state: state,
        );
      },
    ),
    GoRoute(
      path: '/quick-question',
      pageBuilder: (context, state) => _pushPage(
        child: QuickQuestionScreen(payload: state.uri.queryParameters['p'] ?? ''),
        state: state,
      ),
    ),
    GoRoute(
      path: '/paths/:id',
      pageBuilder: (context, state) => _pushPage(
        child: PathDetailScreen(pathId: state.pathParameters['id']!),
        state: state,
      ),
    ),
    GoRoute(
      path: '/quiz/create',
      pageBuilder: (context, state) {
        final extra = state.extra;
        final args = extra is CreateQuizArgs ? extra : null;
        final topic = args?.initialTopic ?? state.uri.queryParameters['topic'];
        return _pushPage(
          child: CreateQuizScreen(
            initialTopic: topic,
            initialGroundingText: args?.groundingText,
            autoGenerate: args?.autoGenerate ?? false,
          ),
          state: state,
        );
      },
    ),
    GoRoute(
      path: '/quiz/play/:id',
      pageBuilder: (context, state) => _pushPage(
        child: QuizPlayScreen(
          quizId: state.pathParameters['id']!,
          voiceMode: state.uri.queryParameters['voice'] == '1',
          interviewPersona: state.uri.queryParameters['persona'],
          scoringTone: state.uri.queryParameters['tone'],
        ),
        state: state,
      ),
    ),
    GoRoute(
      path: '/quiz/results/:id',
      pageBuilder: (context, state) => _pushPage(
        child: ResultsScreen(
          quizId: state.pathParameters['id']!,
          voiceInterview: state.uri.queryParameters['voice'] == '1',
          interviewPersona: state.uri.queryParameters['persona'],
        ),
        state: state,
      ),
    ),
    GoRoute(
      path: '/settings',
      pageBuilder: (context, state) =>
          _pushPage(child: const SettingsScreen(), state: state),
    ),
    GoRoute(
      path: '/settings/study',
      pageBuilder: (context, state) => _pushPage(
        child: const SettingsScreen(hub: SettingsHub.study),
        state: state,
      ),
    ),
    GoRoute(
      path: '/settings/account',
      pageBuilder: (context, state) => _pushPage(
        child: const SettingsScreen(hub: SettingsHub.account),
        state: state,
      ),
    ),
    GoRoute(
      path: '/settings/ai',
      pageBuilder: (context, state) => _pushPage(
        child: const SettingsScreen(hub: SettingsHub.ai),
        state: state,
      ),
    ),
    GoRoute(
      path: '/exam/mock/create',
      pageBuilder: (context, state) =>
          _pushPage(child: const MockCreateScreen(), state: state),
    ),
    GoRoute(
      path: '/exam/plan',
      pageBuilder: (context, state) =>
          _pushPage(child: const StudyPlanScreen(), state: state),
    ),
    GoRoute(
      path: '/career/matrix',
      pageBuilder: (context, state) =>
          _pushPage(child: const SkillMatrixScreen(), state: state),
    ),
    GoRoute(
      path: '/career/resume',
      pageBuilder: (context, state) =>
          _pushPage(child: const ResumeScreenerScreen(), state: state),
    ),
    GoRoute(
      path: '/career/voice-interview',
      pageBuilder: (context, state) =>
          _pushPage(child: const VoiceInterviewHubScreen(), state: state),
    ),
    GoRoute(
      path: '/career/spoken-practice',
      pageBuilder: (context, state) =>
          _pushPage(child: const SpokenPracticeScreen(), state: state),
    ),
    GoRoute(
      path: '/career/drill/create',
      pageBuilder: (context, state) =>
          _pushPage(child: const DrillCreateScreen(), state: state),
    ),
    GoRoute(
      path: '/settings/providers',
      pageBuilder: (context, state) =>
          _pushPage(child: const ProvidersScreen(), state: state),
    ),
    GoRoute(
      path: '/settings/backup',
      pageBuilder: (context, state) =>
          _pushPage(child: const BackupSettingsScreen(), state: state),
    ),
    GoRoute(
      path: '/legal/:docId',
      pageBuilder: (context, state) => _pushPage(
        child: LegalDocumentScreen(documentId: state.pathParameters['docId']!),
        state: state,
      ),
    ),
    GoRoute(
      path: '/help',
      pageBuilder: (context, state) =>
          _pushPage(child: const HelpCenterScreen(), state: state),
    ),
    GoRoute(
      path: '/library',
      pageBuilder: (context, state) {
        final goal = state.uri.queryParameters['goal'];
        return _pushPage(
          child: MyLibraryScreen(initialGoalMode: goal),
          state: state,
        );
      },
    ),
    GoRoute(
      path: '/library/scan',
      pageBuilder: (context, state) => _pushPage(
        child: CameraScanScreen(
          returnImage: state.uri.queryParameters['photo'] == '1',
          instantQuizMode: state.uri.queryParameters['instantQuiz'] == '1',
        ),
        state: state,
      ),
    ),
    GoRoute(
      path: '/support',
      pageBuilder: (context, state) =>
          _pushPage(child: const SupportScreen(), state: state),
    ),
    GoRoute(
      path: '/video',
      pageBuilder: (context, state) => _pushPage(
        child: VideoSearchScreen(
          topic: (state.uri.queryParameters['q'] ?? '').trim(),
        ),
        state: state,
      ),
    ),
    GoRoute(
      path: '/history-full',
      pageBuilder: (context, state) =>
          _pushPage(child: const HistoryScreen(), state: state),
    ),
  ],
  errorBuilder: (context, state) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: RivoxEmptyState(
        icon: Icons.explore_off_rounded,
        title: l10n.routerPageNotFound(state.uri.toString()),
        action: RivoxButton(
          label: l10n.commonGoHome,
          icon: Icons.home_rounded,
          onPressed: () => context.go('/dashboard'),
        ),
      ),
    );
  },
);
