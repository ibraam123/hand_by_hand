import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hand_by_hand/core/config/app_keys_localization.dart';

import '../logic/message_cubit.dart';
import '../logic/voice_recorder_cubit.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[850] : Colors.white,
        border: Border(
            top: BorderSide(
                color: isDarkMode
                    ? Colors.grey.shade700
                    : Colors.grey.shade300)),
      ),
      child: BlocBuilder<VoiceRecorderCubit, VoiceRecorderState>(
        builder: (context, recState) {
          if (recState is VoiceRecorderRecording) {
            return _RecordingRow(elapsed: recState.elapsedSec);
          }
          if (recState is VoiceRecorderPermissionDenied) {
            return _InfoRow(message: Community.micDenied.tr());
          }
          if (recState is VoiceRecorderError) {
            return _InfoRow(message: Community.recordingError.tr());
          }
          return _InputRow(
            controller: controller,
            isDarkMode: isDarkMode,
            onSend: onSend,
            onMicTap: () =>
                context.read<VoiceRecorderCubit>().startRecording(),
          );
        },
      ),
    );
  }
}

/// Normal input row: text field, send (when typing) or mic (when empty).
class _InputRow extends StatelessWidget {
  final TextEditingController controller;
  final bool isDarkMode;
  final VoidCallback onSend;
  final VoidCallback onMicTap;

  const _InputRow({
    required this.controller,
    required this.isDarkMode,
    required this.onSend,
    required this.onMicTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final hasText = controller.text.isNotEmpty;
        return Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: Community.typeMessage.tr(),
                  hintStyle: TextStyle(
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                  filled: true,
                  fillColor:
                      isDarkMode ? Colors.grey[800] : Colors.grey.shade100,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: hasText ? onSend : onMicTap,
              child: CircleAvatar(
                backgroundColor: hasText
                    ? Colors.deepPurpleAccent
                    : (isDarkMode ? Colors.deepPurpleAccent : Colors.blue),
                child: Icon(
                  hasText ? Icons.send : Icons.mic,
                  color: isDarkMode ? Colors.black : Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Shown while recording: timer + red pulse, cancel, send.
class _RecordingRow extends StatelessWidget {
  final int elapsed;

  const _RecordingRow({required this.elapsed});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.fiber_manual_record, color: Colors.red, size: 16),
        const SizedBox(width: 8),
        Text(
          '${elapsed ~/ 60}:${(elapsed % 60).toString().padLeft(2, '0')}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            Community.recording.tr(),
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        GestureDetector(
          onTap: () =>
              context.read<VoiceRecorderCubit>().cancelRecording(),
          child: const CircleAvatar(
            backgroundColor: Colors.redAccent,
            child: Icon(Icons.delete_outline, color: Colors.white),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () async {
            final recorderCubit = context.read<VoiceRecorderCubit>();
            final messageCubit = context.read<MessageCubit>();
            final recording = await recorderCubit.stopRecording();
            if (recording != null) {
              await messageCubit.sendVoiceMessage(recording);
            }
          },
          child: const CircleAvatar(
            backgroundColor: Colors.deepPurpleAccent,
            child: Icon(Icons.send, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

/// Inline info message (permission denied / recording error).
class _InfoRow extends StatelessWidget {
  final String message;

  const _InfoRow({required this.message});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.error_outline, color: Colors.redAccent, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(message, style: const TextStyle(fontSize: 14))),
      ],
    );
  }
}
