import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hand_by_hand/core/config/app_keys_localization.dart';
import 'package:hand_by_hand/core/services/audio/voice_file_service.dart';
import 'package:hand_by_hand/init_dependcies.dart';

import '../../domain/entities/message_entitiy.dart';
import '../logic/voice_player_cubit.dart';

/// Voice message content for a chat bubble: play/pause, waveform with
/// playback progress, seek, and total duration. Falls back to a
/// "voice unavailable" row when the audio file does not exist on this
/// device (voice messages are stored locally on the sender's device).
class VoiceMessageBubble extends StatefulWidget {
  final MessageEntity message;
  final bool isMe;
  final bool isDark;

  const VoiceMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.isDark,
  });

  @override
  State<VoiceMessageBubble> createState() => _VoiceMessageBubbleState();
}

class _VoiceMessageBubbleState extends State<VoiceMessageBubble> {
  String? _localPath;

  VoiceFileService get _fileService =>
      serviceLocator<VoiceFileService>();

  String get _playerKey =>
      widget.message.docId.isNotEmpty
          ? widget.message.docId
          : widget.message.createdAt.millisecondsSinceEpoch.toString();

  @override
  void initState() {
    super.initState();
    _resolveFile();
  }

  Future<void> _resolveFile() async {
    final fileName = widget.message.audioFile ?? '';
    if (fileName.isEmpty) return;
    final exists = await _fileService.exists(fileName);
    if (!exists || !mounted) return;
    final path = await _resolvePath(fileName);
    if (mounted) {
      setState(() {
        _localPath = path;
      });
    }
  }

  Future<String> _resolvePath(String fileName) =>
      _fileService.pathFor(fileName);

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final fallbackDuration = Duration(seconds: message.durationSec);

    if (_localPath == null) {
      return _UnavailableVoice(
        duration: fallbackDuration,
        color: widget.isMe || widget.isDark ? Colors.white : Colors.black,
      );
    }

    return BlocBuilder<VoicePlayerCubit, VoicePlayerState>(
      builder: (context, playerState) {
        final isActive = playerState.activeMessageId == _playerKey;
        final duration =
            (isActive && playerState.duration > Duration.zero)
                ? playerState.duration
                : fallbackDuration;
        final position =
            isActive ? playerState.position : Duration.zero;
        final progress =
            duration.inMilliseconds == 0
                ? 0.0
                : (position.inMilliseconds / duration.inMilliseconds)
                    .clamp(0.0, 1.0);
        final playing = isActive && playerState.playing;

        final foreground =
            widget.isMe || widget.isDark ? Colors.white : Colors.black;
        final buttonColor = widget.isMe
            ? Colors.white
            : (widget.isDark ? Colors.deepPurpleAccent : Colors.blue);

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () {
                context.read<VoicePlayerCubit>().toggle(
                      _playerKey,
                      _localPath!,
                      fallbackDuration,
                    );
              },
              child: CircleAvatar(
                radius: 18,
                backgroundColor: buttonColor,
                child: Icon(
                  playing ? Icons.pause : Icons.play_arrow,
                  color: widget.isMe
                      ? (widget.isDark ? Colors.deepPurpleAccent : Colors.blue)
                      : Colors.white,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Waveform(
                    seed: _playerKey,
                    progress: progress,
                    color: foreground,
                    onSeek: (fraction) {
                      final target = duration * fraction;
                      context
                          .read<VoicePlayerCubit>()
                          .seek(target);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _formatDuration(isActive ? position : fallbackDuration),
              style: TextStyle(
                color: foreground.withValues(alpha: 0.85),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Simple deterministic waveform-style progress indicator, tap-to-seek.
class _Waveform extends StatelessWidget {
  final String seed;
  final double progress;
  final Color color;
  final void Function(double fraction) onSeek;

  const _Waveform({
    required this.seed,
    required this.progress,
    required this.color,
    required this.onSeek,
  });

  List<double> _heights() {
    int hash = 0;
    for (final code in seed.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    return List.generate(
      22,
      (i) {
        hash = (hash * 1103515245 + 12345) & 0x7fffffff;
        return 0.3 + ((hash >> 8) % 70) / 100.0;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final heights = _heights();
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (details) {
        final box = context.findRenderObject() as RenderBox?;
        if (box == null || box.size.width == 0) return;
        final fraction =
            (details.localPosition.dx / box.size.width).clamp(0.0, 1.0);
        onSeek(fraction);
      },
      child: SizedBox(
        height: 28,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final barWidth = constraints.maxWidth / (heights.length * 1.6);
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(heights.length, (i) {
                final played = (i + 1) / heights.length <= progress;
                return Container(
                  width: barWidth,
                  height: 6 + heights[i] * 22,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: played ? 1.0 : 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}

class _UnavailableVoice extends StatelessWidget {
  final Duration duration;
  final Color color;

  const _UnavailableVoice({required this.duration, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.mic_none, color: color.withValues(alpha: 0.7), size: 20),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            Community.voiceUnavailable.tr(),
            style: TextStyle(
              color: color.withValues(alpha: 0.7),
              fontSize: 13,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
