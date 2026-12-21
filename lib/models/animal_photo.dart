// P-2.2 - Hayvan fotoğrafı modeli

class AnimalPhoto {
  final String id;
  final String animalId;
  final String photoPath;
  final bool isPrimary;

  const AnimalPhoto({
    required this.id,
    required this.animalId,
    required this.photoPath,
    required this.isPrimary,
  });

  factory AnimalPhoto.fromJson(Map<String, dynamic> json) {
    return AnimalPhoto(
      id: json['id'] as String,
      animalId: json['animal_id'] as String,
      photoPath: json['photo_path'] as String,
      isPrimary: json['is_primary'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'animal_id': animalId,
      'photo_path': photoPath,
      'is_primary': isPrimary,
    };
  }
}
