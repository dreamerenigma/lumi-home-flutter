import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lumi_home/features/chats/models/chat_message_model.dart';

class ChatFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get currentUserId {
    final userId = _auth.currentUser?.uid;

    if (userId == null) {
      throw Exception('Необходимо авторизоваться');
    }

    return userId;
  }

  String getChatId(String firstUserId, String secondUserId) {
    final participants = [firstUserId, secondUserId]..sort();
    return '${participants[0]}_${participants[1]}';
  }

  DocumentReference<Map<String, dynamic>> _chatRef(String chatId) {
    return _firestore.collection('chats').doc(chatId);
  }

  /// --- Создаёт диалог, если его ещё нет.
  Future<String> createOrGetChat(String otherUserId) async {
    final userId = currentUserId;

    if (userId == otherUserId) {
      throw Exception('Нельзя создать чат с самим собой');
    }

    final chatId = getChatId(userId, otherUserId);
    final chatRef = _chatRef(chatId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(chatRef);

      if (!snapshot.exists) {
        transaction.set(chatRef, {
          'participants': [userId, otherUserId],
          'lastMessage': '',
          'lastMessageAt': FieldValue.serverTimestamp(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });

    return chatId;
  }

  /// --- Получает сообщения диалога в реальном времени.
  Stream<List<ChatMessageModel>> getMessages(String chatId) {
    return _chatRef(chatId)
      .collection('messages')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(ChatMessageModel.fromFirestore).toList(),
    );
  }

  /// --- Отправляет текстовое сообщение.
  Future<void> sendMessage({required String chatId, required String text}) async {
    final messageText = text.trim();

    if (messageText.isEmpty) return;

    final userId = currentUserId;
    final chatRef = _chatRef(chatId);
    final messageRef = chatRef.collection('messages').doc();

    await _firestore.runTransaction((transaction) async {
      final chatSnapshot = await transaction.get(chatRef);

      if (!chatSnapshot.exists) {
        throw Exception('Чат не найден');
      }

      final participants = List<String>.from(chatSnapshot.data()?['participants'] ?? []);

      if (!participants.contains(userId)) {
        throw Exception('Нет доступа к этому чату');
      }

      transaction.set(messageRef, {
        'senderId': userId,
        'text': messageText,
        'createdAt': FieldValue.serverTimestamp(),
      });

      transaction.update(chatRef, {
        'lastMessage': messageText,
        'lastMessageAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
