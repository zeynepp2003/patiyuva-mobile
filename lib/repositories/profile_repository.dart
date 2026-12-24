// P-5.3, P-5.9 - Kullanıcı profili ve fotoğraf işlemleri

import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/role.dart';
import '../models/user_profile.dart';

class ProfileRepository {
  final SupabaseClient _client;

  static const String _bucketName = 'avatars';
  static const int _maxFileSize = 5 * 1024 * 1024;

  ProfileRepository(this._client);

  String get _currentUserId {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw StateError('Giriş yapmanız gerekiyor.');
    }

    return user.id;
  }

  Future<UserProfile> getCurrentProfile() async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', _currentUserId)
        .single();

    return UserProfile.fromJson(data);
  }

  Future<Role> getCurrentRole(int roleId) async {
    final data = await _client.from('roles').select().eq('id', roleId).single();

    return Role.fromJson(data);
  }

  Future<UserProfile> updateProfile({
    required String fullName,
    required String phone,
    required String city,
    Uint8List? avatarBytes,
  }) async {
    final userId = _currentUserId;

    String? oldPath;
    String? newPath;

    if (avatarBytes != null) {
      final profile = await getCurrentProfile();

      if (profile.id != userId) {
        throw StateError('Oturum değişti.');
      }

      oldPath = profile.avatarUrl;
      newPath = await _uploadAvatar(userId, avatarBytes);
    }

    final values = <String, dynamic>{
      'full_name': fullName.trim(),
      'phone': phone.trim(),
      'city': city.trim(),
      'avatar_url': ?newPath,
    };

    final Map<String, dynamic> data;

    try {
      data = await _client
          .from('profiles')
          .update(values)
          .eq('id', userId)
          .select()
          .single();
    } on PostgrestException {
      if (newPath != null) {
        await _removeAvatar(userId, newPath);
      }

      rethrow;
    }

    final updatedProfile = UserProfile.fromJson(data);

    if (newPath != null &&
        oldPath != null &&
        oldPath != updatedProfile.avatarUrl) {
      await _removeAvatar(userId, oldPath);
    }

    return updatedProfile;
  }

  static String validateAvatar(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const FormatException('Seçilen fotoğraf boş.');
    }

    if (bytes.length > _maxFileSize) {
      throw const FormatException('Fotoğraf boyutu 5 MB değerini aşamaz.');
    }

    final isJpeg =
        bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF;

    final isPng =
        bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A;

    if (isJpeg) return 'jpg';
    if (isPng) return 'png';

    throw const FormatException(
      'Yalnızca JPEG ve PNG fotoğrafları yüklenebilir.',
    );
  }

  Future<String> _uploadAvatar(String userId, Uint8List bytes) async {
    final extension = validateAvatar(bytes);

    final contentType = extension == 'jpg' ? 'image/jpeg' : 'image/png';

    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final filePath = '$userId/avatar_$timestamp.$extension';

    await _client.storage
        .from(_bucketName)
        .uploadBinary(
          filePath,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: false),
        );

    return filePath;
  }

  Future<void> _removeAvatar(String userId, String filePath) async {
    if (!filePath.startsWith('$userId/')) return;

    try {
      await _client.storage.from(_bucketName).remove([filePath]);
    } catch (_) {
      // Dosya temizleme hatası profil kaydını etkilemez.
    }
  }

  Future<String> getAvatarUrl(String filePath) async {
    final userId = _currentUserId;

    if (!filePath.startsWith('$userId/')) {
      throw StateError('Bu fotoğrafa erişim yetkiniz yok.');
    }

    return await _client.storage
        .from(_bucketName)
        .createSignedUrl(filePath, 3600);
  }
}
