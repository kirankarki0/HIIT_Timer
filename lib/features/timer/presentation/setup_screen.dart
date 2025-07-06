import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../domain/workout_config.dart';
import 'timer_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  // Use TextEditingControllers to get the values from the fields.
  final _workController = TextEditingController(text: '30');
  final _restController = TextEditingController(text: '10');
  final _roundsController = TextEditingController(text: '8');

  // [NEW] Add a controller for the number of sets.
  final _setsController = TextEditingController(text: '1');
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _workController.dispose();
    _restController.dispose();
    _roundsController.dispose();
    // [NEW] Dispose the new controller.
    _setsController.dispose();
    super.dispose();
  }

  void _startWorkout() {
    // Validate the form before proceeding.
    if (_formKey.currentState!.validate()) {
      final config = WorkoutConfig(
        workSeconds: int.parse(_workController.text),
        restSeconds: int.parse(_restController.text),
        totalRounds: int.parse(_roundsController.text),
        // [NEW] Pass the number of sets to the config.
        totalSets: int.parse(_setsController.text),
      );

      // Navigate to the TimerScreen, passing the config.
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TimerScreen(config: config),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HIIT Timer Setup'),
        backgroundColor: Theme
            .of(context)
            .colorScheme
            .inversePrimary,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            _buildTextField(
              controller: _workController,
              label: 'Work Duration (seconds)',
            ),
            const SizedBox(height: 20),
            _buildTextField(
              controller: _restController,
              label: 'Rest Duration (seconds)',
            ),
            const SizedBox(height: 20),
            _buildTextField(
              controller: _roundsController,
              label: 'Rounds per Set', // Updated label for clarity
            ),
            const SizedBox(height: 20),
            // [NEW] Add the new input field to the UI.
            _buildTextField(
              controller: _setsController,
              label: 'Number of Sets',
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _startWorkout,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('Start Workout'),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to reduce code duplication (DRY principle).
  TextFormField _buildTextField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty || int.parse(value) == 0) {
          return 'Please enter a value greater than 0';
        }
        return null;
      },
    );
  }
}