import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileModel {
  final String id;
  final String authorName;
  final String? authorAvatar;
  final String bio;
  final int reputation;
  final int completedJournalsCount;
  final int followersCount;
  final int followingCount;
  final int diariesCount;
  final int likesReceived;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, String> socialLinks;

  const UserProfileModel({
    required this.id,
    required this.authorName,
    this.authorAvatar,
    this.bio = '',
    this.reputation = 0,
    this.completedJournalsCount = 0,
    this.followersCount = 0,
    this.followingCount = 0,
    this.diariesCount = 0,
    this.likesReceived = 0,
    this.createdAt,
    this.updatedAt,
    this.socialLinks = const {},
  });

  factory UserProfileModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data() ?? {};

    return UserProfileModel(
      id: document.id,
      authorName: data['authorName']?.toString() ?? data['name']?.toString() ?? 'Пользователь',
      authorAvatar: data['authorAvatar']?.toString() ?? data['profilePicture']?.toString(),
      bio: data['bio']?.toString() ?? '',
      reputation: (data['reputation'] as num?)?.toInt() ?? 0,
      completedJournalsCount: (data['completedJournalsCount'] as num?)?.toInt() ?? 0,
      followersCount: (data['followersCount'] as num?)?.toInt() ?? 0,
      followingCount: (data['followingCount'] as num?)?.toInt() ?? 0,
      diariesCount: (data['diariesCount'] as num?)?.toInt() ?? 0,
      likesReceived: (data['likesReceived'] as num?)?.toInt() ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      socialLinks: Map<String, String>.from(data['socialLinks'] ?? {}),
    );
  }
}
