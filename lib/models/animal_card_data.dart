// P-6.1 - Hayvan kartı veri sınıfı

import 'animal.dart';

class AnimalCardData {
  final Animal animal;
  final String typeName;
  final String shelterCity;
  final String? primaryPhotoPath;

  const AnimalCardData({
    required this.animal,
    required this.typeName,
    required this.shelterCity,
    this.primaryPhotoPath,
  });

  factory AnimalCardData.fromJson(Map<String, dynamic> json) {
    final type = json['animal_types'] as Map<String, dynamic>;
    final shelter = json['shelters'] as Map<String, dynamic>;

    final photos = (json['animal_photos'] as List).where(
      (photo) => photo['is_primary'] == true,
    );

    return AnimalCardData(
      animal: Animal.fromJson(json),
      typeName: type['name'] as String,
      shelterCity: shelter['city'] as String,
      primaryPhotoPath: photos.isEmpty
          ? null
          : photos.first['photo_path'] as String,
    );
  }
}
