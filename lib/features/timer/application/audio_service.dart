import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// A service to handle playing specific workout sounds.
class AudioService {
  final AudioPlayer _player = AudioPlayer();

  Future<void> playWorkCountdownSound() async {
    await _player.play(AssetSource('audio/work_countdown.mp3'));
  }

  Future<void> playRestCountdownSound() async {
    await _player.play(AssetSource('audio/rest_countdown.mp3'));
  }

  Future<void> playWorkOutCompleteSound() async {
    await _player.play(AssetSource('audio/workout_complete.mp3'));
  }

  Future<void> playSetCompleteSound() async {
    await _player.play(AssetSource('audio/set_complete.mp3'));
  }

  void dispose() {
    _player.dispose();
  }
}

final audioServiceProvider = Provider((ref) {
  final service = AudioService();
  ref.onDispose(() => service.dispose());
  return service;
});