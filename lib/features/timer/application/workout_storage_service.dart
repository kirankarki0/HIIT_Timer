import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/workout_config.dart';

// This service handles all interactions with local storage.
class WorkoutStorageService {
  WorkoutStorageService(this._prefs);

  final SharedPreferences _prefs;
  static const _storageKey = 'saved_workouts';

  // Fetches all saved workout names and their configurations.
  Map<String, WorkoutConfig> getSavedWorkouts() {
    final workoutKeys = _prefs.getStringList(_storageKey) ?? [];
    final Map<String, WorkoutConfig> workouts = {};

    for (final key in workoutKeys) {
      final jsonString = _prefs.getString(key);
      if (jsonString != null) {
        workouts[key] = WorkoutConfig.fromJson(jsonString);
      }
    }
    return workouts;
  }

  // Saves a new workout configuration with a given name.
  Future<void> saveWorkout(String name, WorkoutConfig config) async {
    // Get the current list of workout names
    final workoutKeys = _prefs.getStringList(_storageKey) ?? [];

    // Add the new name if it doesn't exist
    if (!workoutKeys.contains(name)) {
      workoutKeys.add(name);
      await _prefs.setStringList(_storageKey, workoutKeys);
    }

    // Save the workout config itself
    await _prefs.setString(name, config.toJson());
  }

  // Deletes a workout by its name.
  Future<void> deleteWorkout(String name) async {
    final workoutKeys = _prefs.getStringList(_storageKey) ?? [];
    if (workoutKeys.contains(name)) {
      workoutKeys.remove(name);
      await _prefs.setStringList(_storageKey, workoutKeys);
      await _prefs.remove(name);
    }
  }
}

// --- Providers ---

// Provider for the SharedPreferences instance.
// We use a FutureProvider because getting the instance is an async operation.
final sharedPreferencesProvider =
FutureProvider<SharedPreferences>((ref) => SharedPreferences.getInstance());

// Provider for our WorkoutStorageService.
// It depends on the sharedPreferencesProvider.
final workoutStorageServiceProvider = Provider<WorkoutStorageService>((ref) {
  // .when allows us to handle the loading/data/error states of the FutureProvider.
  final prefs = ref.watch(sharedPreferencesProvider).when(
    data: (prefs) => prefs,
    loading: () => throw Exception("SharedPreferences not yet available"),
    error: (err, stack) => throw Exception("SharedPreferences failed: $err"),
  );
  return WorkoutStorageService(prefs);
});

// A provider to manage the state of the saved workouts list.
// This will allow our UI to automatically update when workouts are added/deleted.
final savedWorkoutsProvider =
StateNotifierProvider<SavedWorkoutsNotifier, Map<String, WorkoutConfig>>(
        (ref) {
      final storageService = ref.watch(workoutStorageServiceProvider);
      return SavedWorkoutsNotifier(storageService);
    });

class SavedWorkoutsNotifier extends StateNotifier<Map<String, WorkoutConfig>> {
  SavedWorkoutsNotifier(this._storageService)
      : super(_storageService.getSavedWorkouts());

  final WorkoutStorageService _storageService;

  void addWorkout(String name, WorkoutConfig config) async {
    await _storageService.saveWorkout(name, config);
    state = _storageService.getSavedWorkouts(); // Refresh state
  }

  void removeWorkout(String name) async {
    await _storageService.deleteWorkout(name);
    state = _storageService.getSavedWorkouts(); // Refresh state
  }
}