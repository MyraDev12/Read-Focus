import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:audioplayers/audioplayers.dart';

// Timer state provider using Riverpod
final timerProvider = StateNotifierProvider<TimerNotifier, TimerState>((ref) {
  return TimerNotifier();
});

class TimerState {
  final Duration totalDuration;
  final Duration elapsed;
  final bool isRunning;

  TimerState({
    required this.totalDuration,
    required this.elapsed,
    required this.isRunning,
  });

  TimerState copyWith({
    Duration? totalDuration,
    Duration? elapsed,
    bool? isRunning,
  }) {
    return TimerState(
      totalDuration: totalDuration ?? this.totalDuration,
      elapsed: elapsed ?? this.elapsed,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}

class TimerNotifier extends StateNotifier<TimerState> {
  Timer? _timer;
  final AudioPlayer _audioPlayer = AudioPlayer();

  TimerNotifier()
      : super(TimerState(
          totalDuration: const Duration(minutes: 25),
          elapsed: Duration.zero,
          isRunning: false,
        ));

  void start() {
    if (state.isRunning) return;
    _playSound('start');
    state = state.copyWith(isRunning: true);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final newElapsed = state.elapsed + const Duration(seconds: 1);

      if (newElapsed >= state.totalDuration) {
        stop();
        _playSound('end');
      } else {
        state = state.copyWith(elapsed: newElapsed);
      }
    });
  }

  void pause() {
    if (!state.isRunning) return;
    _playSound('pause');
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void reset() {
    _timer?.cancel();
    state = TimerState(
      totalDuration: state.totalDuration,
      elapsed: Duration.zero,
      isRunning: false,
    );
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    state = state.copyWith(isRunning: false);
  }



  void setDuration(Duration duration) {
    if (state.isRunning) return; // Prevent changing while running
    state = state.copyWith(totalDuration: duration, elapsed: Duration.zero);
  }

  Future<void> _playSound(String action) async {
    // Simple sounds for start, pause, end - you can replace with your own assets
    String assetPath;
    switch (action) {
      case 'start':
        assetPath = 'assets/sounds/start.mp3';
        break;
      case 'pause':
        assetPath = 'assets/sounds/pause.mp3';
        break;
      case 'end':
        assetPath = 'assets/sounds/end.mp3';
        break;
      default:
        return;
    }
    try {
      await _audioPlayer.play(AssetSource(assetPath));
    } catch (_) {
      // Fail silently if audio fails
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}

class TimerScreen extends ConsumerWidget {
  const TimerScreen({Key? key}) : super(key: key);

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(timerProvider);
    final timerNotifier = ref.read(timerProvider.notifier);

    final totalSeconds = timerState.totalDuration.inSeconds;
    final elapsedSeconds = timerState.elapsed.inSeconds;
    final progress = totalSeconds == 0 ? 0.0 : elapsedSeconds / totalSeconds;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reading Timer'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularPercentIndicator(
              radius: 160,
              lineWidth: 14,
              percent: progress.clamp(0.0, 1.0),
              center: Text(
                _formatDuration(timerState.totalDuration - timerState.elapsed),
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              progressColor: Theme.of(context).colorScheme.primary,
              backgroundColor:
                  Theme.of(context).colorScheme.primary.withOpacity(0.2),
              animation: true,
              animateFromLastPercent: true,
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  icon: Icon(
                      timerState.isRunning ? Icons.pause : Icons.play_arrow),
                  label: Text(timerState.isRunning ? 'Pause' : 'Start'),
                  onPressed: () {
                    if (timerState.isRunning) {
                      timerNotifier.pause();
                    } else {
                      timerNotifier.start();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(120, 48),
                  ),
                ),
                const SizedBox(width: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                  onPressed: () {
                    timerNotifier.reset();
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(120, 48),
                    backgroundColor:
                        Theme.of(context).colorScheme.secondary.withOpacity(0.7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              'Set Timer Duration:',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            DurationSelector(
              initialDuration: timerState.totalDuration,
              onDurationChanged: (newDuration) {
                timerNotifier.setDuration(newDuration);
              },
              enabled: !timerState.isRunning,
            ),
          ],
        ),
      ),
    );
  }
}

class DurationSelector extends StatefulWidget {
  final Duration initialDuration;
  final ValueChanged<Duration> onDurationChanged;
  final bool enabled;

  const DurationSelector({
    Key? key,
    required this.initialDuration,
    required this.onDurationChanged,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<DurationSelector> createState() => _DurationSelectorState();
}

class _DurationSelectorState extends State<DurationSelector> {
  late int _minutes;

  @override
  void initState() {
    super.initState();
    _minutes = widget.initialDuration.inMinutes;
  }

  void _updateMinutes(int newMinutes) {
    if (newMinutes < 1) return;
    setState(() {
      _minutes = newMinutes;
    });
    widget.onDurationChanged(Duration(minutes: _minutes));
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: widget.enabled ? () => _updateMinutes(_minutes - 1) : null,
        ),
        Text(
          '$_minutes min',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: widget.enabled ? () => _updateMinutes(_minutes + 1) : null,
        ),
      ],
    );
  }
}