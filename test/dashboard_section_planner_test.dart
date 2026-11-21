import 'package:ai_quiz_app/core/personalization/dashboard_section_planner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('learning Today slots: daily pick, progress hub, Ask shortcuts', () {
    expect(DashboardSectionPlanner.slotsFor('learning'), const [
      DashboardSlot.quizOfDay,
      DashboardSlot.stats,
      DashboardSlot.actions,
    ]);
  });

  test('exam Today keeps urgency and primary goal first', () {
    final slots = DashboardSectionPlanner.slotsFor('exam_prep');
    expect(slots.first, DashboardSlot.urgency);
    expect(slots, contains(DashboardSlot.primaryGoalCard));
    expect(slots, contains(DashboardSlot.actions));
  });

  test('career and learning Today include Quick Quiz actions slot', () {
    for (final mode in ['career', 'learning', 'exam_prep']) {
      final slots = DashboardSectionPlanner.slotsFor(mode);
      expect(slots, contains(DashboardSlot.actions), reason: mode);
    }
  });
}
