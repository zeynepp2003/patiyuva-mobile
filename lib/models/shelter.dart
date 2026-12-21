// P-2.1 - Barınak modeli

class Shelter {
  final String id;
  final String name;
  final String city;
  final String address;
  final String phone;
  final int capacity;
  final DateTime createdAt;

  const Shelter({
    required this.id,
    required this.name,
    required this.city,
    required this.address,
    required this.phone,
    required this.capacity,
    required this.createdAt,
  });

  factory Shelter.fromJson(Map<String, dynamic> json) {
    return Shelter(
      id: json['id'] as String,
      name: json['name'] as String,
      city: json['city'] as String,
      address: json['address'] as String,
      phone: json['phone'] as String,
      capacity: json['capacity'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'address': address,
      'phone': phone,
      'capacity': capacity,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
