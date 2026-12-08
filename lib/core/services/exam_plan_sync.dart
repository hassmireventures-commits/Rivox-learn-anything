import '../../data/local/models/learner_profile.dart';
import '../../data/local/repositories/goal_progress_repository.dart';
import '../../data/vector/knowledge_vector_store.dart';
import 'exam_notification_scheduler.dart';

/// Bootstraps local syllabus / career skills, study plan, reminders, and
/// optional vector-store topic entries for [profile].
Future<void> bootstrapGoalProgressForProfile({
  required GoalProgressRepository progress,
  required LearnerProfile profile,
  required List<String> goals,
  KnowledgeVectorStore? vectorStore,
}) async {
  final ctx = profile.goalContext.trim();
  if (profile.goalMode == 'exam_prep') {
    await progress.clearCareerSkills();
    await progress.bootstrapSyllabus(
      title: ctx.isNotEmpty ? ctx : 'Exam syllabus',
      topics: goals,
      examDate: profile.examDate,
    );
    await syncExamPlanAndReminders(progress: progress, profile: profile);
  } else if (profile.goalMode == 'career') {
    await progress.clearSyllabus();
    await progress.clearStudyPlan();
    await progress.bootstrapCareerSkills(
      roleTitle: ctx.isNotEmpty ? ctx : 'Target role',
      skills: goals,
    );
    try {
      await ExamNotificationScheduler.instance.reschedule();
    } catch (_) {}
  } else {
    await progress.clearSyllabus();
    await progress.clearStudyPlan();
    await progress.clearCareerSkills();
    try {
      await ExamNotificationScheduler.instance.reschedule();
    } catch (_) {}
  }
  if (vectorStore != null) {
    for (final goal in goals) {
      await vectorStore.upsertTopic(goal);
    }
  }
}

/// Regenerates the study plan and reschedules exam notifications.
Future<void> syncExamPlanAndReminders({
  required GoalProgressRepository progress,
  required LearnerProfile profile,
}) async {
  if (profile.goalMode != 'exam_prep' || profile.examDate == null) {
    await progress.clearStudyPlan();
    try {
      await ExamNotificationScheduler.instance.reschedule();
    } catch (_) {}
    return;
  }

  await progress.regenerateStudyPlan(
    examDate: profile.examDate!,
    dailyMinutes: profile.dailyMinutesGoal ?? 15,
  );
  try {
    await ExamNotificationScheduler.instance.reschedule();
  } catch (_) {}
}
