import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lumi_home/core/enum/user_gender_type.dart';

class UserProfileModel {
  final String id;
  final String authorName;
  final String? authorAvatar;
  final UserGenderType? gender;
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
    this.gender,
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

  static UserGenderType? _parseGender(dynamic value) {
    if (value == null) return null;

    for (final gender in UserGenderType.values) {
      if (gender.name == value.toString()) {
        return gender;
      }
    }

    return null;
  }

  factory UserProfileModel.fromMap(Map<String, dynamic> data, {required String id}) {
    return UserProfileModel(
      id: id,
      authorName: data['authorName']?.toString() ?? data['name']?.toString() ?? 'Пользователь',
      authorAvatar: data['authorAvatar']?.toString() ?? data['profilePicture']?.toString(),
      gender: _parseGender(data['gender']),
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

  factory UserProfileModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> document,) {
    return UserProfileModel.fromMap(document.data() ?? {}, id: document.id);
  }
}
