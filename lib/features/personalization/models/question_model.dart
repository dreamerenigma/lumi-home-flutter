import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lumi_home/core/enum/question_status_type.dart';

class QuestionModel {
  final String id;
  final String authorId;
  final String journalId;
  final String journalAuthorId;
  final String title;
  final String text;
  final int weekNumber;
  final List<String> tags;
  final QuestionStatusType status;
  final int likesCount;
  final int commentsCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? resolvedAt;

  const QuestionModel({
    required this.id,
    required this.authorId,
    required this.journalId,
    required this.journalAuthorId,
    required this.title,
    required this.text,
    required this.weekNumber,
    required this.tags,
    required this.status,
    required this.likesCount,
    required this.commentsCount,
    this.createdAt,
    this.updatedAt,
    this.resolvedAt,
  });

  factory QuestionModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data() ?? {};

    return QuestionModel(
      id: document.id,
      authorId: data['authorId']?.toString() ?? '',
      journalId: data['journalId']?.toString() ?? '',
      journalAuthorId: data['journalAuthorId']?.toString() ?? '',
      title: data['title']?.toString() ?? '',
      text: data['text']?.toString() ?? '',
      weekNumber: (data['weekNumber'] as num?)?.toInt() ?? 0,
      tags: (data['tags'] as List<dynamic>?)?.map((tag) => tag.toString()).toList() ?? [],
      status: data['status'] == 'resolved' ? QuestionStatusType.resolved : QuestionStatusType.open,
      likesCount: (data['likesCount'] as num?)?.toInt() ?? 0,
      commentsCount: (data['commentsCount'] as num?)?.toInt() ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      resolvedAt: (data['resolvedAt'] as Timestamp?)?.toDate(),
    );
  }
}
