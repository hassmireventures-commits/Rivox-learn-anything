/// Ordered content slots for the home dashboard (Today) by goal mode.
enum DashboardSlot { urgency, primaryGoalCard, quizOfDay, stats, actions }

class DashboardSectionPlanner {
  const DashboardSectionPlanner._();

  /// Agentic Today: daily pick, progress hub, Ask shortcuts (no carousels / create-quiz row).
  static List<DashboardSlot> slotsFor(String goalMode) {
    return switch (goalMode) {
      'exam_prep' => const [
        DashboardSlot.urgency,
        DashboardSlot.primaryGoalCard,
        DashboardSlot.quizOfDay,
        DashboardSlot.stats,
        DashboardSlot.actions,
      ],
      'career' => const [
        DashboardSlot.primaryGoalCard,
        DashboardSlot.quizOfDay,
        DashboardSlot.stats,
        DashboardSlot.actions,
      ],
      _ => const [
        DashboardSlot.quizOfDay,
        DashboardSlot.stats,
        DashboardSlot.actions,
      ],
    };
  }
}
