import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lumi_home/features/journals/models/journal_comment_model.dart';
import 'package:lumi_home/features/journals/models/journal_mention_model.dart';

class JournalFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const Map<String, int> reactionScores = {'💚': 1, '👏': 1, '🌱': 1, '😂': 0};

  CollectionReference<Map<String, dynamic>> _commentsRef(String journalId) {
    return _firestore.collection('journals').doc(journalId).collection('comments');
  }

  CollectionReference<Map<String, dynamic>> _likesRef(String journalId) {
    return _firestore.collection('journals').doc(journalId).collection('likes');
  }

  CollectionReference<Map<String, dynamic>> _bookmarksRef(String userId) {
    return _firestore.collection('users').doc(userId).collection('bookmarks');
  }

  CollectionReference<Map<String, dynamic>> _commentReactionsRef(String journalId, String commentId) {
    return _firestore.collection('journals').doc(journalId).collection('comments').doc(commentId).collection('reactions');
  }

  String get _currentUserId {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      throw Exception('Необходимо авторизоваться');
    }
    return userId;
  }

  Stream<bool> isLiked(String journalId) {
    final userId = _auth.currentUser?.uid;

    if (userId == null) {
      return Stream<bool>.value(false);
    }

    return _likesRef(journalId).doc(userId).snapshots().map((snapshot) => snapshot.exists);
  }

  /// --- Реальное количество лайков.
  Stream<int> getLikesCount(String journalId) {
    return _likesRef(journalId).snapshots().map((snapshot) => snapshot.docs.length);
  }

  /// --- Проверяет, добавлен ли дневник в закладки.
  Stream<bool> isBookmarked(String journalId) {
    final userId = _auth.currentUser?.uid;

    if (userId == null) {
      return Stream<bool>.value(false);
    }

    return _bookmarksRef(userId).doc(journalId).snapshots().map((snapshot) => snapshot.exists);
  }

  Stream<List<JournalCommentModel>> getComments(String journalId) {
    return _commentsRef(journalId).orderBy('createdAt', descending: false).snapshots().map((snapshot) => snapshot.docs.map(JournalCommentModel.fromFirestore).toList());
  }

  Stream<int> getCommentsCount(String journalId) {
    return _commentsRef(journalId).snapshots().map((snapshot) => snapshot.docs.length);
  }

  /// --- Получить реакцию текущего пользователя.
  Stream<String?> getUserCommentReaction(String journalId, String commentId) {
    final userId = _auth.currentUser?.uid;

    if (userId == null) {
      return Stream.value(null);
    }

    return _commentReactionsRef(journalId, commentId).doc(userId).snapshots().map((snapshot) => snapshot.data()?['emoji'] as String?);
  }

  /// --- Получить количество каждой реакции.
  Stream<Map<String, int>> getCommentReactions(String journalId, String commentId) {
    return _commentReactionsRef(journalId, commentId).snapshots().map((snapshot) {
      final counts = {
        for (final emoji in reactionScores.keys) emoji: 0,
      };

      for (final document in snapshot.docs) {
        final emoji = document.data()['emoji'];

        if (counts.containsKey(emoji)) {
          counts[emoji] = counts[emoji]! + 1;
        }
      }

      return counts;
    });
  }

  /// --- .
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
    bool isPublic = true,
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
      'isPublic': isPublic,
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

  /// --- .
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

  /// --- .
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

  /// --- .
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

  /// --- Поставить или убрать лайк.
  Future<void> toggleLike(String journalId) async {
    final userId = _currentUserId;
    final likeRef = _likesRef(journalId).doc(userId);
    final journalRef = _firestore.collection('journals').doc(journalId);

    await _firestore.runTransaction((transaction) async {
      final journalSnapshot = await transaction.get(journalRef);
      final likeSnapshot = await transaction.get(likeRef);

      if (!journalSnapshot.exists) {
        throw Exception('Дневник не найден');
      }

      if (likeSnapshot.exists) {
        transaction.delete(likeRef);
      } else {
        transaction.set(likeRef, {
          'userId': userId,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  /// --- Добавить или удалить закладку.
  Future<void> toggleBookmark(String journalId) async {
    final userId = _currentUserId;
    final bookmarkRef = _bookmarksRef(userId).doc(journalId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(bookmarkRef);

      if (snapshot.exists) {
        transaction.delete(bookmarkRef);
      } else {
        transaction.set(bookmarkRef, {
          'journalId': journalId,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  /// --- Добавить, изменить или удалить реакцию.
  Future<void> toggleCommentReaction({required String journalId, required String commentId, required String emoji}) async {
    final userId = _auth.currentUser?.uid;

    if (userId == null) {
      throw Exception('Необходимо авторизоваться');
    }

    if (!reactionScores.containsKey(emoji)) {
      throw Exception('Недопустимая реакция');
    }

    final reactionRef = _commentReactionsRef(journalId, commentId).doc(userId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reactionRef);

      if (snapshot.exists) {
        final currentEmoji = snapshot.data()?['emoji'];

        if (currentEmoji == emoji) {
          transaction.delete(reactionRef);
          return;
        }

        transaction.update(reactionRef, {'emoji': emoji});

        return;
      }

      transaction.set(reactionRef, {'emoji': emoji, 'createdAt': FieldValue.serverTimestamp()});
    });
  }
}
