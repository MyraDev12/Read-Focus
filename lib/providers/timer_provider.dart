import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/audio_service.dart';

final timerProvider = StateNotifierProvider<TimerNotifier, TimerState>(
  (ref) => TimerNotifier(),
);

class TimerState {
  final int duration; // in seconds
  final bool isRunning;
  final int elapsed; // elapsed seconds

  TimerState({
    required this.duration,
    required this.isRunning,
    required this.elapsed,
  });

  TimerState copyWith({
    int? duration,
    bool? isRunning,
    int? elapsed,
  }) {
    return TimerState(
      duration: duration ?? this.duration,
      isRunning: isRunning ?? this.isRunning,
      elapsed: elapsed ?? this.elapsed,
    );
  }
}

class TimerNotifier extends StateNotifier<TimerState> {
  TimerNotifier()
      : super(TimerState(duration: 0, isRunning: false, elapsed: 0));

  Timer? _timer;

  final AudioService _audioService = AudioService.instance;

  void startTimer(int seconds) {
    if (seconds <= 0) return;
    _timer?.cancel();
    state = TimerState(duration: seconds, isRunning: true, elapsed: 0);
    _audioService.playSound(SoundType.start);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final elapsed = state.elapsed + 1;
      if (elapsed >= state.duration) {
        pauseTimer();
        _audioService.playSound(SoundType.notification);
        state = state.copyWith(elapsed: state.duration, isRunning: false);
        _timer?.cancel();
      } else {
        state = state.copyWith(elapsed: elapsed);
      }
    });
  }

  void pauseTimer() {
    if (!state.isRunning) return;
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
    _audioService.playSound(SoundType.pause);
  }

  void resetTimer() {
    _timer?.cancel();
    state = TimerState(duration: 0, isRunning: false, elapsed: 0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
