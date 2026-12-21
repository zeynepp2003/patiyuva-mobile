// P-2.2 - Hayvan modeli

class Animal {
  final String id;
  final String shelterId;
  final int animalTypeId;
  final int? breedId;
  final String name;
  final DateTime? birthDate;
  final String gender;
  final String? description;
  final String status;
  final DateTime createdAt;

  const Animal({
    required this.id,
    required this.shelterId,
    required this.animalTypeId,
    this.breedId,
    required this.name,
    this.birthDate,
    required this.gender,
    this.description,
    required this.status,
    required this.createdAt,
  });

  factory Animal.fromJson(Map<String, dynamic> json) {
    return Animal(
      id: json['id'] as String,
      shelterId: json['shelter_id'] as String,
      animalTypeId: json['animal_type_id'] as int,
      breedId: json['breed_id'] as int?,
      name: json['name'] as String,
      birthDate: json['birth_date'] == null
          ? null
          : DateTime.parse(json['birth_date'] as String),
      gender: json['gender'] as String,
      description: json['description'] as String?,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shelter_id': shelterId,
      'animal_type_id': animalTypeId,
      'breed_id': breedId,
      'name': name,
      'birth_date': birthDate?.toIso8601String().split('T').first,
      'gender': gender,
      'description': description,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
