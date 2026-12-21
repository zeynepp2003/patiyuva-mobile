// P-2.2 - Hayvan bakım ihtiyaçları modeli

class AnimalNeed {
  final String id;
  final String animalId;
  final bool apartmentFriendly;
  final bool needsGarden;
  final bool childFriendly;
  final bool petFriendly;
  final int requiredDailyMinutes;
  final bool requiresExperience;

  const AnimalNeed({
    required this.id,
    required this.animalId,
    required this.apartmentFriendly,
    required this.needsGarden,
    required this.childFriendly,
    required this.petFriendly,
    required this.requiredDailyMinutes,
    required this.requiresExperience,
  });

  factory AnimalNeed.fromJson(Map<String, dynamic> json) {
    return AnimalNeed(
      id: json['id'] as String,
      animalId: json['animal_id'] as String,
      apartmentFriendly: json['apartment_friendly'] as bool,
      needsGarden: json['needs_garden'] as bool,
      childFriendly: json['child_friendly'] as bool,
      petFriendly: json['pet_friendly'] as bool,
      requiredDailyMinutes: json['required_daily_minutes'] as int,
      requiresExperience: json['requires_experience'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'animal_id': animalId,
      'apartment_friendly': apartmentFriendly,
      'needs_garden': needsGarden,
      'child_friendly': childFriendly,
      'pet_friendly': petFriendly,
      'required_daily_minutes': requiredDailyMinutes,
      'requires_experience': requiresExperience,
    };
  }
}
