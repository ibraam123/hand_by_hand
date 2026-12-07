import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hand_by_hand/core/services/audio/voice_recorder_service.dart';
import 'package:meta/meta.dart';

part 'voice_recorder_state.dart';

/// Result handed to the message layer when a recording is accepted.
class VoiceRecordingResult {
  final String filePath;
  final String fileName;
  final int durationSec;

  const VoiceRecordingResult({
    required this.filePath,
    required this.fileName,
    required this.durationSec,
  });
}

/// Owns the recording lifecycle and elapsed-time state so no widget
/// talks to the recorder directly.
class VoiceRecorderCubit extends Cubit<VoiceRecorderState> {
  final VoiceRecorderService service;

  Timer? _ticker;
  int _elapsed = 0;

  VoiceRecorderCubit(this.service) : super(const VoiceRecorderIdle());

  bool get isRecording => state is VoiceRecorderRecording;

  /// Starts a new recording. Emits [VoiceRecorderPermissionDenied] when the
  /// microphone permission is refused and [VoiceRecorderError] on failures.
  Future<void> startRecording() async {
    if (isRecording) return;
    try {
      final granted = await service.requestPermission();
      if (!granted) {
        emit(const VoiceRecorderPermissionDenied());
        return;
      }
      await service.start();
      _elapsed = 0;
      emit(const VoiceRecorderRecording(elapsedSec: 0));
      _ticker?.cancel();
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        _elapsed++;
        emit(VoiceRecorderRecording(elapsedSec: _elapsed));
      });
    } catch (e) {
      emit(VoiceRecorderError(e.toString()));
    }
  }

  /// Stops the recording and returns its file and duration,
  /// or null when nothing usable was recorded.
  Future<VoiceRecordingResult?> stopRecording() async {
    _ticker?.cancel();
    _ticker = null;
    if (!isRecording) {
      emit(const VoiceRecorderIdle());
      return null;
    }
    try {
      final path = await service.stop();
      if (path == null || _elapsed == 0) {
        emit(const VoiceRecorderIdle());
        return null;
      }
      final fileName = path.split('/').last.split(r'\').last;
      emit(const VoiceRecorderIdle());
      return VoiceRecordingResult(
        filePath: path,
        fileName: fileName,
        durationSec: _elapsed,
      );
    } catch (e) {
      emit(VoiceRecorderError(e.toString()));
      return null;
    }
  }

  /// Discards the current recording and its partial file.
  Future<void> cancelRecording() async {
    _ticker?.cancel();
    _ticker = null;
    try {
      await service.cancel();
    } finally {
      emit(const VoiceRecorderIdle());
    }
  }

  /// Called on app lifecycle interruptions (incoming call, leaving the
  /// app) so no recording is left dangling.
  Future<void> cancelIfRecording() async {
    if (isRecording) {
      await cancelRecording();
    }
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return Future.wait([service.dispose(), super.close()])
        .then((_) => null);
  }
}
