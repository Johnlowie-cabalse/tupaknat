import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_message.dart';

class DatabaseService {
  static String _boxName(String personaId) => 'chat_$personaId';

  static Future<Box<ChatMessage>> _openBox(String personaId) async {
    if (!Hive.isBoxOpen(_boxName(personaId))) {
      return await Hive.openBox<ChatMessage>(_boxName(personaId));
    }
    return Hive.box<ChatMessage>(_boxName(personaId));
  }

  /// Load local + cloud history (SAFE SYNC)
  static Future<List<ChatMessage>> loadHistory(String personaId) async {
    final box = await _openBox(personaId);
    final localMessages = box.values.toList();

    final cloudMessages = await _loadFromCloud(personaId);

    // ✅ Restore from cloud ONLY if local is empty
    if (localMessages.isEmpty && cloudMessages.isNotEmpty) {
      await box.addAll(cloudMessages);
      return cloudMessages;
    }

    return localMessages;
  }

  /// Save message locally + to Firestore
  static Future<void> saveMessage(
      String personaId, ChatMessage message) async {
    final box = await _openBox(personaId);
    await box.add(message);

    await FirebaseFirestore.instance
        .collection('personas')
        .doc(personaId)
        .collection('messages')
        .add(message.toJson());
  }

  static Future<List<ChatMessage>> _loadFromCloud(
      String personaId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('personas')
        .doc(personaId)
        .collection('messages')
        .orderBy('timestamp')
        .get();

    return snapshot.docs
        .map((d) => ChatMessage.fromJson(d.data()))
        .toList();
  }

  /// 🔥 CLEAR CHAT (LOCAL + CLOUD, BULLETPROOF)
  static Future<void> clearHistory(String personaId) async {
    final box = await _openBox(personaId);

    // 1️⃣ Clear Hive
    await box.clear();

    // 2️⃣ Batch delete Firestore messages
    final collection = FirebaseFirestore.instance
        .collection('personas')
        .doc(personaId)
        .collection('messages');

    final snapshot = await collection.get();
    final batch = FirebaseFirestore.instance.batch();

    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }
}