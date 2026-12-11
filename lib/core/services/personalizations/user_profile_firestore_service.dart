import 'package:cloud_firestore/cloud_firestore.dart';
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
    return _firestore.collection('journals').where('authorId', isEqualTo: userId).snapshots().map((snapshot) => snapshot.docs.length);
  }
}
