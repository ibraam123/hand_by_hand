part of 'voice_recorder_cubit.dart';

@immutable
sealed class VoiceRecorderState {
  const VoiceRecorderState();
}

final class VoiceRecorderIdle extends VoiceRecorderState {
  const VoiceRecorderIdle();
}

final class VoiceRecorderRecording extends VoiceRecorderState {
  final int elapsedSec;

  const VoiceRecorderRecording({required this.elapsedSec});
}

final class VoiceRecorderPermissionDenied extends VoiceRecorderState {
  const VoiceRecorderPermissionDenied();
}

final class VoiceRecorderError extends VoiceRecorderState {
  final String message;

  const VoiceRecorderError(this.message);
}
