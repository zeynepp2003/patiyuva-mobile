// P-2.4 - Hayvan aşı kaydı modeli

class VaccinationRecord {
  final String id;
  final String animalId;
  final int vaccineId;
  final String veterinarianId;
  final DateTime vaccinationDate;
  final DateTime? nextVaccinationDate;
  final String? notes;

  const VaccinationRecord({
    required this.id,
    required this.animalId,
    required this.vaccineId,
    required this.veterinarianId,
    required this.vaccinationDate,
    this.nextVaccinationDate,
    this.notes,
  });

  factory VaccinationRecord.fromJson(Map<String, dynamic> json) {
    return VaccinationRecord(
      id: json['id'] as String,
      animalId: json['animal_id'] as String,
      vaccineId: json['vaccine_id'] as int,
      veterinarianId: json['veterinarian_id'] as String,
      vaccinationDate: DateTime.parse(json['vaccination_date'] as String),
      nextVaccinationDate: json['next_vaccination_date'] == null
          ? null
          : DateTime.parse(json['next_vaccination_date'] as String),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'animal_id': animalId,
      'vaccine_id': vaccineId,
      'veterinarian_id': veterinarianId,
      'vaccination_date': vaccinationDate.toIso8601String().split('T').first,
      'next_vaccination_date': nextVaccinationDate
          ?.toIso8601String()
          .split('T')
          .first,
      'notes': notes,
    };
  }
}
