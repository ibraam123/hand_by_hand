import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hand_by_hand/core/services/audio/voice_player_service.dart';
import 'package:meta/meta.dart';

part 'voice_player_state.dart';

/// Single source of truth for voice message playback across all bubbles.
/// Guarantees only one message plays at a time and survives bubble
/// rebuilds and navigation inside the chat.
class VoicePlayerCubit extends Cubit<VoicePlayerState> {
  final VoicePlayerService service;

  StreamSubscription? _positionSub;
  StreamSubscription? _durationSub;
  StreamSubscription? _playingSub;

  VoicePlayerCubit(this.service) : super(const VoicePlayerState()) {
    _positionSub = service.positionStream.listen((position) {
      if (state.activeMessageId != null) {
        emit(state.copyWith(position: position));
      }
    });
    _durationSub = service.durationStream.listen((duration) {
      if (duration != null && state.activeMessageId != null) {
        emit(state.copyWith(duration: duration));
      }
    });
    _playingSub = service.playingStream.listen((playing) {
      if (state.activeMessageId != null) {
        emit(state.copyWith(playing: playing));
      }
    });
  }

  bool isPlaying(String messageId) =>
      state.activeMessageId == messageId && state.playing;

  /// Toggles play/pause for [messageId]. Only one message can be active:
  /// starting a new one stops the previous one automatically (single
  /// shared player instance).
  Future<void> toggle(
    String messageId,
    String filePath,
    Duration fallbackDuration,
  ) async {
    if (state.activeMessageId == messageId) {
      if (state.playing) {
        await service.pause();
      } else {
        if (state.duration > Duration.zero &&
            state.position >= state.duration) {
          await service.seek(Duration.zero);
        }
        await service.resume();
      }
      return;
    }
    emit(
      VoicePlayerState(
        activeMessageId: messageId,
        playing: true,
        duration: fallbackDuration,
      ),
    );
    try {
      await service.play(messageId, filePath);
    } catch (_) {
      emit(const VoicePlayerState());
    }
  }

  Future<void> seek(Duration position) async {
    await service.seek(position);
    emit(state.copyWith(position: position));
  }

  Future<void> stop() async {
    await service.stop();
    emit(const VoicePlayerState());
  }

  @override
  Future<void> close() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _playingSub?.cancel();
    return Future.wait([service.dispose(), super.close()])
        .then((_) => null);
  }
}
