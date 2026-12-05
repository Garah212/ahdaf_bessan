/// Sample goals used by the placeholder dashboard (replaced in a later phase).
enum SampleGoal { readBooks, exercise, saveMoney }

class UpcomingDeadline {
  const UpcomingDeadline({required this.goal, required this.daysLeft});

  final SampleGoal goal;
  final int daysLeft;
}

class DashboardSummary {
  const DashboardSummary({
    required this.totalGoals,
    required this.completedGoals,
    required this.inProgressGoals,
    required this.overallProgress,
    required this.upcomingDeadlines,
  });

  /// Placeholder data only. No real goals exist yet.
  static const DashboardSummary placeholder = DashboardSummary(
    totalGoals: 12,
    completedGoals: 5,
    inProgressGoals: 7,
    overallProgress: 0.58,
    upcomingDeadlines: [
      UpcomingDeadline(goal: SampleGoal.exercise, daysLeft: 2),
      UpcomingDeadline(goal: SampleGoal.readBooks, daysLeft: 5),
      UpcomingDeadline(goal: SampleGoal.saveMoney, daysLeft: 12),
    ],
  );

  final int totalGoals;
  final int completedGoals;
  final int inProgressGoals;

  /// Value between 0.0 and 1.0.
  final double overallProgress;
  final List<UpcomingDeadline> upcomingDeadlines;
}
