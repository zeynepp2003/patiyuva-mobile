// P-2.4 - Sağlık kaydı modeli

class HealthRecord {
  final String id;
  final String animalId;
  final String veterinarianId;
  final String diagnosis;
  final String? treatment;
  final String? notes;
  final DateTime examinationDate;

  const HealthRecord({
    required this.id,
    required this.animalId,
    required this.veterinarianId,
    required this.diagnosis,
    this.treatment,
    this.notes,
    required this.examinationDate,
  });

  factory HealthRecord.fromJson(Map<String, dynamic> json) {
    return HealthRecord(
      id: json['id'] as String,
      animalId: json['animal_id'] as String,
      veterinarianId: json['veterinarian_id'] as String,
      diagnosis: json['diagnosis'] as String,
      treatment: json['treatment'] as String?,
      notes: json['notes'] as String?,
      examinationDate: DateTime.parse(json['examination_date'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'animal_id': animalId,
      'veterinarian_id': veterinarianId,
      'diagnosis': diagnosis,
      'treatment': treatment,
      'notes': notes,
      'examination_date': examinationDate.toIso8601String().split('T').first,
    };
  }
}
