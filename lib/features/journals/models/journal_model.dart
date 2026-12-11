import 'package:cloud_firestore/cloud_firestore.dart';

class JournalModel {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final String title;
  final String plant;
  final String image;
  final String description;
  final String? manufacturer;
  final bool isPublic;
  final bool isManufacturerVerified;
  final int entriesCount;
  final int likesCount;
  final int commentsCount;
  final DateTime createdAt;

  const JournalModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    required this.title,
    required this.plant,
    required this.image,
    required this.description,
    this.manufacturer,
    required this.createdAt,
    this.isPublic = true,
    this.isManufacturerVerified = false,
    this.entriesCount = 0,
    this.likesCount = 0,
    this.commentsCount = 0,
  });

  factory JournalModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? {};

    return JournalModel(
      id: snapshot.id,
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? 'Пользователь',
      authorAvatar: data['authorAvatar'],
      title: data['title'] ?? '',
      plant: data['plant'] ?? '',
      image: data['image'] ?? '',
      description: data['description'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isPublic: data['isPublic'] ?? true,
      isManufacturerVerified: data['isManufacturerVerified'] as bool? ?? false,
      entriesCount: (data['entriesCount'] as num?)?.toInt() ?? 0,
      likesCount: (data['likesCount'] as num?)?.toInt() ?? 0,
      commentsCount: (data['commentsCount'] as num?)?.toInt() ?? 0,
      manufacturer: data['manufacturer']?.toString(),
    );
  }
}
