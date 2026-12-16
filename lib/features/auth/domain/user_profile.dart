final class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.displayName,
    required this.avatarUrl,
  });

  final String id;
  final String email;
  final String displayName;
  final String? avatarUrl;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] is String ? json['id'] as String : '',
      email: json['email'] is String ? json['email'] as String : '',
      displayName: json['display_name'] is String
          ? json['display_name'] as String
          : '',
      avatarUrl: json['avatar_url'] is String
          ? json['avatar_url'] as String
          : null,
    );
  }
}
