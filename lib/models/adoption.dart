// P-2.3 - Sahiplendirme modeli

class Adoption {
  final String id;
  final String applicationId;
  final String animalId;
  final DateTime adoptionDate;

  const Adoption({
    required this.id,
    required this.applicationId,
    required this.animalId,
    required this.adoptionDate,
  });

  factory Adoption.fromJson(Map<String, dynamic> json) {
    return Adoption(
      id: json['id'] as String,
      applicationId: json['application_id'] as String,
      animalId: json['animal_id'] as String,
      adoptionDate: DateTime.parse(json['adoption_date'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'application_id': applicationId,
      'animal_id': animalId,
      'adoption_date': adoptionDate.toIso8601String().split('T').first,
    };
  }
}
