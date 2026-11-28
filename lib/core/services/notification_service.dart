import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:isar_community/isar.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../locale/app_localizations_ext.dart';
import '../router/app_navigation.dart';
import '../../l10n/app_localizations.dart';
import '../../data/local/isar_service.dart';
import '../../data/local/models/question.dart';
import '../../data/local/models/quiz_session.dart';
import '../../data/local/repositories/quiz_repository.dart';
import '../constants/notification_channels.dart';
import 'notification_copy_bandit.dart';
import 'learning_fact_store.dart';
import '../knowledge_graph/content_theme_store.dart';
import 'learning_news.dart';
import 'notification_quick_question.dart';
import 'daily_content_service.dart';
import 'daily_content_scheduler.dart';
import 'notification_history_store.dart';
import 'reminder_preferences.dart';

typedef NotificationNavigate = void Function(String route);

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  static const dailyReminderId = 1001;
  static const goalReachedId = 9001;
  static const snoozeReminderId = 9002;
  static const quizOfTheDayId = 2001;
  static const examReminderBaseId = 3000;
  static const examReminderDebugPreviewId = 3099;
  static const mockDueReminderId = 3100;
  static const generationReadyId = 4100;
  static const generationFailedId = 4101;
  static const dailyContentId = 2100;
  static const supportNagId = 5100;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  GoRouter? _router;
  String _lastReminderLanguageCode = 'en';

  void bindRouter(GoRouter router) => _router = router;

  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isGranted) return true;
    final result = await Permission.notification.request();
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final flnGranted = await androidPlugin?.requestNotificationsPermission();
    return result.isGranted || flnGranted == true;
  }

  /// Asks for notification permission once, the first time Home opens, with the
  /// usual explanation. The daily question, the "did you know" line and the quiz
  /// of the day are on by default but cannot show until this is granted, and
  /// before this the only place that asked was the daily-reminder switch. A
  /// marker file keeps it to one ask; the switches in Settings ask again.
  Future<void> askPermissionOnce(BuildContext context) async {
    try {
      if (await Permission.notification.isGranted) return;
      final dir = await getApplicationDocumentsDirectory();
      final marker = File('${dir.path}/notification_permission_asked');
      if (marker.existsSync()) return;
      await marker.writeAsString('1');
      if (!context.mounted) return;
      await ensureNotificationPermission(context);
    } catch (_) {}
  }

  /// Shows rationale (optional), requests system permission, or opens settings if blocked.
  Future<bool> ensureNotificationPermission(
    BuildContext context, {
    bool showRationale = true,
  }) async {
    var status = await Permission.notification.status;
    if (status.isGranted) return true;

    if (status.isPermanentlyDenied) {
      if (!context.mounted) return false;
      final l10n = context.l10n;
      final open = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.settingsReminderPermissionTitle),
          content: Text(l10n.settingsReminderPermissionPermanentlyDenied),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.settingsReminderPermissionOpenSettings),
            ),
          ],
        ),
      );
      if (open == true) await openAppSettings();
      return false;
    }

    if (showRationale && context.mounted) {
      final l10n = context.l10n;
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.settingsReminderPermissionTitle),
          content: Text(l10n.settingsReminderPermissionRationale),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.settingsReminderPermissionContinue),
            ),
          ],
        ),
      );
      if (proceed != true) return false;
    }

    final granted = await requestNotificationPermission();
    if (!granted) {
      status = await Permission.notification.status;
      if (status.isPermanentlyDenied && context.mounted) {
        return ensureNotificationPermission(context, showRationale: false);
      }
    }
    return granted;
  }

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (_) {}

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    final ios = DarwinInitializationSettings(
      notificationCategories: <DarwinNotificationCategory>[
        DarwinNotificationCategory(
          'study_reminder',
          actions: <DarwinNotificationAction>[
            DarwinNotificationAction.plain('dismiss', 'Dismiss'),
            DarwinNotificationAction.plain('snooze', 'Snooze 10 min'),
          ],
        ),
      ],
    );
    await _plugin.initialize(
      settings: InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: _onNotificationTap,
      // Answer buttons on the quick question work with the app closed.
      onDidReceiveBackgroundNotificationResponse:
          quickQuestionBackgroundHandler,
    );
    await _handleLaunchNotification();

    const qotdChannel = AndroidNotificationChannel(
      NotificationChannels.quizOfTheDay,
      'Quiz of the day',
      description: 'Daily quiz challenge notifications',
      importance: Importance.max,
    );
    const examChannel = AndroidNotificationChannel(
      'exam_countdown',
      'Exam countdown',
      description: 'Reminders as your exam date approaches',
      importance: Importance.high,
    );
    const generationChannel = AndroidNotificationChannel(
      'content_generation',
      'Content generation',
      description: 'Quiz and learning path ready notifications',
      importance: Importance.high,
    );
    const dailyContentChannel = AndroidNotificationChannel(
      'daily_content',
      'Daily learning pick',
      description: 'Daily article or video recommendations',
      importance: Importance.defaultImportance,
    );
    const supportNagChannel = AndroidNotificationChannel(
      'support_nag',
      'Support us',
      description: 'An occasional weekly nudge to support the app',
      importance: Importance.low,
    );
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(qotdChannel);
    await androidPlugin?.createNotificationChannel(examChannel);
    await androidPlugin?.createNotificationChannel(generationChannel);
    await androidPlugin?.createNotificationChannel(dailyContentChannel);
    await androidPlugin?.createNotificationChannel(supportNagChannel);
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        kQuickQuestionChannelId,
        'Quick question',
        description: 'One question a day you can answer from the notification',
        importance: Importance.max,
      ),
    );
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        NotificationChannels.learningNews,
        'In the news',
        description: 'A real news headline about what you are learning',
        importance: Importance.defaultImportance,
      ),
    );
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        NotificationChannels.learningFact,
        'Did you know',
        description: 'A short fact about what you are learning',
        importance: Importance.defaultImportance,
      ),
    );
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        kStreakSaverChannelId,
        'Streak reminder',
        description: 'Evening nudge when your streak is at risk',
        importance: Importance.high,
      ),
    );
    await _deleteObsoleteAndroidChannels();

    _initialized = true;
    await ReminderPreferencesStore.instance.load();
    await _ensureCurrentSoundChannels();
    await scheduleDailyReminder();
    await scheduleSupportNag();
    await scheduleQuickQuestions();
    await scheduleLearningFacts();
  }

  /// Schedules the next [QuickQuestionIds.daysAhead] daily quick questions,
  /// each a different question from the learner's own missed answers (then
  /// any answered question). Content is fixed when scheduled, so this runs on
  /// every app start and whenever the setting changes to stay fresh. Cancels
  /// everything when the setting is off or there is nothing to ask yet.
  Future<void> scheduleQuickQuestions() async {
    if (!_initialized) return;
    for (var d = 0; d < QuickQuestionIds.daysAhead; d++) {
      await _plugin.cancel(id: QuickQuestionIds.base + d);
    }
    final prefs = ReminderPreferencesStore.instance.current;
    if (!prefs.quickQuestionEnabled) {
      await NotificationHistoryStore.instance.dropUndelivered('quick');
      return;
    }

    final List<QuickQuestion> pool;
    try {
      pool = await _quickQuestionPool();
    } catch (_) {
      return;
    }
    if (pool.isEmpty) return;

    tz.TZDateTime now;
    try {
      now = tz.TZDateTime.now(tz.local);
    } catch (_) {
      return;
    }
    final keepIds = <String>{};
    var at = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      prefs.quickQuestionHour,
    );
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));

    for (var d = 0; d < QuickQuestionIds.daysAhead && d < pool.length; d++) {
      final q = pool[d];
      await _plugin.zonedSchedule(
        id: QuickQuestionIds.base + d,
        // The question is the title and the options are the text, so both are
        // visible without expanding the notification.
        title: q.text,
        body: q.optionsLine,
        scheduledDate: at.add(Duration(days: d)),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            kQuickQuestionChannelId,
            'Quick question',
            channelDescription:
                'One question a day you can answer from the notification',
            importance: Importance.max,
            priority: Priority.max,
            visibility: NotificationVisibility.public,
            category: AndroidNotificationCategory.reminder,
            autoCancel: false,
            styleInformation: BigTextStyleInformation(
              q.optionsLines,
              contentTitle: q.text,
            ),
            actions: q.androidActions(),
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: q.toPayload(),
      );
      final slotAt = at.add(Duration(days: d));
      final id = 'quick:${slotAt.millisecondsSinceEpoch}';
      keepIds.add(id);
      await _remember(
        id: id,
        kind: 'quick',
        title: q.text,
        body: q.optionsLines,
        payload: q.toPayload(),
        at: slotAt,
      );
    }
    await NotificationHistoryStore.instance.dropUndelivered(
      'quick',
      keepIds: keepIds,
    );
  }

  /// Saves a scheduled notification in the bell list. It stays hidden until its
  /// delivery time, so the list only ever shows what was actually sent.
  Future<void> _remember({
    required String id,
    required String kind,
    required String title,
    required String body,
    required String payload,
    required DateTime at,
  }) async {
    try {
      await NotificationHistoryStore.instance.upsert(
        id: id,
        kind: kind,
        title: title,
        body: body,
        payload: payload,
        at: at,
      );
    } catch (_) {}
  }

  /// Schedules the next [LearningFactIds.daysAhead] "did you know" lines from
  /// the stored queue (written ahead of time by `LearningFactService`). Does
  /// nothing but cancel when the switch is off or the queue is empty, so it
  /// never sends a repeat or a filler line. Safe to call on every app start:
  /// a fact already promised to a day keeps that day.
  Future<void> scheduleLearningFacts() async {
    if (!_initialized) return;
    for (var d = 0; d < LearningFactIds.daysAhead; d++) {
      await _plugin.cancel(id: LearningFactIds.base + d);
    }
    final prefs = ReminderPreferencesStore.instance.current;
    if (!prefs.learningFactEnabled) {
      await NotificationHistoryStore.instance.dropUndelivered('fact');
      return;
    }

    tz.TZDateTime now;
    try {
      now = tz.TZDateTime.now(tz.local);
    } catch (_) {
      return;
    }
    var first = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      prefs.learningFactHour,
    );
    if (!first.isAfter(now)) first = first.add(const Duration(days: 1));
    final slotTimes = <DateTime>[
      for (var d = 0; d < LearningFactIds.daysAhead; d++)
        tz.TZDateTime(
          tz.local,
          first.year,
          first.month,
          first.day + d,
          prefs.learningFactHour,
        ),
    ];

    final stored = await LearningFactStore.instance.load();
    final plan = planFactSlots(
      queue: stored.queue,
      slotTimes: slotTimes,
      now: now,
    );
    await LearningFactStore.instance.save(
      queue: plan.queue,
      history: [...stored.history, ...plan.shown.map((f) => f.text)],
    );

    final factKeep = <String>{};
    for (var i = 0; i < plan.slots.length; i++) {
      final slot = plan.slots[i];
      final fact = slot.fact;
      final title = fact.topic.isEmpty
          ? 'Did you know?'
          : 'Did you know: ${fact.topic}';
      await _plugin.zonedSchedule(
        id: LearningFactIds.base + i,
        title: title,
        body: fact.text,
        scheduledDate: tz.TZDateTime.from(slot.at, tz.local),
        notificationDetails: _learningFactDetails(fact.text),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: _learningFactPayload(fact.text),
      );
      final factId = 'fact:${slot.at.millisecondsSinceEpoch}';
      factKeep.add(factId);
      await _remember(
        id: factId,
        kind: 'fact',
        title: title,
        body: fact.text,
        payload: _learningFactPayload(fact.text),
        at: slot.at,
      );
    }
    await NotificationHistoryStore.instance.dropUndelivered(
      'fact',
      keepIds: factKeep,
    );
  }

  NotificationDetails _learningFactDetails(String body) => NotificationDetails(
    android: AndroidNotificationDetails(
      NotificationChannels.learningFact,
      'Did you know',
      channelDescription: 'A short fact about what you are learning',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      styleInformation: BigTextStyleInformation(body),
    ),
  );

  /// Tapping the fact opens Ask Rivox with a follow-up already typed.
  String _learningFactPayload(String fact) =>
      '/ask?prompt=${Uri.encodeQueryComponent('Tell me more about this: $fact')}';

  /// Notification id for the news line.
  static const learningNewsId = 6400;

  /// Sends a news line now: the headline, then the source and age, on two
  /// lines. Tapping opens the article. It is also saved in the bell list.
  Future<void> showLearningNews(NewsItem item) async {
    if (!_initialized) await init();
    if (!_initialized) return;
    final body = item.body();
    // The headline is one of the things the learner was shown: its themes feed
    // the knowledge graph (see ContentThemeStore).
    unawaited(
      ContentThemeStore.instance.record(
        kind: 'news',
        title: item.headline,
        text: item.topic,
        ignore: [item.topic],
      ),
    );
    await _plugin.show(
      id: learningNewsId,
      title: item.title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          NotificationChannels.learningNews,
          'In the news',
          channelDescription:
              'A real news headline about what you are learning',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          styleInformation: BigTextStyleInformation(
            body,
            contentTitle: item.title,
          ),
        ),
      ),
      payload: item.link,
    );
    await _remember(
      id: 'news:${item.key}',
      kind: 'news',
      title: item.title,
      body: body,
      payload: item.link,
      at: DateTime.now(),
    );
  }

  /// Shows a fact right now. For the test button in debug builds.
  Future<void> showLearningFactNow(LearningFact fact) async {
    if (!_initialized) return;
    await _plugin.show(
      id: LearningFactIds.base + LearningFactIds.daysAhead,
      title: fact.topic.isEmpty
          ? 'Did you know?'
          : 'Did you know: ${fact.topic}',
      body: fact.text,
      notificationDetails: _learningFactDetails(fact.text),
      payload: _learningFactPayload(fact.text),
    );
  }

  /// Shows a sample quick question right now. For the debug test button, so the
  /// A/B/C buttons can be tried with the app open, in the background or closed.
  Future<void> showQuickQuestionNow(QuickQuestion q) async {
    if (!_initialized) return;
    await _plugin.show(
      id: QuickQuestionIds.base + QuickQuestionIds.daysAhead,
      title: q.text,
      body: q.optionsLine,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          kQuickQuestionChannelId,
          'Quick question',
          channelDescription:
              'One question a day you can answer from the notification',
          importance: Importance.max,
          priority: Priority.max,
          autoCancel: false,
          styleInformation: BigTextStyleInformation(
            q.optionsLines,
            contentTitle: q.text,
          ),
          actions: q.androidActions(),
        ),
      ),
      payload: q.toPayload(),
    );
  }

  /// Removes the quick-question notification whose payload is [payload] (after
  /// it has been answered in the app), and the result notification.
  Future<void> dismissQuickQuestion(String payload) async {
    if (!_initialized) return;
    try {
      final active = await _plugin.getActiveNotifications();
      for (final n in active) {
        if (n.payload == payload && n.id != null) {
          await _plugin.cancel(id: n.id!);
        }
      }
    } catch (_) {}
  }

  static const streakSaverId = 6200;

  /// Title from the local wording test, or [fallback] if the file cannot be read.
  Future<String> _copyTitle(String kind, {required String fallback}) async {
    try {
      final title = await NotificationCopyStore.instance.pick(kind);
      if (title.trim().isEmpty) return fallback;
      return title;
    } catch (_) {
      return fallback;
    }
  }

  /// Which wording test a tap belongs to, if any.
  String? _copyKind(NotificationResponse response) {
    final id = response.id;
    if (id == streakSaverId) return 'streak';
    if (id == dailyContentId) return 'daily';
    if (id != null &&
        id >= QuickQuestionIds.base &&
        id < QuickQuestionIds.base + QuickQuestionIds.daysAhead) {
      return 'quick';
    }
    final payload = response.payload ?? '';
    if (payload.startsWith(QuickQuestion.payloadPrefix)) return 'quick';
    if (payload == '/daily-content' || payload.startsWith('/daily-content?')) {
      return 'daily';
    }
    return null;
  }

  /// Hour (24-h) the streak-saver nudge fires if the learner has a live
  /// streak and nothing done today.
  static const streakSaverHour = 20;

  /// Personalized streak-saver: "Your 6-day streak ends at midnight. One
  /// quiz on {focus} keeps it." Scheduled for this evening only when the
  /// streak is at risk. Any completed quiz counts as activity, and the
  /// reminder is cancelled as soon as that happens. Follows the
  /// daily-reminder switch, so learners who turned reminders off are
  /// not nudged.
  Future<void> scheduleStreakSaver({
    required int streak,
    required bool activeToday,
    String? focus,
  }) async {
    if (!_initialized) return;
    await _plugin.cancel(id: streakSaverId);
    final prefs = ReminderPreferencesStore.instance.current;
    if (streak <= 0 || activeToday) return;
    if (!prefs.dailyReminderEnabled && !prefs.quickQuestionEnabled) return;
    tz.TZDateTime now;
    try {
      now = tz.TZDateTime.now(tz.local);
    } catch (_) {
      return;
    }
    final at = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      streakSaverHour,
      30,
    );
    if (!at.isAfter(now)) return;
    final what = (focus == null || focus.trim().isEmpty)
        ? ''
        : ' on ${focus.trim()}';
    final body =
        'Your $streak-day streak ends at midnight. One quiz$what keeps it alive.';
    final title = await _copyTitle(
      'streak',
      fallback: streak >= 7
          ? 'Protect your $streak-day streak'
          : 'Keep your streak going',
    );
    await _plugin.zonedSchedule(
      id: streakSaverId,
      title: title,
      body: body,
      scheduledDate: at,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          kStreakSaverChannelId,
          'Streak reminder',
          channelDescription: 'Evening nudge when your streak is at risk',
          importance: Importance.high,
          priority: Priority.high,
          autoCancel: false,
          styleInformation: BigTextStyleInformation(body),
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: '/quiz/create',
    );
  }

  Future<List<QuickQuestion>> _quickQuestionPool() async {
    final repo = QuizRepository(IsarService.instance);
    final random = Random();
    final out = <QuickQuestion>[];
    final seen = <String>{};
    void addFrom(Iterable<Question> source) {
      for (final q in source) {
        if (out.length >= QuickQuestionIds.daysAhead) return;
        if (!seen.add(q.text.trim().toLowerCase())) continue;
        final quick = QuickQuestion.fromQuestion(q, random: random);
        if (quick != null) out.add(quick);
      }
    }

    // Missed questions first: answering them again is the retrieval
    // practice that actually moves retention.
    addFrom(await repo.getWrongQuestions(limit: 30));
    if (out.length < QuickQuestionIds.daysAhead) {
      final recent = await repo.getRecent(limit: 5);
      for (final s in recent) {
        addFrom((await repo.getQuestions(s.uuid)).toList()..shuffle(random));
      }
    }
    return out;
  }

  /// Legacy unsuffixed channels kept the first-registered (often silent) sound.
  static const _obsoleteAndroidChannelIds = ['study_alarm', 'daily_study'];

  Future<void> _deleteObsoleteAndroidChannels() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return;
    for (final id in _obsoleteAndroidChannelIds) {
      try {
        await androidPlugin.deleteNotificationChannel(channelId: id);
      } catch (_) {}
    }
  }

  Future<void> _ensureCurrentSoundChannels() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return;
    final soundId = ReminderPreferencesStore.instance.current.alarmSound;
    await androidPlugin.createNotificationChannel(
      AndroidNotificationChannel(
        'study_alarm_$soundId',
        'Study alarms',
        description: 'Exact-time study alarms with sound',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        sound: _androidSoundFor(soundId),
      ),
    );
    await androidPlugin.createNotificationChannel(
      AndroidNotificationChannel(
        'daily_study_$soundId',
        'Daily study reminders',
        description: 'Reminders to reach your daily learning goal',
        importance: Importance.high,
      ),
    );
  }

  bool _launchHandled = false;

  /// A tap on a notification while the app is closed starts the app but does not
  /// call [_onNotificationTap]: the plugin only reports it through the launch
  /// details. Without this, tapping "Today's quiz is ready" with the app closed
  /// opened Home instead of the quiz. Handled once per process, and only where
  /// there is a router (not in a background isolate).
  Future<void> _handleLaunchNotification() async {
    if (_launchHandled || _router == null) return;
    _launchHandled = true;
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      final response = details?.notificationResponse;
      if (details?.didNotificationLaunchApp == true && response != null) {
        await _handleNotificationTap(response);
      }
    } catch (_) {}
  }

  void _onNotificationTap(NotificationResponse response) {
    unawaited(_handleNotificationTap(response));
  }

  Future<void> _handleNotificationTap(NotificationResponse response) async {
    final copyKind = _copyKind(response);
    final dismissed =
        response.actionId == 'dismiss' || response.actionId == 'snooze';
    if (copyKind != null && !dismissed) {
      unawaited(NotificationCopyStore.instance.recordOpen(copyKind));
    }
    if (await handleQuickQuestionResponse(_plugin, response)) return;
    if (response.payload?.startsWith(QuickQuestion.payloadPrefix) ?? false) {
      // Tapping the notification itself (not its A, B, C buttons) opens the
      // question in the app, where it can be answered, instead of sending the
      // learner into the chat. This is also what a tap does when the
      // notification sits below others and only its body is easy to hit.
      await _navigateFromNotification(
        '/quick-question?p=${Uri.encodeQueryComponent(response.payload!)}',
      );
      return;
    }
    if (response.actionId == 'dismiss') {
      await dismissStudyReminderNotification(response.id);
      return;
    }
    if (response.actionId == 'snooze') {
      await scheduleSnoozeReminder();
      return;
    }
    final payload = response.payload;
    if (payload != null &&
        (payload.startsWith('http://') || payload.startsWith('https://'))) {
      // A news story opens inside the app, not in the browser.
      if (isReadableNewsUrl(payload)) {
        await _navigateFromNotification(newsReaderRoute(payload));
      }
      return;
    }
    if (payload != null && payload.startsWith('/')) {
      final route = await _resolveNotificationRoute(payload);
      if (route == '/daily-content') {
        await DailyContentScheduler.markOpenedTodayStatic();
      }
      await _navigateFromNotification(route);
      return;
    }
    if (payload != null && payload.isNotEmpty) {
      final route = await _resolveNotificationRoute('/quiz/play/$payload');
      await _navigateFromNotification(route);
      return;
    }
    _router?.go('/dashboard');
  }

  String? _pendingNotificationRoute;

  /// A screen opened from a notification sits on top of Home. Back returns
  /// to the app instead of closing it. A bottom-nav tab is the app itself,
  /// so that tap only switches tabs.
  Future<void> _navigateFromNotification(String route) async {
    final router = _router;
    if (router == null) return;
    if (isShellTabRoute(route)) {
      _pendingNotificationRoute = null;
      router.go(route);
      return;
    }
    _pendingNotificationRoute = route;
    final path = router.routeInformationProvider.value.uri.path;
    if (path == '/splash' || path == '/welcome') return;
    router.go('/dashboard');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      flushPendingNotificationRoute();
    });
  }

  /// Splash and welcome call this after they land on Home, so a tap that
  /// arrived during startup is pushed once the shell exists.
  void flushPendingNotificationRoute() {
    final route = _pendingNotificationRoute;
    final router = _router;
    if (route == null || router == null) return;
    _pendingNotificationRoute = null;
    openAppRouteWithRouter(router, route);
  }

  Future<void> cancelDailyContentNotification() async {
    if (!_initialized) return;
    await _plugin.cancel(id: dailyContentId);
  }

  /// If the quiz is already finished, open results instead of replaying.
  Future<String> _resolveNotificationRoute(String route) async {
    if (!route.startsWith('/quiz/play/')) return route;
    try {
      final query = route.contains('?')
          ? route.substring(route.indexOf('?'))
          : '';
      final pathOnly = route.split('?').first;
      final quizId = pathOnly.replaceFirst('/quiz/play/', '');
      if (quizId.isEmpty) return route;
      final session = await IsarService.instance.db.quizSessions
          .filter()
          .uuidEqualTo(quizId)
          .findFirst();
      if (session?.completedAt != null) {
        return '/quiz/results/$quizId$query';
      }
    } catch (_) {}
    return route;
  }

  /// Stops the active study alarm/reminder and re-arms weekly schedules.
  Future<void> dismissStudyReminderNotification(int? notificationId) async {
    if (!_initialized) return;
    if (notificationId != null) {
      await _plugin.cancel(id: notificationId);
    }
    await _plugin.cancel(id: snoozeReminderId);
    await scheduleDailyReminder(languageCode: _lastReminderLanguageCode);
  }

  Future<void> scheduleSnoozeReminder() async {
    if (!_initialized) return;
    final l10n = lookupAppLocalizations(Locale(_lastReminderLanguageCode));
    final scheduled = tz.TZDateTime.now(
      tz.local,
    ).add(const Duration(minutes: 10));
    await _plugin.zonedSchedule(
      id: snoozeReminderId,
      title: l10n.settingsReminderNotifTitleAlarm,
      body: l10n.settingsReminderNotifBodyDefault,
      scheduledDate: scheduled,
      notificationDetails: _dailyNotificationDetails(
        alarmMode: true,
        l10n: l10n,
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: '/dashboard',
    );
  }

  NotificationDetails _dailyNotificationDetails({
    required bool alarmMode,
    required AppLocalizations l10n,
  }) {
    final prefs = ReminderPreferencesStore.instance.current;
    final playSound = prefs.playSound;
    final vibrate = prefs.enableVibration;
    final soundId = prefs.alarmSound;
    final androidSound = _androidSoundFor(soundId);
    // Channel id includes sound so Android applies a new sound after the user changes it.
    if (alarmMode) {
      return NotificationDetails(
        android: AndroidNotificationDetails(
          'study_alarm_$soundId',
          'Study alarms',
          channelDescription: 'Exact-time study alarms with sound',
          importance: Importance.max,
          priority: Priority.max,
          playSound: playSound,
          enableVibration: vibrate,
          sound: playSound ? androidSound : null,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          category: AndroidNotificationCategory.alarm,
          actions: _studyReminderAndroidActions(l10n),
        ),
        iOS: DarwinNotificationDetails(
          presentSound: playSound,
          sound: playSound ? _iosSoundFor(soundId) : null,
          interruptionLevel: InterruptionLevel.timeSensitive,
          categoryIdentifier: 'study_reminder',
        ),
      );
    }
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_study_$soundId',
        'Daily study reminders',
        channelDescription: 'Reminders to reach your daily learning goal',
        importance: Importance.high,
        priority: Priority.high,
        playSound: playSound,
        enableVibration: vibrate,
        sound: playSound ? androidSound : null,
        actions: _studyReminderAndroidActions(l10n),
      ),
      iOS: DarwinNotificationDetails(
        presentSound: playSound,
        sound: playSound ? _iosSoundFor(soundId) : null,
        categoryIdentifier: 'study_reminder',
      ),
    );
  }

  List<AndroidNotificationAction> _studyReminderAndroidActions(
    AppLocalizations l10n,
  ) {
    return <AndroidNotificationAction>[
      AndroidNotificationAction(
        'dismiss',
        l10n.commonDismiss,
        showsUserInterface: false,
      ),
      AndroidNotificationAction(
        'snooze',
        l10n.settingsReminderNotifActionSnooze,
        showsUserInterface: false,
      ),
    ];
  }

  static const _alarmPreviewNotificationId = 21999;

  /// Plays a short notification using the selected alarm sound (preview).
  Future<void> previewAlarmSound(String soundId) async {
    if (!_initialized) await init();
    await requestNotificationPermission();
    await _plugin.cancel(id: _alarmPreviewNotificationId);
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final channelId = 'alarm_preview_$soundId';
    final androidSound = _androidSoundFor(soundId);
    if (androidPlugin != null) {
      try {
        await androidPlugin.deleteNotificationChannel(channelId: channelId);
      } catch (_) {}
      await androidPlugin.createNotificationChannel(
        AndroidNotificationChannel(
          channelId,
          'Alarm sound preview',
          description: 'Preview study alarm sounds',
          importance: Importance.max,
          playSound: true,
          sound: androidSound,
        ),
      );
    }
    await _plugin.show(
      id: _alarmPreviewNotificationId,
      title: ' ',
      body: ' ',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          'Alarm sound preview',
          channelDescription: 'Preview study alarm sounds',
          importance: Importance.max,
          priority: Priority.max,
          playSound: true,
          sound: androidSound,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          category: AndroidNotificationCategory.alarm,
          onlyAlertOnce: true,
        ),
        iOS: DarwinNotificationDetails(
          presentSound: true,
          sound: _iosSoundFor(soundId),
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
      ),
    );
  }

  Future<void> cancelAlarmSoundPreview() async {
    if (!_initialized) return;
    await _plugin.cancel(id: _alarmPreviewNotificationId);
  }

  static AndroidNotificationSound? _androidSoundFor(String soundId) {
    return switch (soundId) {
      'alarm' => UriAndroidNotificationSound(
        'content://settings/system/alarm_alert',
      ),
      'urgent' => UriAndroidNotificationSound(
        'content://settings/system/ringtone',
      ),
      _ => UriAndroidNotificationSound('content://settings/system/alarm_alert'),
    };
  }

  static String _iosSoundFor(String soundId) {
    return switch (soundId) {
      'urgent' => 'default',
      _ => 'alarm.caf',
    };
  }

  /// Requests exact-alarm capability for alarm-mode reminders. Returns false if denied.
  Future<bool> ensureExactAlarmPermission() async {
    final status = await Permission.scheduleExactAlarm.status;
    if (status.isGranted) return true;
    final result = await Permission.scheduleExactAlarm.request();
    return result.isGranted;
  }

  Future<AndroidScheduleMode> _androidScheduleMode({
    required bool alarmMode,
  }) async {
    if (!alarmMode) return AndroidScheduleMode.inexactAllowWhileIdle;
    final exact = await ensureExactAlarmPermission();
    return exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  Future<void> scheduleDailyReminder({
    List<String>? weakTopics,
    String? languageCode,
  }) async {
    if (!_initialized) return;
    await _deleteObsoleteAndroidChannels();
    await _ensureCurrentSoundChannels();
    final prefs = ReminderPreferencesStore.instance.current;

    // Cancel legacy single-slot and all seven per-day slots.
    await _plugin.cancel(id: dailyReminderId);
    for (var d = 1; d <= 7; d++) {
      await _plugin.cancel(id: dailyReminderId + d);
    }

    if (!prefs.dailyReminderEnabled || prefs.activeDays.isEmpty) return;

    tz.TZDateTime now;
    try {
      now = tz.TZDateTime.now(tz.local);
    } catch (_) {
      return;
    }

    final resolvedLanguage = languageCode ?? 'en';
    _lastReminderLanguageCode = resolvedLanguage;
    final l10n = lookupAppLocalizations(Locale(resolvedLanguage));
    final scheduleMode = await _androidScheduleMode(alarmMode: prefs.alarmMode);

    for (final day in prefs.activeDays) {
      final override = prefs.perDayTimes[day];
      final h = override?.hour ?? prefs.reminderHour;
      final m = override?.minute ?? prefs.reminderMinute;
      final scheduled = _nextOccurrenceForWeekday(now, day, h, m);
      final alarmMode = prefs.alarmMode;

      await _plugin.zonedSchedule(
        id: dailyReminderId + day,
        title: alarmMode
            ? l10n.settingsReminderNotifTitleAlarm
            : l10n.settingsReminderNotifTitleDaily,
        body: _motivationalBody(l10n, day, weakTopics),
        scheduledDate: scheduled,
        notificationDetails: _dailyNotificationDetails(
          alarmMode: alarmMode,
          l10n: l10n,
        ),
        androidScheduleMode: scheduleMode,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: '/dashboard',
      );
    }
  }

  /// Returns the next [tz.TZDateTime] that falls on [isoWeekday] (1=Mon…7=Sun)
  /// at [hour]:[minute]. Always returns a future moment.
  tz.TZDateTime _nextOccurrenceForWeekday(
    tz.TZDateTime now,
    int isoWeekday,
    int hour,
    int minute,
  ) {
    // Dart DateTime.weekday matches ISO 8601: 1=Monday, 7=Sunday.
    var candidate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    // Advance day-by-day until we land on the requested weekday in the future.
    while (candidate.weekday != isoWeekday || !candidate.isAfter(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  // ---------------------------------------------------------------------------
  // Weekly "support us" nag
  // ---------------------------------------------------------------------------

  /// Fixed schedule (not user-configurable): Sunday mid-morning.
  static const _supportNagWeekday = DateTime.sunday;
  static const _supportNagHour = 10;
  static const _supportNagMinute = 0;

  static Future<File> _supportNagStateFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/support_nag_state.json');
  }

  /// True once [scheduleSupportNag] has successfully registered the recurring
  /// notification - persisted so app restarts don't re-register it.
  static Future<bool> _supportNagAlreadyScheduled() async {
    try {
      final file = await _supportNagStateFile();
      if (!await file.exists()) return false;
      final json = jsonDecode(await file.readAsString());
      if (json is! Map) return false;
      return json['scheduled'] == true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _markSupportNagScheduled() async {
    try {
      final file = await _supportNagStateFile();
      await file.writeAsString(jsonEncode({'scheduled': true}));
    } catch (_) {}
  }

  /// Schedules a once-a-week "support us" nudge that opens the Support screen.
  /// Not user-configurable, and guarded to only ever `zonedSchedule` once -
  /// subsequent calls (e.g. on every app launch) are no-ops.
  Future<void> scheduleSupportNag() async {
    if (!_initialized) return;
    if (await _supportNagAlreadyScheduled()) return;

    tz.TZDateTime now;
    try {
      now = tz.TZDateTime.now(tz.local);
    } catch (_) {
      return;
    }

    final scheduled = _nextOccurrenceForWeekday(
      now,
      _supportNagWeekday,
      _supportNagHour,
      _supportNagMinute,
    );

    await _plugin.zonedSchedule(
      id: supportNagId,
      title: 'Enjoying Rivox?',
      body: 'A small show of support helps keep the app going. Tap to see how.',
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'support_nag',
          'Support us',
          channelDescription: 'An occasional weekly nudge to support the app',
          importance: Importance.low,
          priority: Priority.low,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: '/support',
    );

    await _markSupportNagScheduled();
  }

  /// Returns a varied motivational body that optionally mentions a weak topic.
  String _motivationalBody(
    AppLocalizations l10n,
    int isoWeekday,
    List<String>? weakTopics,
  ) {
    if (weakTopics != null && weakTopics.isNotEmpty) {
      final topic = weakTopics[isoWeekday % weakTopics.length];
      return l10n.settingsReminderNotifBodyWeak(topic);
    }
    return l10n.settingsReminderNotifBodyDefault;
  }

  // ---------------------------------------------------------------------------
  // Quiz of the day
  // ---------------------------------------------------------------------------

  Future<void> scheduleQuizOfTheDayReminder({String? quizId}) async {
    await notifyQuizOfTheDayReady(quizId: quizId);
  }

  Future<void> _recordHistory({
    required String kind,
    required String title,
    required String body,
    String payload = '',
  }) async {
    try {
      await NotificationHistoryStore.instance.add(
        kind: kind,
        title: title,
        body: body,
        payload: payload,
      );
    } catch (_) {}
  }

  /// Shows an immediate local notification when today's quiz is ready.
  Future<void> notifyQuizOfTheDayReady({String? quizId}) async {
    if (!_initialized) {
      await init();
    }
    if (!_initialized) return;
    if (!ReminderPreferencesStore.instance.current.dailyQuizPushEnabled) return;
    await requestNotificationPermission();
    const title = "Today's quiz is ready";
    const body = "Tap to take today's quick challenge.";
    await _plugin.cancel(id: quizOfTheDayId);
    await _plugin.show(
      id: quizOfTheDayId,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          NotificationChannels.quizOfTheDay,
          'Quiz of the day',
          channelDescription: 'Daily quiz challenge notifications',
          importance: Importance.max,
          priority: Priority.max,
          visibility: NotificationVisibility.public,
          category: AndroidNotificationCategory.reminder,
          autoCancel: false,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: quizId != null && quizId.isNotEmpty
          ? '/quiz/play/$quizId'
          : '/dashboard',
    );
    // QOTD stays as OS push only — not listed in History Daily study.
  }

  Future<void> notifyGenerationReady({
    required String title,
    required String body,
    required String route,
  }) async {
    if (!_initialized) {
      await init();
    }
    if (!_initialized) return;
    await requestNotificationPermission();
    await _plugin.show(
      id: generationReadyId,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'content_generation',
          'Content generation',
          channelDescription: 'Quiz and learning path ready notifications',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: route,
    );
    // Generation stays as OS push only — not listed in History Daily study.
  }

  /// Daily article + video pack ready — opens in-app detail.
  ///
  /// [pack] is the validated pack; History stores a snapshot so older rows open
  /// those URLs in-app instead of always loading today's file.
  Future<void> notifyDailyContentReady({
    DailyContentPack? pack,
    DailyContentItem? item,
    String? title,
    String? body,
    String? languageCode,
  }) async {
    if (!_initialized) {
      await init();
    }
    if (!_initialized) return;
    await requestNotificationPermission();
    final l10n = lookupAppLocalizations(Locale(languageCode ?? 'en'));
    final lang = (languageCode ?? 'en').toLowerCase();
    final useBandit =
        title == null &&
        (lang == 'en' || lang.startsWith('en_') || lang.startsWith('en-'));
    final t = useBandit
        ? await _copyTitle('daily', fallback: l10n.dailyContentReadyTitle)
        : (title ?? l10n.dailyContentReadyTitle);
    final b = body ?? l10n.dailyContentReadyBody;
    const route = '/daily-content';
    final snapshotPack =
        pack ??
        (item != null
            ? DailyContentPack(
                dateKey: item.dateKey,
                topic: item.topic,
                article: item.type == 'article' ? item : null,
                video: item.type == 'video' ? item : null,
              )
            : null);
    final historyPayload = snapshotPack != null
        ? NotificationHistoryItem.payloadForPack(snapshotPack)
        : route;
    await _plugin.cancel(id: dailyContentId);
    await _plugin.show(
      id: dailyContentId,
      title: t,
      body: b,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_content',
          'Daily learning pick',
          channelDescription: 'Daily article or video recommendations',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      // Plugin payload must remain a simple route string.
      payload: route,
    );
    await _recordHistory(
      kind: 'content',
      title: t,
      body: b,
      payload: historyPayload,
    );
  }

  Future<void> notifyGenerationFailed({
    required String title,
    required String body,
  }) async {
    if (!_initialized) {
      await init();
    }
    if (!_initialized) return;
    await _plugin.show(
      id: generationFailedId,
      title: title,
      body: body.length > 120 ? '${body.substring(0, 120)}…' : body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'content_generation',
          'Content generation',
          channelDescription: 'Quiz and learning path ready notifications',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: '/dashboard',
    );
  }

  // ---------------------------------------------------------------------------
  // Goal reached
  // ---------------------------------------------------------------------------

  Future<void> showGoalReached() async {
    if (!_initialized) return;
    final l10n = lookupAppLocalizations(Locale(_lastReminderLanguageCode));
    await _plugin.show(
      id: goalReachedId,
      title: 'Daily goal reached!',
      body: 'Great work today. Come back tomorrow to keep learning.',
      notificationDetails: _dailyNotificationDetails(
        alarmMode: false,
        l10n: l10n,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Exam countdown (T−30 / −14 / −7 / −1) + mock-due
  // ---------------------------------------------------------------------------

  Future<void> cancelExamReminders() async {
    if (!_initialized) return;
    for (final offset in [30, 14, 7, 1]) {
      await _plugin.cancel(id: examReminderBaseId + offset);
    }
    await _plugin.cancel(id: examReminderDebugPreviewId);
    await _plugin.cancel(id: mockDueReminderId);
  }

  Future<void> scheduleExamCountdownReminders({
    required DateTime examDate,
    required String examName,
    required int reminderHour,
    required int reminderMinute,
  }) async {
    if (!_initialized) return;
    await cancelExamReminders();

    tz.TZDateTime now;
    try {
      now = tz.TZDateTime.now(tz.local);
    } catch (_) {
      return;
    }

    final examDay = DateTime(examDate.year, examDate.month, examDate.day);

    for (final daysBefore in [30, 14, 7, 1]) {
      final targetDay = examDay.subtract(Duration(days: daysBefore));
      final scheduled = tz.TZDateTime(
        tz.local,
        targetDay.year,
        targetDay.month,
        targetDay.day,
        reminderHour,
        reminderMinute,
      );
      if (!scheduled.isAfter(now)) continue;

      final (title, body) = _examCountdownCopy(
        daysBefore: daysBefore,
        examName: examName,
      );

      await _plugin.zonedSchedule(
        id: examReminderBaseId + daysBefore,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'exam_countdown',
            'Exam countdown',
            channelDescription: 'Reminders as your exam date approaches',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// Debug-only preview so T−7 copy can be verified without waiting.
  Future<void> scheduleExamCountdownDebugPreview({
    required String examName,
  }) async {
    if (!_initialized || !kDebugMode) return;
    await _plugin.cancel(id: examReminderDebugPreviewId);
    final scheduled = tz.TZDateTime.now(
      tz.local,
    ).add(const Duration(seconds: 8));
    final copy = _examCountdownCopy(daysBefore: 7, examName: examName);
    await _plugin.zonedSchedule(
      id: examReminderDebugPreviewId,
      title: '${copy.$1} (debug)',
      body: copy.$2,
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'exam_countdown',
          'Exam countdown',
          channelDescription: 'Reminders as your exam date approaches',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> scheduleMockDueReminders({
    required List<DateTime> mockDays,
    required String examName,
    required int reminderHour,
    required int reminderMinute,
  }) async {
    if (!_initialized) return;
    await _plugin.cancel(id: mockDueReminderId);
    if (mockDays.isEmpty) return;

    tz.TZDateTime now;
    try {
      now = tz.TZDateTime.now(tz.local);
    } catch (_) {
      return;
    }

    for (final day in mockDays) {
      final scheduled = tz.TZDateTime(
        tz.local,
        day.year,
        day.month,
        day.day,
        reminderHour,
        reminderMinute,
      );
      if (!scheduled.isAfter(now)) continue;

      await _plugin.zonedSchedule(
        id: mockDueReminderId,
        title: 'Mock exam scheduled',
        body: 'Your study plan includes a timed mock today for $examName.',
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'exam_countdown',
            'Exam countdown',
            channelDescription: 'Reminders as your exam date approaches',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      break;
    }
  }

  (String, String) _examCountdownCopy({
    required int daysBefore,
    required String examName,
  }) {
    return switch (daysBefore) {
      1 => (
        'Exam tomorrow',
        'Your exam is tomorrow - $examName. Rest well and review lightly.',
      ),
      7 => (
        'One week to go',
        '7 days until $examName. Stick to your study plan and sit a mock.',
      ),
      14 => (
        'Two weeks left',
        '14 days until $examName. Focus on weak syllabus units.',
      ),
      _ => (
        'Exam countdown',
        '$daysBefore days until $examName. Keep your daily study rhythm.',
      ),
    };
  }
}
