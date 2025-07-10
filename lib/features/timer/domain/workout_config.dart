import 'dart:convert';
import 'package:hive/hive.dart'; // Import Hive

part 'workout_config.g.dart'; // This file will be generated

@HiveType(typeId: 0) // Assign a unique typeId
class WorkoutConfig {
  @HiveField(0) // Assign unique field indices
  final int workSeconds;

  @HiveField(1)
  final int restSeconds;

  @HiveField(2)
  final int totalRounds;

  @HiveField(3)
  final int totalSets;

  @HiveField(4)
  final int getReadyCountdown;

  // The constructor remains the same
  const WorkoutConfig({
    required this.workSeconds,
    required this.restSeconds,
    required this.totalRounds,
    required this.totalSets,
    required this.getReadyCountdown,
  });

  // JSON methods are still useful for shared_preferences, so we keep them.
  String toJson() {
    return jsonEncode({
      'workSeconds': workSeconds,
      'restSeconds': restSeconds,
      'totalRounds': totalRounds,
      'totalSets': totalSets,
      'getReadyCountdown': getReadyCountdown,
    });
  }

  factory WorkoutConfig.fromJson(String jsonString) {
    final map = jsonDecode(jsonString) as Map<String, dynamic>;
    return WorkoutConfig(
      workSeconds: map['workSeconds'] as int,
      restSeconds: map['restSeconds'] as int,
      totalRounds: map['totalRounds'] as int,
      totalSets: map['totalSets'] as int,
      getReadyCountdown: map['getReadyCountdown'] as int,
    );
  }
}
