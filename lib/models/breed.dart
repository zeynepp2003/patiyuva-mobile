// P-2.2 - Hayvan ırkı modeli

class Breed {
  final int id;
  final int animalTypeId;
  final String name;

  const Breed({
    required this.id,
    required this.animalTypeId,
    required this.name,
  });

  factory Breed.fromJson(Map<String, dynamic> json) {
    return Breed(
      id: json['id'] as int,
      animalTypeId: json['animal_type_id'] as int,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'animal_type_id': animalTypeId, 'name': name};
  }
}
