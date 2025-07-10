import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/timer_notifier.dart';
import '../domain/workout_config.dart';
import '../application/workout_history_service.dart'; // Make sure this is correctly imported

import 'package:lottie/lottie.dart';
import 'package:wakelock_plus/wakelock_plus.dart'; // [MODIFIED] Import the new package

class TimerScreen extends ConsumerStatefulWidget {
  const TimerScreen({super.key, required this.config});

  final WorkoutConfig config;

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> {

  @override
  void initState() {
    super.initState();
    // Start the timer immediately after the first frame is built.
    Future.delayed(Duration.zero, () {
      if (mounted) {
        ref.read(timerProvider(widget.config).notifier).startTimer();
      }
    });
  }


  @override
  void dispose() {
    // It's good practice to ensure the wakelock is disabled when the screen is disposed.
    WakelockPlus.disable();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {

    ref.listen<TimerState>(timerProvider(widget.config), (previous, next) {
      // Enable wakelock if the timer is running and not done.
      // Disable it if the timer is paused or the workout is complete.
      if (next.isRunning && next.phase != 'DONE') {
        WakelockPlus.enable();
      } else {
        WakelockPlus.disable();
      }
    });

    final timerState = ref.watch(timerProvider(widget.config));

    // The background color changes based on the phase.
    final Color backgroundColor = switch (timerState.phase) {
      'WORK' => Colors.green.shade700,
      'REST' => Colors.blue.shade700,
      _ => Colors.yellow.shade500, // 'DONE' or initial state, will be overridden by Stack
    };

    return Scaffold(
      backgroundColor: backgroundColor, // This will be the base color before the Stack's background takes over for 'DONE'
      // Based on the phase, we show either the timer or the completion screen.
      body: SafeArea(
        child: Center(
          child: timerState.phase == 'DONE'
              ? _buildCongratulationsScreen(
            context,
            totalWorkoutDuration: timerState.totalWorkoutDuration ?? Duration.zero,
          )
              : _buildTimerScreen(context, timerState),
        ),
      ),
    );
  }

  // Widget for the main timer display
  Widget _buildTimerScreen(BuildContext context, TimerState timerState) {
    final notifier = ref.read(timerProvider(widget.config).notifier);
    const Color textColor = Colors.white;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          timerState.phase,
          style: TextStyle(
              fontSize: 40, fontWeight: FontWeight.bold, color: textColor),
        ),
        const SizedBox(height: 20),
        Text(
          timerState.timeLeft.toString(),
          style: TextStyle(fontSize: 120, color: textColor),
        ),
        const SizedBox(height: 20),
        Text(
          'Set ${timerState.currentSet} / ${timerState.totalSets}',
          style: TextStyle(fontSize: 24, color: textColor.withOpacity(0.8)),
        ),
        const SizedBox(height: 5),
        Text(
          'Round ${timerState.currentRound} / ${timerState.totalRounds}',
          style: TextStyle(fontSize: 24, color: textColor.withOpacity(0.8)),
        ),
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(
                timerState.isRunning
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_filled,
                color: textColor,
              ),
              iconSize: 80,
              onPressed: () {
                if (timerState.isRunning) {
                  notifier.pauseTimer();
                } else {
                  notifier.startTimer();
                }
              },
            ),
            const SizedBox(width: 20),
            IconButton(
              icon: Icon(
                Icons.replay_circle_filled_outlined,
                color: textColor,
              ),
              iconSize: 80,
              onPressed: () => notifier.resetTimer(),
            ),
            const SizedBox(width: 20),
            IconButton(
              icon: Icon(
                Icons.stop_circle_outlined,
                color: textColor,
              ),
              iconSize: 80,
              onPressed: () => notifier.stopTimer(), // Call the new stopTimer method in notifier
            ),
          ],
        )
      ],
    );
  }

  // Assuming you have a way to pass the totalWorkoutDuration from TimerScreen
  // to this completion screen. This method expects it as a parameter.
  Widget _buildCongratulationsScreen(BuildContext context, {required Duration totalWorkoutDuration}) {
    // Define a color scheme that offers good contrast on the new background
    // and aligns with a celebratory feel.
    // Assuming your app's main theme uses good primary/secondary colors.
    final Color primaryTextColor = Colors.white; // Good for light text on a potentially dark gradient
    final Color secondaryTextColor = primaryTextColor.withOpacity(0.8);
    final Color accentColor = Theme.of(context).colorScheme.tertiary; // Use a tertiary/accent color from your theme
    final Color primaryBrandColor = Theme.of(context).colorScheme.primary; //

    // Helper to format the duration
    String _formatDuration(Duration duration) {
      String twoDigits(int n) => n.toString().padLeft(2, '0');
      final String minutes = twoDigits(duration.inMinutes.remainder(60));
      final String seconds = twoDigits(duration.inSeconds.remainder(60));
      return '$minutes:$seconds';
    }

    return Scaffold( // Use Scaffold here to set the background image
      backgroundColor: Colors.transparent, // Make Scaffold transparent to show Stack background
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft, // Start from top-left
                  end: Alignment.bottomRight, // End at bottom-right for a dynamic feel
                  colors: [
                    primaryBrandColor.withOpacity(0.8), // Your app's primary color, slightly transparent
                    primaryBrandColor, // Your app's primary color
                    Colors.purple.shade900, // Example of a darker shade, adjust as needed
                  ],
                  stops: const [0.0, 0.5, 1.0], // Control color distribution
                ),
              ),
            ),
          ),
          // 2. Confetti Animation (positioned on top)
          Positioned.fill(
            child: Lottie.asset(
              'assets/lottie/confetti_burst.json', // Your confetti Lottie file
              repeat: false, // Play once
              fit: BoxFit.cover, // Ensure it covers the screen
              // You might want to control the animation playback
              // If this is a StatefulWidget, you'd use a LottieController:
              // controller: _lottieController,
              // onLoaded: (composition) { _lottieController.forward(); },
              // If it needs to be smaller, wrap in Align or Center and give it a size
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 3. Victory Message & Icon (Stronger, more intentional)
                const SizedBox(height: 50), // Add some top spacing
                Icon( // You might want to change this to a stronger custom icon or asset
                  Icons.check_circle_rounded, // More definitive completion icon
                  color: accentColor, // Use accent color for impact
                  size: 100, // Slightly smaller than before for balance
                ),
                const SizedBox(height: 20),
                Text(
                  'Congratulations!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: primaryTextColor, // High contrast text
                    // Add a subtle shadow for pop
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 5,
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10), // Reduced spacing
                Text(
                  'You crushed it!', // Punchier, more motivational
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: primaryTextColor.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 30),

                // 4. Total Time Metric
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: primaryTextColor.withOpacity(0.15), // Slightly transparent white container
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: primaryTextColor.withOpacity(0.3), width: 1), // Subtle border
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Total Workout Time:',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: primaryTextColor.withOpacity(0.9),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _formatDuration(totalWorkoutDuration), // Display formatted duration
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: accentColor, // Highlight with accent color
                          letterSpacing: 1.5, // A little spacing for digits
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 3,
                              offset: const Offset(1, 1),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 50), // Spacing before the button

                // 5. "Start Another Workout" Button
                ElevatedButton(
                  onPressed: () {
                    // This will likely navigate back to the SetupScreen
                    // Assuming popping until the SetupScreen or a named route
                    // Ensure you pop the current TimerScreen off the stack.
                    // If SetupScreen is the first route, popUntil works.
                    ref
                        .read(historyLogsProvider.notifier)
                        .addLog(widget.config);
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20), // Larger padding for impact
                    textStyle: const TextStyle(
                      fontSize: 22, // Larger font
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30), // More rounded/pill-shaped
                    ),
                    backgroundColor: accentColor, // Use the vibrant accent color
                    foregroundColor: Theme.of(context).colorScheme.onTertiary, // Text color that contrasts well
                    elevation: 8, // More prominent shadow
                    shadowColor: accentColor.withOpacity(0.5), // Shadow matches button color
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // Keep row content minimal
                    children: [
                      const Text('SAVE WORKOUT'),
                      const SizedBox(width: 10),
                      Icon(Icons.play_arrow_rounded, size: 28), // Play icon
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    // Just navigate back, don't save
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white.withOpacity(0.8),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Discard and Exit'),
                ),
                const SizedBox(height: 20), // Bottom padding
              ],
            ),
          ),
        ],
      ),
    );
  }
}