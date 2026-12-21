// P-2.3 - Sahiplendirme başvuru modeli

class AdoptionApplication {
  final String id;
  final String userId;
  final String animalId;
  final String applicationNote;
  final String status;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;

  const AdoptionApplication({
    required this.id,
    required this.userId,
    required this.animalId,
    required this.applicationNote,
    required this.status,
    required this.createdAt,
    this.reviewedAt,
    this.reviewedBy,
  });

  factory AdoptionApplication.fromJson(Map<String, dynamic> json) {
    return AdoptionApplication(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      animalId: json['animal_id'] as String,
      applicationNote: json['application_note'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      reviewedAt: json['reviewed_at'] == null
          ? null
          : DateTime.parse(json['reviewed_at'] as String),
      reviewedBy: json['reviewed_by'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'animal_id': animalId,
      'application_note': applicationNote,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'reviewed_at': reviewedAt?.toIso8601String(),
      'reviewed_by': reviewedBy,
    };
  }
}
