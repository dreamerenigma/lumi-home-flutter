import 'package:lumi_home/core/enum/user_gender_type.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String profilePicture;
  final UserGenderType? gender;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.profilePicture,
    this.gender,
  });

  static UserModel empty() => UserModel(id: '', name: '', email: '', profilePicture: '', gender: null);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'profilePicture': profilePicture,
      'gender': gender?.name,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      profilePicture: map['profilePicture']?.toString() ?? '',
      gender: _parseGender(map['gender']),
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? json['uid']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      profilePicture: json['profilePicture']?.toString() ?? '',
      gender: _parseGender(json['gender']),
    );
  }

  static UserGenderType? _parseGender(dynamic value) {
    if (value == null) return null;

    for (final gender in UserGenderType.values) {
      if (gender.name == value.toString()) {
        return gender;
      }
    }

    return null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'profilePicture': profilePicture,
    'gender': gender?.name,
  };
}
