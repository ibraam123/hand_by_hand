enum MessageType { text, voice }

/// Domain entity for a community chat message.
///
/// Voice messages store only the audio *file name* (e.g. `voice_xxx.m4a`).
/// The audio itself lives exclusively in the app documents directory of the
/// device that recorded it - it is never uploaded anywhere.
class MessageEntity {
  final String id;
  final String name;
  final String text;
  final DateTime createdAt;

  /// Firestore document id, needed to delete a message.
  final String docId;

  final MessageType type;

  /// Local audio file name for voice messages (inside the
  /// `voice_messages` folder of the app documents directory).
  final String? audioFile;

  /// Recorded duration in seconds (voice messages).
  final int durationSec;

  MessageEntity({
    required this.id,
    required this.name,
    required this.text,
    required this.createdAt,
    this.docId = '',
    this.type = MessageType.text,
    this.audioFile,
    this.durationSec = 0,
  });

  bool get isVoice => type == MessageType.voice;
}
