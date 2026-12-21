// P-2.4 - Aşı çeşidi modeli

class Vaccine {
  final int id;
  final String name;
  final String? description;

  const Vaccine({required this.id, required this.name, this.description});

  factory Vaccine.fromJson(Map<String, dynamic> json) {
    return Vaccine(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'description': description};
  }
}
