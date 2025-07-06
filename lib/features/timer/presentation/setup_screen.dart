import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Still needed for FilteringTextInputFormatter if we keep text fields
import '../domain/workout_config.dart';
import 'timer_screen.dart'; // Assuming TimerScreen is in the same 'screens' directory or adjusted path

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  // Use int variables directly for better management with steppers
  int _workSeconds = 30;
  int _restSeconds = 10;
  int _roundsPerSet = 8;
  int _numberOfSets = 1;

  final _formKey = GlobalKey<FormState>(); // Still useful for initial validation if we allow manual input later

  // Method to calculate and format the estimated total workout time
  String _getEstimatedTotalTime() {
    int totalWorkoutSeconds = (_workSeconds + _restSeconds) * _roundsPerSet * _numberOfSets;
    // Account for the last rest period not being followed by work if it's the very end of the workout.
    // For simplicity, let's assume each round includes both work and rest, and the sets are sequential.
    // If you need more precise calculation (e.g., no rest after the very last round of the last set),
    // you'd adjust this logic.
    // For now, it's (work + rest) * totalRounds * totalSets.

    int minutes = totalWorkoutSeconds ~/ 60;
    int seconds = totalWorkoutSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _startWorkout() {
    // With steppers, validation is less about "empty" and more about "greater than 0".
    // We can enforce minimums directly in the stepper.
    final config = WorkoutConfig(
      workSeconds: _workSeconds,
      restSeconds: _restSeconds,
      totalRounds: _roundsPerSet,
      totalSets: _numberOfSets,
    );

    // Navigate to the TimerScreen, passing the config.
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TimerScreen(config: config),
      ),
    );
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Craft Your HIIT Challenge'), // More engaging title
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 4, // Add a subtle shadow
      ),
      body: SafeArea(
        child: SingleChildScrollView( // <-- Add SingleChildScrollView
          padding: const EdgeInsets.all(24.0), // Apply padding here
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, // Stretch children horizontally
            children: [
              // Inspirational Header / Message
              Text(
                'Unleash Your Inner Power!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Interval Details Section
              Text(
                'Set Your Intervals',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              _buildNumberStepper(
                label: 'Work Sprint (seconds)',
                value: _workSeconds,
                onChanged: (newValue) {
                  setState(() {
                    _workSeconds = newValue;
                  });
                },
                minValue: 5, // Minimum work duration
                maxValue: 300, // Max work duration
              ),
              const SizedBox(height: 16),
              _buildNumberStepper(
                label: 'Recovery Break (seconds)',
                value: _restSeconds,
                onChanged: (newValue) {
                  setState(() {
                    _restSeconds = newValue;
                  });
                },
                minValue: 5, // Minimum rest duration
                maxValue: 300, // Max rest duration
              ),
              const SizedBox(height: 24),

              // Workout Structure Section
              Text(
                'Structure Your Challenge',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              _buildNumberStepper(
                label: 'Rounds Per Set',
                value: _roundsPerSet,
                onChanged: (newValue) {
                  setState(() {
                    _roundsPerSet = newValue;
                  });
                },
                minValue: 1,
                maxValue: 20,
              ),
              const SizedBox(height: 16),
              _buildNumberStepper(
                label: 'Number of Sets',
                value: _numberOfSets,
                onChanged: (newValue) {
                  setState(() {
                    _numberOfSets = newValue;
                  });
                },
                minValue: 1,
                maxValue: 10,
              ),
              const SizedBox(height: 30),

              // Dynamic Estimated Workout Time
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Estimated Workout Time:',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500),
                    ),
                    Text(
                      _getEstimatedTotalTime(),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // The 'LET'S GO!' Button (No need for Expanded here if it's the last child in a scrollable view)
              ElevatedButton(
                onPressed: _startWorkout,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18), // Larger padding
                  textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), // Larger, bolder text
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12), // Rounded corners
                  ),
                  backgroundColor: Theme.of(context).colorScheme.primary, // Use primary color
                  foregroundColor: Theme.of(context).colorScheme.onPrimary, // Text color
                  elevation: 5, // Add more shadow
                ),
                child: const Text('LET\'S GO!'),
              ),
              const SizedBox(height: 20), // Spacer at the bottom
            ],
          ),
        ),
        // ===> CHANGE ENDS HERE <===
      ),
    );
  }
  // Helper method for the number stepper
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
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium,
        ),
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
                onPressed: value > minValue
                    ? () => onChanged(value - 1)
                    : null, // Disable if at min value
                color: Theme.of(context).colorScheme.primary,
                disabledColor: Colors.grey.shade300,
              ),
              Text(
                '$value',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, size: 28),
                onPressed: value < maxValue
                    ? () => onChanged(value + 1)
                    : null, // Disable if at max value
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