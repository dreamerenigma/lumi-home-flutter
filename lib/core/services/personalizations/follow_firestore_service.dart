import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FollowFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _followsRef => _firestore.collection('follows');

  String? get _currentUserId => _auth.currentUser?.uid;
  String _followId(String followerId, String followingId) => '${followerId}_$followingId';

  /// --- Проверяет, подписан ли текущий пользователь на указанный профиль.
  Stream<bool> isFollowing(String userId) {
    final currentUserId = _currentUserId;

    if (currentUserId == null || currentUserId == userId) {
      return Stream<bool>.value(false);
    }

    return _followsRef.doc(_followId(currentUserId, userId)).snapshots().map((snapshot) => snapshot.exists);
  }

  /// --- Подписаться на пользователя.
  Future<void> followUser(String userId) async {
    final currentUserId = _currentUserId;

    if (currentUserId == null) {
      throw Exception('Необходимо авторизоваться');
    }

    if (currentUserId == userId) {
      throw Exception('Нельзя подписаться на самого себя');
    }

    final followRef = _followsRef.doc(_followId(currentUserId, userId));

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(followRef);

      if (snapshot.exists) return;

      transaction.set(followRef, {
        'followerId': currentUserId,
        'followingId': userId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// --- Отписаться от пользователя.
  Future<void> unfollowUser(String userId) async {
    final currentUserId = _currentUserId;

    if (currentUserId == null) {
      throw Exception('Необходимо авторизоваться');
    }

    if (currentUserId == userId) return;

    final followRef = _followsRef.doc(_followId(currentUserId, userId));

    await followRef.delete();
  }

  /// --- Количество подписчиков пользователя.
  Stream<int> getFollowersCount(String userId) {
    return _followsRef.where('followingId', isEqualTo: userId).snapshots().map((snapshot) => snapshot.docs.length);
  }

  /// -- Количество подписок пользователя.
  Stream<int> getFollowingCount(String userId) {
    return _followsRef.where('followerId', isEqualTo: userId).snapshots().map((snapshot) => snapshot.docs.length);
  }
}
