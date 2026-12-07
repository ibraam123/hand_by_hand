import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Manages voice message audio files in the app documents directory.
///
/// All audio lives locally (folder `voice_messages`). Only the file *name*
/// is stored in the message metadata - never the file content - so nothing
/// is uploaded to any cloud service.
class VoiceFileService {
  static const String folderName = 'voice_messages';

  Future<Directory> _voiceDirectory() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, folderName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Full local path for a stored audio file name.
  Future<String> pathFor(String fileName) async {
    final dir = await _voiceDirectory();
    return p.join(dir.path, fileName);
  }

  /// A new unique full path to record into.
  Future<String> newRecordingPath() async {
    final dir = await _voiceDirectory();
    final name = 'voice_${const Uuid().v4()}.m4a';
    return p.join(dir.path, name);
  }

  /// Whether the audio file for [fileName] exists on this device.
  Future<bool> exists(String fileName) async {
    if (fileName.isEmpty) return false;
    final path = await pathFor(fileName);
    return File(path).existsSync();
  }

  /// Deletes the audio file if it exists. Safe to call for any message.
  Future<void> delete(String fileName) async {
    if (fileName.isEmpty) return;
    final path = await pathFor(fileName);
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Deletes every audio file in the voice folder.
  Future<void> deleteAll() async {
    final dir = await _voiceDirectory();
    await for (final entity in dir.list()) {
      if (entity is File) {
        await entity.delete();
      }
    }
  }
}
