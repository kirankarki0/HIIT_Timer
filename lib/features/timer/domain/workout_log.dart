import 'package:hive/hive.dart';
import 'workout_config.dart';

part 'workout_log.g.dart'; // This file will be generated

@HiveType(typeId: 1)
class WorkoutLog extends HiveObject {
  @HiveField(0)
  final WorkoutConfig config;

  @HiveField(1)
  final DateTime completedAt;

  WorkoutLog({
    required this.config,
    required this.completedAt,
  });
}