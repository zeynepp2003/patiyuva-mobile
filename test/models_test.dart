// P-2.5 - AC-2.2, AC-2.3, AC-2.4

import 'package:flutter_test/flutter_test.dart';
import 'package:patiyuva_mobile/models/role.dart';
import 'package:patiyuva_mobile/models/user_profile.dart';
import 'package:patiyuva_mobile/models/shelter.dart';
import 'package:patiyuva_mobile/models/shelter_member.dart';
import 'package:patiyuva_mobile/models/animal_type.dart';
import 'package:patiyuva_mobile/models/breed.dart';
import 'package:patiyuva_mobile/models/animal.dart';
import 'package:patiyuva_mobile/models/animal_photo.dart';
import 'package:patiyuva_mobile/models/animal_need.dart';
import 'package:patiyuva_mobile/models/favorite.dart';
import 'package:patiyuva_mobile/models/adoption_application.dart';
import 'package:patiyuva_mobile/models/adoption.dart';
import 'package:patiyuva_mobile/models/compatibility_profile.dart';
import 'package:patiyuva_mobile/models/task.dart';
import 'package:patiyuva_mobile/models/health_record.dart';
import 'package:patiyuva_mobile/models/vaccine.dart';
import 'package:patiyuva_mobile/models/vaccination_record.dart';
import 'package:patiyuva_mobile/models/app_notification.dart';

