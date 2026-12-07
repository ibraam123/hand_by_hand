import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hand_by_hand/core/services/audio/voice_file_service.dart';
import 'package:hand_by_hand/features/community/data/repos/messages_repo.dart';

import '../../domain/entities/message_entitiy.dart';

import 'voice_recorder_cubit.dart';

part 'message_state.dart';

class MessageCubit extends Cubit<MessageState> {
  final CommunityChatRepository repository;
  final VoiceFileService voiceFileService;
  StreamSubscription? _messageSubscription;


  MessageCubit(this.repository, {VoiceFileService? voiceFileService})
      : voiceFileService = voiceFileService ?? VoiceFileService(),
        super(MessageInitial());

  void loadMessages() {
    _messageSubscription?.cancel();
    emit(MessageLoading());
    repository.getMessages().listen((messages) {
      emit(MessageLoaded(messages));
    }, onError: (e) {
      emit(MessageError(e.toString()));
    });
  }

  Future<void> sendMessage(String text) async {
    await repository.sendMessage(text);
  }

  /// Sends a voice message: only the local file name + duration go to
  /// Firestore. The audio file itself stays on this device.
  Future<void> sendVoiceMessage(VoiceRecordingResult recording) async {
    await repository.sendVoiceMessage(
      audioFile: recording.fileName,
      durationSec: recording.durationSec,
    );
  }

  /// Deletes a message permanently. For voice messages the local audio
  /// file (if it exists on this device) is deleted as well.
  Future<void> deleteMessage(MessageEntity message) async {
    try {
      await repository.deleteMessage(message.docId);
      if (message.isVoice && message.audioFile != null) {
        await voiceFileService.delete(message.audioFile!);
      }
    } catch (e) {
      emit(MessageError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _messageSubscription?.cancel();
    return super.close();
  }
}
