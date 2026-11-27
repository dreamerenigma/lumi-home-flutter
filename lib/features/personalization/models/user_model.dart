class UserModel {
  final String id;
  final String name;
  final String email;
  final String profilePicture;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.profilePicture,
  });

  static UserModel empty() => UserModel(
    id: '',
    name: '',
    email: '',
    profilePicture: '',
  );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'profilePicture': profilePicture,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      email: map['email'],
      name: map['name'],
      profilePicture: map['profilePicture'],
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      profilePicture: json['profilePicture'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'profilePicture': profilePicture,
  };
}
