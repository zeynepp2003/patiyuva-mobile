// P-2.3 - Kullanıcı uyumluluk profili modeli

class CompatibilityProfile {
  final String id;
  final String userId;
  final String housingType;
  final bool hasGarden;
  final bool hasChildren;
  final bool hasOtherPets;
  final int dailyAvailableMinutes;
  final bool hasExperience;
  final DateTime updatedAt;

  const CompatibilityProfile({
    required this.id,
    required this.userId,
    required this.housingType,
    required this.hasGarden,
    required this.hasChildren,
    required this.hasOtherPets,
    required this.dailyAvailableMinutes,
    required this.hasExperience,
    required this.updatedAt,
  });

  factory CompatibilityProfile.fromJson(Map<String, dynamic> json) {
    return CompatibilityProfile(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      housingType: json['housing_type'] as String,
      hasGarden: json['has_garden'] as bool,
      hasChildren: json['has_children'] as bool,
      hasOtherPets: json['has_other_pets'] as bool,
      dailyAvailableMinutes: json['daily_available_minutes'] as int,
      hasExperience: json['has_experience'] as bool,
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'housing_type': housingType,
      'has_garden': hasGarden,
      'has_children': hasChildren,
      'has_other_pets': hasOtherPets,
      'daily_available_minutes': dailyAvailableMinutes,
      'has_experience': hasExperience,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
