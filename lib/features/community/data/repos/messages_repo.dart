import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/message_entitiy.dart';

abstract class CommunityChatRepository {
  Stream<List<MessageEntity>> getMessages();
  Future<void> sendMessage(String text);
  Future<void> sendVoiceMessage({
    required String audioFile,
    required int durationSec,
  });
  Future<void> deleteMessage(String docId);
}

class CommunityChatRepositoryImpl implements CommunityChatRepository {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  CommunityChatRepositoryImpl(this.firestore, this.auth);

  @override
  Stream<List<MessageEntity>> getMessages() {
    return firestore
        .collection("messages")
        .orderBy("createdAt", descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return MessageEntity(
          docId: doc.id,
          id: data["id"] ?? "",
          name: data["name"] ?? (data["id"] as String).split('@').first,
          text: data["text"] ?? "",
          type: data["type"] == "voice" ? MessageType.voice : MessageType.text,
          audioFile: data["audioFile"],
          durationSec: (data["duration"] as num?)?.toInt() ?? 0,
          createdAt: (data["createdAt"] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();
    });
  }

  @override
  Future<void> sendMessage(String text) async {
    final user = auth.currentUser;
    if (user == null || text.trim().isEmpty) return;

    final senderName = user.displayName ?? user.email!.split('@').first;

    await firestore.collection("messages").add({
      "text": text.trim(),
      "id": user.email,
      "senderName": senderName,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> sendVoiceMessage({
    required String audioFile,
    required int durationSec,
  }) async {
    final user = auth.currentUser;
    if (user == null || audioFile.isEmpty) return;

    final senderName = user.displayName ?? user.email!.split('@').first;

    await firestore.collection("messages").add({
      "text": "",
      "type": "voice",
      "audioFile": audioFile,
      "duration": durationSec,
      "id": user.email,
      "senderName": senderName,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteMessage(String docId) async {
    if (docId.isEmpty) return;
    await firestore.collection("messages").doc(docId).delete();
  }
}
