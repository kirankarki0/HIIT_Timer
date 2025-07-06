import 'dart:convert';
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

  String toJson() {
    return jsonEncode({
      'workSeconds': workSeconds,
      'restSeconds': restSeconds,
      'totalRounds': totalRounds,
      'totalSets': totalSets,
    });
  }

  // [NEW] Factory constructor to create an object from a JSON string.
  factory WorkoutConfig.fromJson(String jsonString) {
    final map = jsonDecode(jsonString) as Map<String, dynamic>;
    return WorkoutConfig(
      workSeconds: map['workSeconds'] as int,
      restSeconds: map['restSeconds'] as int,
      totalRounds: map['totalRounds'] as int,
      totalSets: map['totalSets'] as int,
    );
  }

}