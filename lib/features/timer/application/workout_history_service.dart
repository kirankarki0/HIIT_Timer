import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../domain/workout_config.dart';
import '../domain/workout_log.dart';

const _historyBoxName = 'workout_history_box';

class WorkoutHistoryService {
  late final Box<WorkoutLog> _box;

  // Private method to initialize the service
  Future<void> _init() async {
    // Register adapters before opening the box
    if (!Hive.isAdapterRegistered(WorkoutConfigAdapter().typeId)) {
      Hive.registerAdapter(WorkoutConfigAdapter());
    }
    if (!Hive.isAdapterRegistered(WorkoutLogAdapter().typeId)) {
      Hive.registerAdapter(WorkoutLogAdapter());
    }
    _box = await Hive.openBox<WorkoutLog>(_historyBoxName);
  }

  // Adds a new log entry when a workout is completed.
  Future<void> addLog(WorkoutConfig config) async {
    final log = WorkoutLog(
      config: config,
      completedAt: DateTime.now(),
    );
    await _box.add(log);
  }

  // Retrieves all logs, sorted with the most recent first.
  List<WorkoutLog> getLogs() {
    final logs = _box.values.toList();
    // Sort by date, descending
    logs.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return logs;
  }
}

// Provider to get an initialized instance of our service
final workoutHistoryServiceProvider = FutureProvider<WorkoutHistoryService>((
    ref) async {
  final service = WorkoutHistoryService();
  await service._init();
  return service;
});


class WorkoutHistoryNotifier extends StateNotifier<List<WorkoutLog>> {
  WorkoutHistoryNotifier(this._service) : super(_service.getLogs());

  final WorkoutHistoryService _service;

  // This method will both save the log AND update the UI state.
  Future<void> addLog(WorkoutConfig config) async {
    await _service.addLog(config);
    // After saving, we refresh the state with the new, complete list of logs.
    state = _service.getLogs();
  }
}

final historyLogsProvider = StateNotifierProvider<WorkoutHistoryNotifier, List<WorkoutLog>>((ref) {
  // It depends on the async service provider.
  final service = ref.watch(workoutHistoryServiceProvider).asData!.value;
  return WorkoutHistoryNotifier(service);
});