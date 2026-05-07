class MatchPreferences {
  MatchPreferences({
    required this.selectedActivities,
    required this.maxBudget,
    required this.maxDistanceKm,
    required this.minAge,
    required this.maxAge,
    required this.genderPreference,
    required this.timeLabel,
    required this.isBudgetOuting,
  });

  final List<String> selectedActivities;
  final double maxBudget;
  final double maxDistanceKm;
  final int minAge;
  final int maxAge;
  final String genderPreference;
  final String timeLabel;
  final bool isBudgetOuting;
}
