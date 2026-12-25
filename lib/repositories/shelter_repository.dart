// P-6.8 - Barınak yönetimi veri erişimi

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/shelter.dart';
import '../models/shelter_member.dart';

// Yetkisiz barınak yönetimi işlemleri

class ShelterAccessException implements Exception {
  final String message;

  const ShelterAccessException([
    this.message = 'Bu işlem için yetkiniz bulunmamaktadır.',
  ]);

  @override
  String toString() => message;
}

class ShelterRepository {
  final SupabaseClient _client;

  ShelterRepository(this._client);

  // Aktif oturumdaki kullanıcının kimliğini getirir.

  String _getCurrentUserId() {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw const ShelterAccessException();
    }

    return user.id;
  }

  // Kullanıcının barınak yöneticisi rolünü doğrular.

  Future<String> _requireManager() async {
    final userId = _getCurrentUserId();

    final profile = await _client
        .from('profiles')
        .select('id, roles(name)')
        .eq('id', userId)
        .maybeSingle();

    final role = profile?['roles'] as Map<String, dynamic>?;

    if (role?['name'] != 'shelter_manager') {
      throw const ShelterAccessException();
    }

    return userId;
  }

  // Yöneticinin görev aldığı barınakları getirir.

  Future<List<Shelter>> getManagedShelters() async {
    final userId = await _requireManager();

    final data = await _client
        .from('shelter_members')
        .select('''
          id,
          shelter_id,
          user_id,
          joined_at,
          shelters(*)
        ''')
        .eq('user_id', userId);

    final shelters = <Shelter>[];

    for (final row in data) {
      final member = ShelterMember.fromJson(row);

      if (member.userId != userId) continue;

      final shelterData = row['shelters'] as Map<String, dynamic>?;

      if (shelterData == null) continue;

      final shelter = Shelter.fromJson(shelterData);

      if (shelter.id != member.shelterId) continue;

      shelters.add(shelter);
    }

    shelters.sort((a, b) {
      final comparison = a.name.compareTo(b.name);

      if (comparison != 0) return comparison;

      return a.id.compareTo(b.id);
    });

    return List.unmodifiable(shelters);
  }

  // Seçilen barınak için yönetim yetkisini doğrular.

  Future<void> requireManagementAccess(String shelterId) async {
    final id = shelterId.trim();

    if (id.isEmpty) {
      throw const ShelterAccessException();
    }

    final userId = await _requireManager();

    final membership = await _client
        .from('shelter_members')
        .select('id')
        .eq('user_id', userId)
        .eq('shelter_id', id)
        .maybeSingle();

    if (membership == null) {
      throw const ShelterAccessException();
    }
  }

  // Barınağın mevcut doluluk sayısını hesaplar.

  Future<int> getShelterOccupancy(String shelterId) async {
    final id = shelterId.trim();

    await requireManagementAccess(id);

    final count = await _client
        .from('animals')
        .count(CountOption.exact)
        .eq('shelter_id', id)
        .inFilter('status', ['available', 'under_treatment']);

    return count;
  }
}
