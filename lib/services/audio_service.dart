import 'package:audioplayers/audioplayers.dart';

enum SoundType { start, pause, notification }

class AudioService {
  AudioService._privateConstructor();

  static final AudioService instance = AudioService._privateConstructor();

  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> playSound(SoundType type) async {
    try {
      String assetPath;
      switch (type) {
        case SoundType.start:
          assetPath = 'assets/sounds/start.mp3';
          break;
        case SoundType.pause:
          assetPath = 'assets/sounds/pause.mp3';
          break;
        case SoundType.notification:
          assetPath = 'assets/sounds/notification.mp3';
          break;
      }
      // Since we have no assets folder per instruction, use online sounds (free CDN)
      // Substitute with URLs for sounds:
      final url = _getSoundUrl(type);
      await _audioPlayer.play(UrlSource(url));
    } catch (_) {
      // Ignore audio errors silently
    }
  }

  String _getSoundUrl(SoundType type) {
    switch (type) {
      case SoundType.start:
        return 'https://actions.google.com/sounds/v1/cartoon/clang_and_wobble.ogg';
      case SoundType.pause:
        return 'https://actions.google.com/sounds/v1/cartoon/wood_plank_flicks.ogg';
      case SoundType.notification:
        return 'https://actions.google.com/sounds/v1/alarms/alarm_clock.ogg';
    }
  }
}
