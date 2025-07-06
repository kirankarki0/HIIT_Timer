// A simple, immutable data class to hold workout settings.
class WorkoutConfig {
  const WorkoutConfig({
    required this.workSeconds,
    required this.restSeconds,
    required this.totalRounds,
    required this.totalSets, // [NEW]
  });

  final int workSeconds;
  final int restSeconds;
  final int totalRounds;
  final int totalSets; // [NEW]
}