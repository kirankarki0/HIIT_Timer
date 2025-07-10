import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/audio_service.dart';

class CountdownScreen extends ConsumerStatefulWidget {
  const CountdownScreen({
    super.key,
    required this.duration,
    required this.onFinished,
  });

  final Duration duration;
  final VoidCallback onFinished;

  @override
  ConsumerState<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends ConsumerState<CountdownScreen> {
  late Timer _timer;
  late int _secondsLeft;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.duration.inSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      // Play a countdown sound for the last 3 seconds, similar to the main timer.
      // This check happens *before* decrementing, so it triggers on 4, 3, and 2.
      if (_secondsLeft <= 4 && _secondsLeft > 1) {
        ref.read(audioServiceProvider).playWorkCountdownSound();
      }

      if (_secondsLeft > 1) {
        if (mounted) {
          setState(() => _secondsLeft--);
        }
      } else {
        timer.cancel();
        widget.onFinished();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.secondaryContainer,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'GET READY!',
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '$_secondsLeft',
              style: TextStyle(
                fontSize: 150,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
