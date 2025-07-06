import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'audio_service.dart'; // Import our updated service
import '../domain/workout_config.dart';

class TimerState {
  const TimerState({
    required this.timeLeft,
    required this.phase,
    required this.currentRound,
    required this.totalRounds,
    required this.isRunning,
  });

  final int timeLeft;
  final String phase; // "WORK", "REST", "DONE"
  final int currentRound;
  final int totalRounds;
  final bool isRunning;

  // A copyWith method is great for immutable state management (DRY principle)
  TimerState copyWith({
    int? timeLeft,
    String? phase,
    int? currentRound,
    int? totalRounds,
    bool? isRunning,
  }) {
    return TimerState(
      timeLeft: timeLeft ?? this.timeLeft,
      phase: phase ?? this.phase,
      currentRound: currentRound ?? this.currentRound,
      totalRounds: totalRounds ?? this.totalRounds,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}

class TimerNotifier extends StateNotifier<TimerState> {
  TimerNotifier(this._config, this._audioService)
      : super(
    TimerState(
      timeLeft: _config.workSeconds,
      phase: 'WORK',
      currentRound: 1,
      totalRounds: _config.totalRounds,
      isRunning: false,
    ),
  );

  final WorkoutConfig _config;
  final AudioService _audioService;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void startTimer() {
    if (state.isRunning) return;
    if (state.phase == 'DONE') return; // Don't start a completed workout

    state = state.copyWith(isRunning: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void pauseTimer() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void resetTimer() {
    _timer?.cancel();
    state = TimerState(
      timeLeft: _config.workSeconds,
      phase: 'WORK',
      currentRound: 1,
      totalRounds: _config.totalRounds,
      isRunning: false,
    );
  }

  void _tick() {
    // Play countdown sound based on the current phase.
    if (state.timeLeft <= 4 && state.timeLeft > 1) {
      if (state.phase == 'WORK') {
        if (state.currentRound < state.totalRounds) {
          _audioService.playRestCountdownSound();
        }else{
          _audioService.playWorkOutCompleteSound();
        }
      } else if (state.phase == 'REST') {
        _audioService.playWorkCountdownSound();
      }
    }

    if (state.timeLeft > 1) {
      state = state.copyWith(timeLeft: state.timeLeft - 1);
    } else {
      _switchPhase();
    }
  }

  void _switchPhase() {
    if (state.phase == 'WORK') {
      // Finished a work interval, switch to REST
      if (state.currentRound < _config.totalRounds) {
        // If not the final round, switch to REST.
        state = state.copyWith(
          timeLeft: _config.restSeconds,
          phase: 'REST',
        );
      } else {
        _timer?.cancel();
        state = state.copyWith(
          timeLeft: 0,
          phase: 'DONE',
          isRunning: false,
        );
      }
    } else if (state.phase == 'REST') {
      // Finished a rest interval
      if (state.currentRound < _config.totalRounds) {
        // Start the next round
        state = state.copyWith(
          timeLeft: _config.workSeconds,
          phase: 'WORK',
          currentRound: state.currentRound + 1,
        );
      }
    }
  }
}

final timerProvider = StateNotifierProvider.autoDispose
    .family<TimerNotifier, TimerState, WorkoutConfig>((ref, config) {
  final audioService = ref.watch(audioServiceProvider);
  // The fix is here: pass both 'config' and 'audioService' in the correct order.
  return TimerNotifier(config, audioService);
});