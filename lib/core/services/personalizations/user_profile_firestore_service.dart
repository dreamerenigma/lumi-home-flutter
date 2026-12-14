import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lumi_home/features/personalization/models/user_profile_model.dart';

class UserProfileFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef  => _firestore.collection('users');

  Stream<UserProfileModel?> getProfile(String userId) {
    return _usersRef.doc(userId).snapshots().map((document) {
      if (!document.exists) return null;

      return UserProfileModel.fromFirestore(document);
    });
  }

  Stream<int> getDiariesCount(String userId) {
    return _firestore.collection('journals').where('authorId', isEqualTo: userId).where('isPublic', isEqualTo: true).snapshots().map((snapshot) => snapshot.docs.length);
  }

  Stream<UserProfileModel?> getPublicProfile(String userId) {
    return FirebaseFirestore.instance.collection('publicProfiles').doc(userId).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }

      return UserProfileModel.fromMap(snapshot.data()!, id: snapshot.id);
    });
  }

  Future<void> syncPublicProfile(UserProfileModel profile) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Пользователь не авторизован');
    }

    await FirebaseFirestore.instance.collection('publicProfiles').doc(user.uid).set({
      'uid': user.uid,
      'authorName': profile.authorName,
      'authorAvatar': profile.authorAvatar,
      'gender': profile.gender?.name,
      'bio': profile.bio,
      'updatedAt': FieldValue.serverTimestamp(),
      'reputation': profile.reputation,
      'completedJournalsCount': profile.completedJournalsCount,
      'followersCount': profile.followersCount,
      'followingCount': profile.followingCount,
      'diariesCount': profile.diariesCount,
      'likesReceived': profile.likesReceived,
      'socialLinks': profile.socialLinks,
      'createdAt': profile.createdAt,
    }, SetOptions(merge: true));
  }

  Future<void> migrateCurrentUserToPublicProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Пользователь не авторизован');
    }

    final document = await _usersRef.doc(user.uid).get();

    if (!document.exists || document.data() == null) {
      throw Exception('Профиль пользователя не найден');
    }

    final profile = UserProfileModel.fromFirestore(document);

    await syncPublicProfile(profile);
  }

  Future<void> saveProfile(UserProfileModel profile) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Пользователь не авторизован');
    }

    if (user.uid != profile.id) {
      throw Exception('UID пользователя не совпадает');
    }

    final batch = _firestore.batch();
    final userRef = _usersRef.doc(user.uid);
    final publicRef = _firestore.collection('publicProfiles').doc(user.uid);

    final profileData = {
      'name': profile.authorName,
      'authorName': profile.authorName,
      'profilePicture': profile.authorAvatar,
      'authorAvatar': profile.authorAvatar,
      'gender': profile.gender?.name,
      'bio': profile.bio,
      'socialLinks': profile.socialLinks,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    batch.set(userRef, profileData, SetOptions(merge: true));

    batch.set(publicRef, {...profileData, 'uid': user.uid}, SetOptions(merge: true));

    await batch.commit();
  }
}
