import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lumi_home/features/personalization/models/question_model.dart';

class QuestionFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _questionsRef => _firestore.collection('questions');

  Stream<List<QuestionModel>> getUserQuestions(String userId) {
    return _questionsRef
      .where('authorId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(QuestionModel.fromFirestore).toList(),
    );
  }
}
