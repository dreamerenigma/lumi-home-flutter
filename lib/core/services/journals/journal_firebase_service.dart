import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lumi_home/features/journals/models/journal_comment_model.dart';
import 'package:lumi_home/features/journals/models/journal_mention_model.dart';

class JournalFirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _commentsRef(String journalId) {
    return _firestore.collection('journals').doc(journalId).collection('comments');
  }

  Stream<List<JournalCommentModel>> getComments(String journalId) {
    return _commentsRef(journalId).orderBy('createdAt', descending: false).snapshots().map((snapshot) => snapshot.docs.map(JournalCommentModel.fromFirestore).toList());
  }

  Future<void> addComment({
    required String journalId,
    required String text,
    String? parentCommentId,
    String? replyToCommentId,
    String? replyToUserId,
    String? replyToUserName,
    List<JournalMentionModel> mentions = const [],
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Необходимо авторизоваться');
    }

    final trimmedText = text.trim();

    if (trimmedText.isEmpty) return;

    await _commentsRef(journalId).add({
      'authorId': user.uid,
      'authorName': user.displayName ?? 'Пользователь',
      'authorAvatar': user.photoURL,
      'text': trimmedText,
      'createdAt': FieldValue.serverTimestamp(),
      'parentCommentId': parentCommentId,
      'replyToCommentId': replyToCommentId,
      'replyToUserId': replyToUserId,
      'replyToUserName': replyToUserName,
      'mentions': mentions.map((mention) => mention.toMap()).toList(),
      'likesCount': 0,
    });
  }

  Future<void> deleteComment({required String journalId, required String commentId}) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Необходимо авторизоваться');
    }

    final commentRef = _commentsRef(journalId).doc(commentId);
    final comment = await commentRef.get();

    if (!comment.exists) return;

    if (comment.data()?['authorId'] != user.uid) {
      throw Exception('Нельзя удалить чужой комментарий');
    }

    await commentRef.delete();
  }
}
