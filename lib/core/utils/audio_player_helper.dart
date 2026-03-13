import 'package:audioplayers/audioplayers.dart';
import 'package:logger/logger.dart';

class AudioPlayerHelper {
  final AudioPlayer _player = AudioPlayer();
  final Logger _logger = Logger();
  
  String? _currentlyPlayingPath;
  bool _isPlaying = false;

  bool get isPlaying => _isPlaying;
  String? get currentlyPlayingPath => _currentlyPlayingPath;

  AudioPlayerHelper() {
    _player.onPlayerStateChanged.listen((state) {
      _isPlaying = state == PlayerState.playing;
    });
    
    _player.onPlayerComplete.listen((event) {
      _isPlaying = false;
      _currentlyPlayingPath = null;
    });
  }

  Future<void> play(String path) async {
    try {
      if (_isPlaying && _currentlyPlayingPath == path) {
        await _player.pause();
      } else {
        await _player.stop();
        await _player.play(DeviceFileSource(path));
        _currentlyPlayingPath = path;
      }
    } catch (e) {
      _logger.e('Error playing audio: $e');
    }
  }

  Future<void> stop() async {
    await _player.stop();
    _isPlaying = false;
    _currentlyPlayingPath = null;
  }

  void dispose() {
    _player.dispose();
  }
}
