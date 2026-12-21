// P-2.1 - Kullanıcı profil modeli

class UserProfile {
  final String id;
  final int roleId;
  final String fullName;
  final String phone;
  final String city;
  final String? avatarUrl;
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    required this.roleId,
    required this.fullName,
    required this.phone,
    required this.city,
    this.avatarUrl,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      roleId: json['role_id'] as int,
      fullName: json['full_name'] as String,
      phone: json['phone'] as String,
      city: json['city'] as String,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role_id': roleId,
      'full_name': fullName,
      'phone': phone,
      'city': city,
      'avatar_url': avatarUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
