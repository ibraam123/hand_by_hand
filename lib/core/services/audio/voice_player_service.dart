import 'package:just_audio/just_audio.dart';

/// Wraps `just_audio`. A single player instance guarantees that only one
/// voice message plays at a time - starting a new message stops the old one.
class VoicePlayerService {
  final AudioPlayer _player = AudioPlayer();

  String? _activeMessageId;

  String? get activeMessageId => _activeMessageId;

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<bool> get playingStream => _player.playingStream;

  /// Sets [filePath] as the source and plays it, associating the player
  /// with [messageId].
  Future<void> play(String messageId, String filePath) async {
    _activeMessageId = messageId;
    await _player.setFilePath(filePath);
    await _player.play();
  }

  Future<void> pause() => _player.pause();

  Future<void> resume() => _player.play();

  Future<void> seek(Duration position) => _player.seek(position);

  /// Fully stops and clears the current playback.
  Future<void> stop() async {
    _activeMessageId = null;
    await _player.pause();
    await _player.seek(Duration.zero);
  }

  Future<void> dispose() => _player.dispose();
}
