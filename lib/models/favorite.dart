// P-2.3 - Favori modeli

class Favorite {
  final String id;
  final String userId;
  final String animalId;
  final DateTime createdAt;

  const Favorite({
    required this.id,
    required this.userId,
    required this.animalId,
    required this.createdAt,
  });

  factory Favorite.fromJson(Map<String, dynamic> json) {
    return Favorite(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      animalId: json['animal_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'animal_id': animalId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
