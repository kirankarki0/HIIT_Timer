import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/timer_notifier.dart';
import '../domain/workout_config.dart';

// Change 1: Converted to a ConsumerStatefulWidget to access initState.
class TimerScreen extends ConsumerStatefulWidget {
  const TimerScreen({super.key, required this.config});

  final WorkoutConfig config;

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> {
  // Change 2: Added initState to perform an action when the widget is first created.
  @override
  void initState() {
    super.initState();

    Future.delayed(Duration.zero, () {
      // It's good practice to check if the widget is still mounted.
      if (mounted) {
        ref.read(timerProvider(widget.config).notifier).startTimer();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // The config is now accessed via `widget.config`
    final config = widget.config;

    ref.listen(timerProvider(config), (previous, next) {
      if (next.phase == 'DONE' && previous?.phase != 'DONE') {
        Future.delayed(const Duration(seconds: 3), () {
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        });
      }
    });

    final timerState = ref.watch(timerProvider(config));
    final notifier = ref.read(timerProvider(config).notifier);

    final Color backgroundColor = switch (timerState.phase) {
      'WORK' => Colors.green.shade700,
      'REST' => Colors.blue.shade700,
      _ => Colors.black87,
    };
    const Color textColor = Colors.white;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                timerState.phase,
                style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: textColor),
              ),
              const SizedBox(height: 20),
              Text(
                timerState.timeLeft.toString(),
                style: TextStyle(fontSize: 120, color: textColor),
              ),
              const SizedBox(height: 20),
              Text(
                'Set ${timerState.currentSet} / ${timerState.totalSets}',
                style: TextStyle(
                    fontSize: 24, color: textColor.withOpacity(0.8)),
              ),
              const SizedBox(height: 5),
              Text(
                'Round ${timerState.currentRound} / ${timerState.totalRounds}',
                style: TextStyle(
                    fontSize: 24, color: textColor.withOpacity(0.8)),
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
                      Icons.stop_circle_outlined, // Changed icon
                      color: textColor,
                    ),
                    iconSize: 80,
                    // Changed action to navigate back to the setup screen.
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}