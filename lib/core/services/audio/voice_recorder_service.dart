import 'dart:io';

import 'package:record/record.dart';

import 'voice_file_service.dart';

/// Wraps the `record` package: permission handling, AAC/M4A recording,
/// stop and cancel. No UI concerns live here.
class VoiceRecorderService {
  final VoiceFileService fileService;
  final AudioRecorder _recorder = AudioRecorder();

  String? _currentPath;

  VoiceRecorderService(this.fileService);

  /// Requests the microphone permission (shows the system dialog the
  /// first time). Returns true when granted.
  Future<bool> requestPermission() => _recorder.hasPermission();

  /// Starts recording into a new unique local file (AAC-LC / M4A).
  Future<String> start() async {
    final path = await fileService.newRecordingPath();
    await _recorder.start(
      const RecordConfig(
        numChannels: 1,
        bitRate: 64000,
      ),
      path: path,
    );
    _currentPath = path;
    return path;
  }

  /// Stops the recording and returns the file path, or null on failure.
  Future<String?> stop() async {
    final path = _currentPath;
    _currentPath = null;
    try {
      await _recorder.stop();
    } catch (_) {
      return null;
    }
    if (path != null && !File(path).existsSync()) return null;
    return path;
  }

  /// Cancels the current recording and deletes the partial file.
  Future<void> cancel() async {
    final path = _currentPath;
    _currentPath = null;
    try {
      await _recorder.cancel();
    } catch (_) {
      // Recorder may already be stopped - nothing else to do.
    }
    if (path != null) {
      await fileService.delete(path.split('/').last.split(r'\').last);
    }
  }

  Future<void> dispose() async {
    await _recorder.cancel();
    await _recorder.dispose();
  }
}
