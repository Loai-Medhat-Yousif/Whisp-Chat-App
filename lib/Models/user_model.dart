class UserProfileModel {
  final String id;
  final String username;
  final String? email;
  final String? avatarUrl;
  final DateTime? updatedAt;

  UserProfileModel({
    required this.id,
    required this.username,
    this.email,
    this.avatarUrl,
    this.updatedAt,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'],
      avatarUrl: json['avatar_url'],
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'avatar_url': avatarUrl,
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  UserProfileModel copyWith({String? username, String? avatarUrl}) {
    return UserProfileModel(
      id: id,
      username: username ?? this.username,
      email: email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      updatedAt: DateTime.now(),
    );
  }
}
