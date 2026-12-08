import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lumi_home/features/journals/models/journal_mention_model.dart';

class JournalCommentModel {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String? authorStatus;
  final String text;
  final DateTime createdAt;
  final String? parentCommentId;
  final String? replyToCommentId;
  final String? replyToUserId;
  final String? replyToUserName;
  final List<JournalMentionModel> mentions;
  final int likesCount;

  const JournalCommentModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    this.authorStatus,
    required this.text,
    required this.createdAt,
    this.parentCommentId,
    this.replyToCommentId,
    this.replyToUserId,
    this.replyToUserName,
    this.mentions = const [],
    this.likesCount = 0,
  });

  factory JournalCommentModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? {};

    return JournalCommentModel(
      id: snapshot.id,
      authorId: data['authorId']?.toString() ?? '',
      authorName: data['authorName']?.toString() ?? 'Пользователь',
      authorAvatar: data['authorAvatar']?.toString(),
      authorStatus: data['authorStatus']?.toString(),
      text: data['text']?.toString() ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      parentCommentId: data['parentCommentId']?.toString(),
      replyToCommentId: data['replyToCommentId']?.toString(),
      replyToUserId: data['replyToUserId']?.toString(),
      replyToUserName: data['replyToUserName']?.toString(),
      mentions: (data['mentions'] as List<dynamic>? ?? []).map((item) => JournalMentionModel.fromMap(Map<String, dynamic>.from(item as Map))).toList(),
      likesCount: (data['likesCount'] as num?)?.toInt() ?? 0,
    );
  }
}
