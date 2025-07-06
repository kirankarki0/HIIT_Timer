import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'audio_service.dart'; // Import our updated service
import '../domain/workout_config.dart';
import 'workout_history_service.dart';

class TimerState {
  const TimerState({
    required this.timeLeft,
    required this.phase,
    required this.currentRound,
    required this.totalRounds,
    required this.isRunning,
    required this.currentSet, // [NEW]
    required this.totalSets, // [NEW]
  });

  final int timeLeft;
  final String phase; // "WORK", "REST", "DONE"
  final int currentRound;
  final int totalRounds;
  final bool isRunning;
  final int currentSet; // [NEW]
  final int totalSets; // [NEW]

  // A copyWith method is great for immutable state management (DRY principle)
  TimerState copyWith({
    int? timeLeft,
    String? phase,
    int? currentRound,
    int? totalRounds,
    bool? isRunning,
    int? currentSet, // [NEW]
    int? totalSets, // [NEW]
  }) {
    return TimerState(
      timeLeft: timeLeft ?? this.timeLeft,
      phase: phase ?? this.phase,
      currentRound: currentRound ?? this.currentRound,
      totalRounds: totalRounds ?? this.totalRounds,
      isRunning: isRunning ?? this.isRunning,
      currentSet: currentSet ?? this.currentSet, // [NEW]
      totalSets: totalSets ?? this.totalSets,
    );
  }
}

class TimerNotifier extends StateNotifier<TimerState> {
  TimerNotifier(this._config, this._audioService,  this._ref)
      : super(
    TimerState(
      timeLeft: _config.workSeconds,
      phase: 'WORK',
      currentRound: 1,
      totalRounds: _config.totalRounds,
      isRunning: false,
      currentSet: 1,
      totalSets: _config.totalSets,
    ),
  );

  final WorkoutConfig _config;
  final AudioService _audioService;
  final Ref _ref;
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
      currentSet: 1, // [NEW]
      totalSets: _config.totalSets, //
    );
  }

  void _tick() {
    // Play countdown sound based on the current phase.
    final isLastSet = state.currentSet == _config.totalSets;
    final isLastRound = state.currentRound == _config.totalRounds;

    if (state.timeLeft <= 4 && state.timeLeft > 1) {
      if (state.phase == 'WORK') {
        if (state.currentRound < state.totalRounds) {
          _audioService.playRestCountdownSound();
        }else if(isLastRound && isLastSet){
          _audioService.playWorkOutCompleteSound();
        } else if(isLastRound){
          _audioService.playSetCompleteSound();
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

    final isLastRound = state.currentRound == _config.totalRounds;
    final isLastSet = state.currentSet == _config.totalSets;

    if (state.phase == 'WORK') {
      if (isLastRound && isLastSet) {
        // Workout is fully complete.
        _timer?.cancel();
        _ref.read(historyLogsProvider.notifier).addLog(_config);
        state = state.copyWith(timeLeft: 0, phase: 'DONE', isRunning: false);
      } else {
        // Go to a normal rest period.
        state = state.copyWith(timeLeft: _config.restSeconds, phase: 'REST');
      }
    } else if (state.phase == 'REST') {
      // Finished a rest interval
      if (isLastRound) {
        // End of a set. Start the next set.
        state = state.copyWith(
          timeLeft: _config.workSeconds,
          phase: 'WORK',
          currentRound: 1, // Reset rounds
          currentSet: state.currentSet + 1, // Increment sets
        );
      } else {
        // Just start the next round in the current set.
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
  // We pass the 'ref' itself so the notifier can access other providers.
  return TimerNotifier(config, audioService, ref);
});