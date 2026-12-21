// P-2.1 - Barınak üyelik modeli

class ShelterMember {
  final String id;
  final String shelterId;
  final String userId;
  final DateTime joinedAt;

  const ShelterMember({
    required this.id,
    required this.shelterId,
    required this.userId,
    required this.joinedAt,
  });

  factory ShelterMember.fromJson(Map<String, dynamic> json) {
    return ShelterMember(
      id: json['id'] as String,
      shelterId: json['shelter_id'] as String,
      userId: json['user_id'] as String,
      joinedAt: DateTime.parse(json['joined_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shelter_id': shelterId,
      'user_id': userId,
      'joined_at': joinedAt.toIso8601String(),
    };
  }
}
