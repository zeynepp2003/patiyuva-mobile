// P-2.4 - Gönüllü görev modeli

class Task {
  final String id;
  final String shelterId;
  final String? animalId;
  final String createdBy;
  final String? assignedTo;
  final String title;
  final String description;
  final DateTime taskDate;
  final String status;
  final DateTime? completedAt;

  const Task({
    required this.id,
    required this.shelterId,
    this.animalId,
    required this.createdBy,
    this.assignedTo,
    required this.title,
    required this.description,
    required this.taskDate,
    required this.status,
    this.completedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      shelterId: json['shelter_id'] as String,
      animalId: json['animal_id'] as String?,
      createdBy: json['created_by'] as String,
      assignedTo: json['assigned_to'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      taskDate: DateTime.parse(json['task_date'] as String),
      status: json['status'] as String,
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shelter_id': shelterId,
      'animal_id': animalId,
      'created_by': createdBy,
      'assigned_to': assignedTo,
      'title': title,
      'description': description,
      'task_date': taskDate.toIso8601String().split('T').first,
      'status': status,
      'completed_at': completedAt?.toIso8601String(),
    };
  }
}
