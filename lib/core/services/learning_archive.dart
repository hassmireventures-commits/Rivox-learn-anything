import 'dart:io';

import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/local/models/learning_path.dart';
import '../../data/local/models/quiz_session.dart';

/// Moves the current goal's quizzes and paths into a titled past section,
/// and drops today's generated study so the new goal starts clean.
class LearningArchive {
  const LearningArchive._();

  static Future<void> stampOpenWork(Isar db, String goalTitle) async {
    final title = goalTitle.trim().isEmpty ? 'Earlier study' : goalTitle.trim();
    await db.writeTxn(() async {
      final quizzes = await db.quizSessions.where().findAll();
      for (final QuizSession quiz in quizzes) {
        if ((quiz.archivedGoalTitle ?? '').trim().isNotEmpty) continue;
        quiz.archivedGoalTitle = title;
        await db.quizSessions.put(quiz);
      }
      final paths = await db.learningPaths.where().findAll();
      for (final LearningPath path in paths) {
        if ((path.archivedGoalTitle ?? '').trim().isNotEmpty) continue;
        path.archivedGoalTitle = title;
        if (path.status == 'active') path.status = 'archived';
        await db.learningPaths.put(path);
      }
    });
  }

  static Future<void> forgetToday() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      const names = [
        'learner_memory.json',
        'learner_memory_scheduler.json',
        'daily_content_v1.json',
        'daily_content_scheduler.json',
        'ai_study_pulse_cache.json',
      ];
      for (final name in names) {
        final file = File('${dir.path}/$name');
        if (await file.exists()) await file.delete();
      }
    } catch (_) {}
  }
}
