part of 'voice_player_cubit.dart';

@immutable
class VoicePlayerState {
  /// Message currently loaded in the player (null = nothing loaded).
  final String? activeMessageId;
  final bool playing;
  final Duration position;
  final Duration duration;

  const VoicePlayerState({
    this.activeMessageId,
    this.playing = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  VoicePlayerState copyWith({
    String? activeMessageId,
    bool? playing,
    Duration? position,
    Duration? duration,
  }) {
    return VoicePlayerState(
      activeMessageId: activeMessageId,
      playing: playing ?? this.playing,
      position: position ?? this.position,
      duration: duration ?? this.duration,
    );
  }
}
