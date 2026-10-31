import 'package:ai_quiz_app/core/personalization/dashboard_section_planner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('minimal Today slots omit analytics and learning pulse carousels', () {
    final slots = DashboardSectionPlanner.slotsMinimal('learning');
    expect(slots, contains(DashboardSlot.quizOfDay));
    expect(slots, contains(DashboardSlot.stats));
    expect(slots, contains(DashboardSlot.actions));
    expect(slots, isNot(contains(DashboardSlot.analytics)));
    expect(slots, isNot(contains(DashboardSlot.learningPulse)));
  });

  test('exam minimal keeps urgency and primary goal', () {
    final slots = DashboardSectionPlanner.slotsMinimal('exam_prep');
    expect(slots.first, DashboardSlot.urgency);
    expect(slots, contains(DashboardSlot.primaryGoalCard));
    expect(slots, contains(DashboardSlot.actions));
  });

  test('career and learning minimal Today include Quick Quiz actions slot', () {
    for (final mode in ['career', 'learning', 'exam_prep']) {
      final slots = DashboardSectionPlanner.slotsMinimal(mode);
      expect(slots, contains(DashboardSlot.actions), reason: mode);
    }
  });
}
