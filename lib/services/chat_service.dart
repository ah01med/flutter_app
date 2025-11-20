import 'package:belajarhub/models/message_model.dart';
import 'package:belajarhub/utils/constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  ChatService._();

  static final ChatService instance = ChatService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _chats =>
      _db.collection(colChats);

  /// Deterministic chat ID based on lexicographically sorted user IDs.
  String buildChatId(String tutorId, String learnerId) {
    final sorted = [tutorId, learnerId]..sort();
    return sorted.join('_');
  }

  Future<String> getOrCreateChatId(
    String tutorId,
    String learnerId, {
    String? bookingId,
  }) async {
    final chatId = buildChatId(tutorId, learnerId);
    final chatRef = _chats.doc(chatId);
    final chatSnapshot = await chatRef.get();
    if (!chatSnapshot.exists) {
      await chatRef.set({
        'users': [tutorId, learnerId],
        'createdAt': FieldValue.serverTimestamp(),
        if (bookingId != null) 'latestBookingId': bookingId,
      });
    } else if (bookingId != null) {
      await chatRef.set(
        {
          'latestBookingId': bookingId,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }
    return chatId;
  }

  Future<String> createOrGetChat(
    String tutorId,
    String learnerId, {
    String? bookingId,
  }) async {
    return getOrCreateChatId(tutorId, learnerId, bookingId: bookingId);
  }

  Stream<List<MessageModel>> getMessages(String chatId) {
    return _chats
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromJson({
                  'id': doc.id,
                  ...doc.data(),
                }))
            .toList());
  }

  Future<void> sendMessage(
    String chatId,
    String senderId,
    String text, {
    String? bookingId,
  }) async {
    try {
      final chatRef = _chats.doc(chatId);
      final timestamp = FieldValue.serverTimestamp();

      await chatRef.collection('messages').add({
        'senderId': senderId,
        'text': text,
        'timestamp': timestamp,
        if (bookingId != null) 'bookingId': bookingId,
      });
      await chatRef.set(
        {
          'lastMessage': text,
          'lastSenderId': senderId,
          'updatedAt': timestamp,
          if (bookingId != null) 'latestBookingId': bookingId,
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      rethrow;
    }
  }
}
