// P-2.2 - Hayvan türü modeli

class AnimalType {
  final int id;
  final String name;

  const AnimalType({required this.id, required this.name});

  factory AnimalType.fromJson(Map<String, dynamic> json) {
    return AnimalType(id: json['id'] as int, name: json['name'] as String);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}
