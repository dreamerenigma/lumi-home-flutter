import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lumi_home/features/journals/models/journal_comment_model.dart';
import 'package:lumi_home/features/journals/models/journal_mention_model.dart';

class JournalFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _commentsRef(String journalId) {
    return _firestore.collection('journals').doc(journalId).collection('comments');
  }

  Stream<List<JournalCommentModel>> getComments(String journalId) {
    return _commentsRef(journalId).orderBy('createdAt', descending: false).snapshots().map((snapshot) => snapshot.docs.map(JournalCommentModel.fromFirestore).toList());
  }

  Future<Map<String, dynamic>> createJournal({
    required String title,
    required String plant,
    required String description,
    required List<Map<String, dynamic>> plantEntries,
    required Map<String, dynamic> selectedItems,
    required int roomType,
    required int? wateringType,
    required String? manufacturer,
    bool isManufacturerVerified = false,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Необходимо авторизоваться');
    }

    final journalRef = _firestore.collection('journals').doc();
    final userRef = _firestore.collection('users').doc(user.uid);

    final journalData = <String, dynamic>{
      'title': title.trim(),
      'plant': plant,
      'description': description,
      'image': null,
      'authorId': user.uid,
      'authorName': user.displayName ?? 'Пользователь',
      'authorAvatar': user.photoURL,
      'isPublic': false,
      'isCompleted': false,
      'plantEntries': plantEntries,
      'selectedItems': selectedItems,
      'roomType': roomType,
      'wateringType': wateringType,
      'manufacturer': manufacturer,
      'isManufacturerVerified': isManufacturerVerified,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final batch = _firestore.batch();

    batch.set(journalRef, journalData);
    batch.set(userRef, {'diariesCount': FieldValue.increment(1), 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));

    await batch.commit();

    final snapshot = await journalRef.get();

    return {...snapshot.data()!, 'id': journalRef.id};
  }

  Future<void> deleteJournal(String journalId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Необходимо авторизоваться');
    }

    final journalRef = _firestore.collection('journals').doc(journalId);
    final userRef = _firestore.collection('users').doc(user.uid);
    final journalSnapshot = await journalRef.get();

    if (!journalSnapshot.exists) {
      throw Exception('Дневник не найден');
    }

    if (journalSnapshot.data()?['authorId'] != user.uid) {
      throw Exception('Нельзя удалить чужой дневник');
    }

    final commentsSnapshot = await _commentsRef(journalId).get();

    for (var i = 0; i < commentsSnapshot.docs.length; i += 500) {
      final batch = _firestore.batch();
      final end = (i + 500 < commentsSnapshot.docs.length) ? i + 500 : commentsSnapshot.docs.length;

      for (final comment in commentsSnapshot.docs.sublist(i, end)) {
        batch.delete(comment.reference);
      }

      await batch.commit();
    }

    await _firestore.runTransaction((transaction) async {
      final currentJournal = await transaction.get(journalRef);
      final userSnapshot = await transaction.get(userRef);

      if (!currentJournal.exists) {
        throw Exception('Дневник уже удалён');
      }

      if (currentJournal.data()?['authorId'] != user.uid) {
        throw Exception('Нельзя удалить чужой дневник');
      }

      final userData = userSnapshot.data() ?? {};
      final diariesCount = (userData['diariesCount'] as num?)?.toInt() ?? 0;
      final completedJournalsCount = (userData['completedJournalsCount'] as num?)?.toInt() ?? 0;
      final isCompleted = currentJournal.data()?['isCompleted'] == true;

      transaction.delete(journalRef);

      transaction.set(
        userRef,
        {
          'diariesCount': diariesCount > 0 ? diariesCount - 1 : 0,
          if (isCompleted)
            'completedJournalsCount': completedJournalsCount > 0 ? completedJournalsCount - 1 : 0,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });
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