void main() {
  group('P-2.1 Kullanıcı ve barınak modelleri', () {
    test('Role JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 1,
        'name': 'user',
        'description': 'Standart kullanıcı',
      };

      final role = Role.fromJson(json);

      expect(role.id, 1);
      expect(role.name, 'user');
      expect(role.description, 'Standart kullanıcı');
      expect(role.toJson(), json);
    });

    test('Role açıklaması null olabilmeli', () {
      final json = <String, dynamic>{
        'id': 2,
        'name': 'volunteer',
        'description': null,
      };

      final role = Role.fromJson(json);

      expect(role.description, isNull);
      expect(role.toJson(), json);
    });

    test('UserProfile JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'user-1',
        'role_id': 1,
        'full_name': 'Zeynep',
        'phone': '05550000000',
        'city': 'Gaziantep',
        'avatar_url': 'profile.jpg',
        'created_at': '2026-12-20T10:00:00.000Z',
      };

      final user = UserProfile.fromJson(json);

      expect(user.id, 'user-1');
      expect(user.roleId, 1);
      expect(user.fullName, 'Zeynep');
      expect(user.city, 'Gaziantep');
      expect(user.createdAt, DateTime.utc(2026, 12, 20, 10));
      expect(user.toJson(), json);
    });

    test('Profil fotoğrafı null olabilmeli', () {
      final json = <String, dynamic>{
        'id': 'user-2',
        'role_id': 1,
        'full_name': 'Ayşe',
        'phone': '05551111111',
        'city': 'Malatya',
        'avatar_url': null,
        'created_at': '2026-12-20T10:00:00.000Z',
      };

      final user = UserProfile.fromJson(json);

      expect(user.avatarUrl, isNull);
      expect(user.toJson(), json);
    });

    test('Shelter JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'shelter-1',
        'name': 'Umut Barınağı',
        'city': 'Gaziantep',
        'address': 'Örnek Mahallesi',
        'phone': '03420000000',
        'capacity': 100,
        'created_at': '2026-12-20T10:00:00.000Z',
      };

      final shelter = Shelter.fromJson(json);

      expect(shelter.name, 'Umut Barınağı');
      expect(shelter.capacity, 100);
      expect(shelter.city, 'Gaziantep');
      expect(shelter.toJson(), json);
    });

    test('ShelterMember JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'member-1',
        'shelter_id': 'shelter-1',
        'user_id': 'user-1',
        'joined_at': '2026-12-20T10:00:00.000Z',
      };

      final member = ShelterMember.fromJson(json);

      expect(member.shelterId, 'shelter-1');
      expect(member.userId, 'user-1');
      expect(member.toJson(), json);
    });
  });

  group('P-2.2 Hayvan modelleri', () {
    test('AnimalType JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{'id': 1, 'name': 'Kedi'};

      final type = AnimalType.fromJson(json);

      expect(type.id, 1);
      expect(type.name, 'Kedi');
      expect(type.toJson(), json);
    });

    test('Breed JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 1,
        'animal_type_id': 1,
        'name': 'Van Kedisi',
      };

      final breed = Breed.fromJson(json);

      expect(breed.animalTypeId, 1);
      expect(breed.name, 'Van Kedisi');
      expect(breed.toJson(), json);
    });

    test('Animal JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'animal-1',
        'shelter_id': 'shelter-1',
        'animal_type_id': 1,
        'breed_id': 1,
        'name': 'Pamuk',
        'birth_date': '2024-05-10',
        'gender': 'female',
        'description': 'Oyuncu bir kedi',
        'status': 'available',
        'created_at': '2026-12-20T10:00:00.000Z',
      };

      final animal = Animal.fromJson(json);

      expect(animal.name, 'Pamuk');
      expect(animal.animalTypeId, 1);
      expect(animal.birthDate, DateTime(2024, 5, 10));
      expect(animal.status, 'available');
      expect(animal.toJson(), json);
    });

    test('Hayvanın isteğe bağlı alanları null olabilmeli', () {
      final json = <String, dynamic>{
        'id': 'animal-2',
        'shelter_id': 'shelter-1',
        'animal_type_id': 2,
        'breed_id': null,
        'name': 'Max',
        'birth_date': null,
        'gender': 'male',
        'description': null,
        'status': 'available',
        'created_at': '2026-12-20T10:00:00.000Z',
      };

      final animal = Animal.fromJson(json);

      expect(animal.breedId, isNull);
      expect(animal.birthDate, isNull);
      expect(animal.description, isNull);
      expect(animal.toJson(), json);
    });

    test('AnimalPhoto JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'photo-1',
        'animal_id': 'animal-1',
        'photo_path': 'animals/pamuk.jpg',
        'is_primary': true,
      };

      final photo = AnimalPhoto.fromJson(json);

      expect(photo.animalId, 'animal-1');
      expect(photo.photoPath, 'animals/pamuk.jpg');
      expect(photo.isPrimary, isTrue);
      expect(photo.toJson(), json);
    });

    test('AnimalNeed JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'need-1',
        'animal_id': 'animal-1',
        'apartment_friendly': true,
        'needs_garden': false,
        'child_friendly': true,
        'pet_friendly': true,
        'required_daily_minutes': 60,
        'requires_experience': false,
      };

      final need = AnimalNeed.fromJson(json);

      expect(need.apartmentFriendly, isTrue);
      expect(need.needsGarden, isFalse);
      expect(need.requiredDailyMinutes, 60);
      expect(need.requiresExperience, isFalse);
      expect(need.toJson(), json);
    });
  });

  group('P-2.3 Favori, sahiplendirme ve uyumluluk', () {
    test('Favorite JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'favorite-1',
        'user_id': 'user-1',
        'animal_id': 'animal-1',
        'created_at': '2026-12-20T10:00:00.000Z',
      };

      final favorite = Favorite.fromJson(json);

      expect(favorite.userId, 'user-1');
      expect(favorite.animalId, 'animal-1');
      expect(favorite.toJson(), json);
    });

    test('AdoptionApplication JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'application-1',
        'user_id': 'user-1',
        'animal_id': 'animal-1',
        'application_note': 'Sahiplenmek istiyorum.',
        'status': 'approved',
        'created_at': '2026-12-20T10:00:00.000Z',
        'reviewed_at': '2026-12-21T10:00:00.000Z',
        'reviewed_by': 'manager-1',
      };

      final application = AdoptionApplication.fromJson(json);

      expect(application.status, 'approved');
      expect(application.reviewedBy, 'manager-1');
      expect(application.reviewedAt, DateTime.utc(2026, 12, 21, 10));
      expect(application.toJson(), json);
    });

    test('Bekleyen başvurunun değerlendirme bilgileri null olabilmeli', () {
      final json = <String, dynamic>{
        'id': 'application-2',
        'user_id': 'user-1',
        'animal_id': 'animal-2',
        'application_note': 'Sahiplenmek istiyorum.',
        'status': 'pending',
        'created_at': '2026-12-20T10:00:00.000Z',
        'reviewed_at': null,
        'reviewed_by': null,
      };

      final application = AdoptionApplication.fromJson(json);

      expect(application.reviewedAt, isNull);
      expect(application.reviewedBy, isNull);
      expect(application.toJson(), json);
    });

    test('Adoption JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'adoption-1',
        'application_id': 'application-1',
        'animal_id': 'animal-1',
        'adoption_date': '2026-12-21',
      };

      final adoption = Adoption.fromJson(json);

      expect(adoption.applicationId, 'application-1');
      expect(adoption.animalId, 'animal-1');
      expect(adoption.adoptionDate, DateTime(2026, 12, 21));
      expect(adoption.toJson(), json);
    });

    test('CompatibilityProfile JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'compatibility-1',
        'user_id': 'user-1',
        'housing_type': 'apartment',
        'has_garden': false,
        'has_children': false,
        'has_other_pets': true,
        'daily_available_minutes': 90,
        'has_experience': true,
        'updated_at': '2026-12-20T10:00:00.000Z',
      };

      final profile = CompatibilityProfile.fromJson(json);

      expect(profile.housingType, 'apartment');
      expect(profile.hasGarden, isFalse);
      expect(profile.hasOtherPets, isTrue);
      expect(profile.dailyAvailableMinutes, 90);
      expect(profile.hasExperience, isTrue);
      expect(profile.toJson(), json);
    });
  });

  group('P-2.4 Görev, sağlık, aşı ve bildirim', () {
    test('Task JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'task-1',
        'shelter_id': 'shelter-1',
        'animal_id': 'animal-1',
        'created_by': 'manager-1',
        'assigned_to': 'volunteer-1',
        'title': 'Mama dağıtımı',
        'description': 'Hayvanların beslenmesi',
        'task_date': '2026-12-20',
        'status': 'completed',
        'completed_at': '2026-12-20T12:00:00.000Z',
      };

      final task = Task.fromJson(json);

      expect(task.title, 'Mama dağıtımı');
      expect(task.status, 'completed');
      expect(task.assignedTo, 'volunteer-1');
      expect(task.taskDate, DateTime(2026, 12, 20));
      expect(task.toJson(), json);
    });

    test('Üstlenilmemiş görevin ilgili alanları null olabilmeli', () {
      final json = <String, dynamic>{
        'id': 'task-2',
        'shelter_id': 'shelter-1',
        'animal_id': null,
        'created_by': 'manager-1',
        'assigned_to': null,
        'title': 'Barınak temizliği',
        'description': 'Genel temizlik',
        'task_date': '2026-12-22',
        'status': 'available',
        'completed_at': null,
      };

      final task = Task.fromJson(json);

      expect(task.animalId, isNull);
      expect(task.assignedTo, isNull);
      expect(task.completedAt, isNull);
      expect(task.toJson(), json);
    });

    test('HealthRecord JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'health-1',
        'animal_id': 'animal-1',
        'veterinarian_id': 'vet-1',
        'diagnosis': 'Genel kontrol',
        'treatment': 'Tedavi gerekmiyor',
        'notes': 'Kontrol tamamlandı',
        'examination_date': '2026-12-20',
      };

      final record = HealthRecord.fromJson(json);

      expect(record.animalId, 'animal-1');
      expect(record.veterinarianId, 'vet-1');
      expect(record.diagnosis, 'Genel kontrol');
      expect(record.examinationDate, DateTime(2026, 12, 20));
      expect(record.toJson(), json);
    });

    test('Tedavi ve veteriner notları null olabilmeli', () {
      final json = <String, dynamic>{
        'id': 'health-2',
        'animal_id': 'animal-1',
        'veterinarian_id': 'vet-1',
        'diagnosis': 'Genel kontrol',
        'treatment': null,
        'notes': null,
        'examination_date': '2026-12-20',
      };

      final record = HealthRecord.fromJson(json);

      expect(record.treatment, isNull);
      expect(record.notes, isNull);
      expect(record.toJson(), json);
    });

    test('Vaccine JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 1,
        'name': 'Kuduz aşısı',
        'description': 'Örnek aşı kaydı',
      };

      final vaccine = Vaccine.fromJson(json);

      expect(vaccine.id, 1);
      expect(vaccine.name, 'Kuduz aşısı');
      expect(vaccine.toJson(), json);
    });

    test('Aşı açıklaması null olabilmeli', () {
      final json = <String, dynamic>{
        'id': 2,
        'name': 'Karma aşı',
        'description': null,
      };

      final vaccine = Vaccine.fromJson(json);

      expect(vaccine.description, isNull);
      expect(vaccine.toJson(), json);
    });

    test('VaccinationRecord JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'vaccination-1',
        'animal_id': 'animal-1',
        'vaccine_id': 1,
        'veterinarian_id': 'vet-1',
        'vaccination_date': '2026-12-20',
        'next_vaccination_date': '2027-12-20',
        'notes': 'Aşı kaydı oluşturuldu',
      };

      final record = VaccinationRecord.fromJson(json);

      expect(record.vaccineId, 1);
      expect(record.vaccinationDate, DateTime(2026, 12, 20));
      expect(record.nextVaccinationDate, DateTime(2027, 12, 20));
      expect(record.toJson(), json);
    });

    test('Sonraki aşı tarihi ve notlar null olabilmeli', () {
      final json = <String, dynamic>{
        'id': 'vaccination-2',
        'animal_id': 'animal-1',
        'vaccine_id': 2,
        'veterinarian_id': 'vet-1',
        'vaccination_date': '2026-12-20',
        'next_vaccination_date': null,
        'notes': null,
      };

      final record = VaccinationRecord.fromJson(json);

      expect(record.nextVaccinationDate, isNull);
      expect(record.notes, isNull);
      expect(record.toJson(), json);
    });

    test('AppNotification JSON dönüşümü doğru çalışmalı', () {
      final json = <String, dynamic>{
        'id': 'notification-1',
        'user_id': 'user-1',
        'title': 'Başvuru sonucu',
        'message': 'Başvurunuz onaylandı.',
        'is_read': false,
        'created_at': '2026-12-20T10:00:00.000Z',
      };

      final notification = AppNotification.fromJson(json);

      expect(notification.userId, 'user-1');
      expect(notification.title, 'Başvuru sonucu');
      expect(notification.isRead, isFalse);
      expect(notification.toJson(), json);
    });
  });
}
