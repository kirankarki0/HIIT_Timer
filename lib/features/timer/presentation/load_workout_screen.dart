import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/workout_storage_service.dart';
import '../domain/workout_config.dart';

class LoadWorkoutScreen extends ConsumerWidget {
  const LoadWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedWorkouts = ref.watch(savedWorkoutsProvider);
    final notifier = ref.read(savedWorkoutsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Load Workout'),
      ),
      body: savedWorkouts.isEmpty
          ? const Center(
        child: Text(
          'No saved workouts yet.',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      )
          : ListView.builder(
        itemCount: savedWorkouts.length,
        itemBuilder: (context, index) {
          final workoutName = savedWorkouts.keys.elementAt(index);
          final workoutConfig = savedWorkouts.values.elementAt(index);

          return ListTile(
            title: Text(workoutName),
            subtitle: Text(
                'Work: ${workoutConfig.workSeconds}s, Rest: ${workoutConfig
                    .restSeconds}s, Rounds: ${workoutConfig
                    .totalRounds}, Sets: ${workoutConfig.totalSets}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => notifier.removeWorkout(workoutName),
            ),
            onTap: () {
              // Pop the screen and return the selected config.
              Navigator.of(context).pop(workoutConfig);
            },
          );
        },
      ),
    );
  }
}