import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/workout_storage_service.dart';
import '../application/workout_history_service.dart';
import '../domain/workout_config.dart';
import 'load_workout_screen.dart';
import 'timer_screen.dart';
import 'history_screen.dart';

// Changed to a ConsumerStatefulWidget to interact with Riverpod for saving/loading
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  int _workSeconds = 30;
  int _restSeconds = 30;
  int _roundsPerSet = 3;
  int _numberOfSets = 3;

  // Method to calculate and format the estimated total workout time
  String _getEstimatedTotalTime() {
    int totalWorkoutSeconds =
        (_workSeconds + _restSeconds) * _roundsPerSet * _numberOfSets;

    int minutes = totalWorkoutSeconds ~/ 60;
    int seconds = totalWorkoutSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Creates a WorkoutConfig from the current state and navigates to the timer
  void _startWorkout() {
    final config = WorkoutConfig(
      workSeconds: _workSeconds,
      restSeconds: _restSeconds,
      totalRounds: _roundsPerSet,
      totalSets: _numberOfSets,
    );

    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => TimerScreen(config: config)));
  }

  // Logic to save the current workout configuration
  void _saveWorkout() {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Workout'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter workout name'),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: const Text('Save'),
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final config = WorkoutConfig(
                  workSeconds: _workSeconds,
                  restSeconds: _restSeconds,
                  totalRounds: _roundsPerSet,
                  totalSets: _numberOfSets,
                );
                // Use ref to access the provider and save the workout
                ref
                    .read(savedWorkoutsProvider.notifier)
                    .addWorkout(nameController.text, config);
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
    );
  }

  // Logic to load a workout and update the UI
  void _loadWorkout() async {
    final selectedConfig = await Navigator.of(context).push<WorkoutConfig>(
      MaterialPageRoute(builder: (_) => const LoadWorkoutScreen()),
    );

    // If a workout was selected, update the state variables and rebuild the UI
    if (selectedConfig != null) {
      setState(() {
        _workSeconds = selectedConfig.workSeconds;
        _restSeconds = selectedConfig.restSeconds;
        _roundsPerSet = selectedConfig.totalRounds;
        _numberOfSets = selectedConfig.totalSets;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    final historyServiceAsync = ref.watch(workoutHistoryServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Craft Your HIIT Challenge'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 4,
        // The Save/Load buttons are now in the AppBar for easy access
        actions: [
          IconButton(
            icon: const Icon(Icons.history_outlined),
            tooltip: 'Workout History',
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const HistoryScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.save_alt_outlined),
            tooltip: 'Save Workout',
            onPressed: _saveWorkout,
          ),
          IconButton(
            icon: const Icon(Icons.folder_open_outlined),
            tooltip: 'Load Workout',
            onPressed: _loadWorkout,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Unleash Your Inner Power!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Text(
                'Set Your Intervals',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              _buildNumberStepper(
                label: 'Work Sprint (seconds)',
                value: _workSeconds,
                onChanged: (newValue) =>
                    setState(() => _workSeconds = newValue),
                minValue: 5,
                maxValue: 300,
              ),
              const SizedBox(height: 16),
              _buildNumberStepper(
                label: 'Recovery Break (seconds)',
                value: _restSeconds,
                onChanged: (newValue) =>
                    setState(() => _restSeconds = newValue),
                minValue: 5,
                maxValue: 300,
              ),
              const SizedBox(height: 24),
              Text(
                'Structure Your Challenge',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              _buildNumberStepper(
                label: 'Rounds Per Set',
                value: _roundsPerSet,
                onChanged: (newValue) =>
                    setState(() => _roundsPerSet = newValue),
                minValue: 1,
                maxValue: 20,
              ),
              const SizedBox(height: 16),
              _buildNumberStepper(
                label: 'Number of Sets',
                value: _numberOfSets,
                onChanged: (newValue) =>
                    setState(() => _numberOfSets = newValue),
                minValue: 1,
                maxValue: 10,
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.secondaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Estimated Workout Time:',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      _getEstimatedTotalTime(),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                // [FIX] Disable the button while the service is loading.
                onPressed: historyServiceAsync.isLoading ? null : _startWorkout,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  textStyle: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  elevation: 5,
                ),
                // [FIX] Show a loading indicator or the text.
                child: historyServiceAsync.isLoading
                    ? const SizedBox(
                  height: 28,
                  width: 28,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                )
                    : const Text('LET\'S GO!'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method for the number stepper UI component
  Widget _buildNumberStepper({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
    int minValue = 1,
    int maxValue = 100,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, size: 28),
                onPressed: value > minValue ? () => onChanged(value - 1) : null,
                color: Theme.of(context).colorScheme.primary,
                disabledColor: Colors.grey.shade300,
              ),
              Text(
                '$value',
                style: Theme.of(
                  context,
                ).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, size: 28),
                onPressed: value < maxValue ? () => onChanged(value + 1) : null,
                color: Theme.of(context).colorScheme.primary,
                disabledColor: Colors.grey.shade300,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
