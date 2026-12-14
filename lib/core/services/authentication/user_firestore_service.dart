import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lumi_home/core/enum/user_gender_type.dart';
import 'package:lumi_home/features/personalization/models/user_model.dart';
import 'package:lumi_home/features/personalization/models/user_profile_model.dart';

class UserFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> syncUser(UserModel user, {UserGenderType? gender}) async {
    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser == null) {
      throw Exception('Пользователь не авторизован в Firebase');
    }

    if (firebaseUser.uid != user.id) {
      throw Exception('UID пользователя не совпадает');
    }

    final userRef = _firestore.collection('users').doc(user.id);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(userRef);

      final data = <String, dynamic>{
        'uid': user.id,
        'email': user.email,
        'name': user.name,
        'gender': gender?.name,
        'profilePicture': user.profilePicture,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (!snapshot.exists) {
        data['createdAt'] = FieldValue.serverTimestamp();
      }

      transaction.set(userRef, data, SetOptions(merge: true));
    });
  }

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final snapshot = await _firestore.collection('users').doc(uid).get();

    return snapshot.data();
  }
}
