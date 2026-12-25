// P-5.10 - Kimlik doğrulama ve profil yönetimi testleri

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import 'package:patiyuva_mobile/models/role.dart';
import 'package:patiyuva_mobile/models/user_profile.dart';
import 'package:patiyuva_mobile/providers/auth_provider.dart';
import 'package:patiyuva_mobile/repositories/auth_repository.dart';
import 'package:patiyuva_mobile/repositories/profile_repository.dart';

class FakeAuthRepository implements AuthRepository {
  final _controller = StreamController<supabase.AuthState>.broadcast();

  supabase.Session? session;

  bool requireEmailConfirmation = false;
  bool failSignIn = false;

  int signInCallCount = 0;
  int signUpCallCount = 0;

  final user = supabase.User(
    id: 'test-user-id',
    appMetadata: {},
    userMetadata: {},
    aud: 'authenticated',
    email: 'test@example.com',
    createdAt: '2026-01-01T00:00:00Z',
  );

  void createSession() {
    session = supabase.Session(
      accessToken: 'test-access-token',
      refreshToken: 'test-refresh-token',
      tokenType: 'bearer',
      user: user,
    );
  }

  @override
  supabase.User? get currentUser => session?.user;

  @override
  supabase.Session? get currentSession => session;

  @override
  Stream<supabase.AuthState> get authStateChanges => _controller.stream;

  @override
  Future<supabase.AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    signInCallCount++;

    if (failSignIn) {
      throw const supabase.AuthException(
        'Invalid login credentials',
        code: 'invalid_credentials',
      );
    }

    createSession();

    return supabase.AuthResponse(session: session, user: user);
  }

  @override
  Future<supabase.AuthResponse> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String city,
    required String password,
  }) async {
    signUpCallCount++;

    if (requireEmailConfirmation) {
      session = null;
    } else {
      createSession();
    }

    return supabase.AuthResponse(session: session, user: user);
  }

  @override
  Future<void> signOut() async {
    session = null;
  }

  void expireSession() {
    session = null;

    _controller.add(
      supabase.AuthState(supabase.AuthChangeEvent.signedOut, null),
    );
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}

class FakeProfileRepository implements ProfileRepository {
  bool failProfileLoad = false;
  bool failUpdate = false;

  int updateCallCount = 0;
  int profileReadCount = 0;
  int avatarUrlCallCount = 0;

  String? lastAvatarPath;
  bool failAvatarUrl = false;

  UserProfile profile = UserProfile(
    id: 'test-user-id',
    roleId: 1,
    fullName: 'Ayşe Yılmaz',
    phone: '05551234567',
    city: 'Gaziantep',
    createdAt: DateTime(2026, 1, 1),
  );

  Role role = const Role(id: 1, name: 'user');

  @override
  Future<UserProfile> getCurrentProfile() async {
    profileReadCount++;

    if (failProfileLoad) {
      throw Exception('Profil yüklenemedi.');
    }

    return profile;
  }

  @override
  Future<Role> getCurrentRole(int roleId) async {
    return role;
  }

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    required String phone,
    required String city,
    Uint8List? avatarBytes,
  }) async {
    updateCallCount++;

    if (failUpdate) {
      throw Exception('Profil güncellenemedi.');
    }

    if (avatarBytes != null) {
      ProfileRepository.validateAvatar(avatarBytes);
    }

    profile = UserProfile(
      id: profile.id,
      roleId: profile.roleId,
      fullName: fullName.trim(),
      phone: phone.trim(),
      city: city.trim(),
      avatarUrl: avatarBytes == null
          ? profile.avatarUrl
          : 'test-user-id/avatar.jpg',
      createdAt: profile.createdAt,
    );

    return profile;
  }

  @override
  Future<String> getAvatarUrl(String filePath) async {
    avatarUrlCallCount++;
    lastAvatarPath = filePath;

    if (failAvatarUrl) {
      throw Exception('Profil fotoğrafı yüklenemedi.');
    }

    return 'https://example.com/$filePath';
  }
}

void main() {
  late FakeAuthRepository authRepository;
  late FakeProfileRepository profileRepository;
  late AuthProvider provider;

  Future<void> signIn() async {
    await provider.signIn(email: 'test@example.com', password: 'PatiYuva123');
  }

  Future<void> signUp() async {
    await provider.signUp(
      fullName: 'Ayşe Yılmaz',
      email: 'test@example.com',
      phone: '05551234567',
      city: 'Gaziantep',
      password: 'PatiYuva123',
    );
  }

  setUp(() {
    authRepository = FakeAuthRepository();
    profileRepository = FakeProfileRepository();

    provider = AuthProvider(authRepository, profileRepository);
  });

  tearDown(() async {
    provider.dispose();
    await authRepository.dispose();
  });

  group('Oturum kontrolü testleri', () {
    test('Oturum yoksa kullanıcı giriş yapmamış olmalı', () async {
      await provider.initialize();

      expect(provider.isAuthenticated, isFalse);
      expect(provider.currentProfile, isNull);
      expect(provider.currentRole, isNull);
      expect(provider.isLoading, isFalse);
      expect(profileRepository.profileReadCount, 0);
    });

    test('Mevcut oturumda profil ve rol yüklenmeli', () async {
      authRepository.createSession();

      await provider.initialize();

      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentProfile?.fullName, 'Ayşe Yılmaz');
      expect(provider.currentRole?.name, 'user');
      expect(provider.errorMessage, isNull);
    });

    test('Profil yüklenemezse hata mesajı oluşturulmalı', () async {
      authRepository.createSession();
      profileRepository.failProfileLoad = true;

      await provider.initialize();

      expect(provider.currentProfile, isNull);
      expect(provider.currentRole, isNull);

      expect(
        provider.errorMessage,
        'Profil bilgileri yüklenemedi. Lütfen tekrar deneyiniz.',
      );
    });

    test('Başarısız profil yükleme tekrar denenebilmeli', () async {
      authRepository.createSession();
      profileRepository.failProfileLoad = true;

      await provider.initialize();

      expect(provider.errorMessage, isNotNull);

      profileRepository.failProfileLoad = false;

      await provider.initialize();

      expect(provider.currentProfile, isNotNull);
      expect(provider.currentRole, isNotNull);
      expect(provider.errorMessage, isNull);
    });

    test('Oturum sona erdiğinde kullanıcı bilgileri temizlenmeli', () async {
      authRepository.createSession();

      await provider.initialize();

      authRepository.expireSession();

      await Future<void>.delayed(Duration.zero);

      expect(provider.isAuthenticated, isFalse);
      expect(provider.currentProfile, isNull);
      expect(provider.currentRole, isNull);
    });
  });

  group('Giriş işlemi testleri', () {
    test('Başarılı girişte kullanıcı bilgileri alınmalı', () async {
      await signIn();

      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentProfile?.id, 'test-user-id');
      expect(provider.currentEmail, 'test@example.com');
      expect(provider.currentRole?.name, 'user');
      expect(provider.errorMessage, isNull);
      expect(authRepository.signInCallCount, 1);
    });

    test('Hatalı girişte Türkçe hata mesajı oluşturulmalı', () async {
      authRepository.failSignIn = true;

      await signIn();

      expect(provider.isAuthenticated, isFalse);
      expect(provider.currentProfile, isNull);

      expect(provider.errorMessage, 'E-posta veya şifre hatalı.');
    });

    test('Giriş işlemi tamamlandığında yüklenme durumu kapanmalı', () async {
      final operation = signIn();

      expect(provider.isLoading, isTrue);

      await operation;

      expect(provider.isLoading, isFalse);
    });

    test('Aynı anda iki giriş işlemi başlatılmamalı', () async {
      await Future.wait([signIn(), signIn()]);

      expect(authRepository.signInCallCount, 1);
      expect(provider.isAuthenticated, isTrue);
    });

    test('Hata mesajı temizlenebilmeli', () async {
      authRepository.failSignIn = true;

      await signIn();

      expect(provider.errorMessage, isNotNull);

      provider.clearError();

      expect(provider.errorMessage, isNull);
    });
  });

  group('Kayıt işlemi testleri', () {
    test('Başarılı kayıtta oturum oluştuğunda profil yüklenmeli', () async {
      await signUp();

      expect(authRepository.signUpCallCount, 1);
      expect(provider.isAuthenticated, isTrue);
      expect(provider.currentProfile, isNotNull);
      expect(provider.currentRole?.name, 'user');
      expect(provider.errorMessage, isNull);
    });

    test('E-posta doğrulaması gerekiyorsa oturum açılmamalı', () async {
      authRepository.requireEmailConfirmation = true;

      await signUp();

      expect(authRepository.signUpCallCount, 1);
      expect(provider.isAuthenticated, isFalse);
      expect(provider.currentProfile, isNull);
      expect(provider.currentRole, isNull);
      expect(provider.errorMessage, isNull);
    });
  });

  group('Profil güncelleme testleri', () {
    test('Profil bilgileri güncellenebilmeli', () async {
      await signIn();

      await provider.updateProfile(
        fullName: 'Ayşe Demir',
        phone: '05559876543',
        city: 'Malatya',
      );

      expect(provider.currentProfile?.fullName, 'Ayşe Demir');
      expect(provider.currentProfile?.phone, '05559876543');
      expect(provider.currentProfile?.city, 'Malatya');
      expect(profileRepository.updateCallCount, 1);
      expect(provider.errorMessage, isNull);
    });

    test('Profil güncellendiğinde mevcut rol korunmalı', () async {
      await signIn();

      final previousRoleId = provider.currentProfile?.roleId;
      final previousRoleName = provider.currentRole?.name;

      await provider.updateProfile(
        fullName: 'Ayşe Demir',
        phone: '05559876543',
        city: 'Ankara',
      );

      expect(provider.currentProfile?.roleId, previousRoleId);
      expect(provider.currentRole?.name, previousRoleName);
    });

    test('Profil güncelleme başarısızsa eski bilgiler korunmalı', () async {
      await signIn();

      profileRepository.failUpdate = true;

      await provider.updateProfile(
        fullName: 'Yeni İsim',
        phone: '05559876543',
        city: 'İstanbul',
      );

      expect(provider.currentProfile?.fullName, 'Ayşe Yılmaz');
      expect(provider.currentProfile?.city, 'Gaziantep');
      expect(provider.errorMessage, isNotNull);
      expect(provider.isLoading, isFalse);
    });

    test('Profil güncellendiğinde kullanıcı kimliği korunmalı', () async {
      await signIn();

      await provider.updateProfile(
        fullName: 'Ayşe Demir',
        phone: '05559876543',
        city: 'İzmir',
      );

      expect(provider.currentProfile?.id, 'test-user-id');
      expect(provider.currentEmail, 'test@example.com');
    });
  });

  group('Profil fotoğrafı testleri', () {
    test('Geçersiz fotoğraf formatı reddedilmeli', () {
      final bytes = Uint8List.fromList([1, 2, 3, 4]);

      expect(
        provider.validateAvatar(bytes),
        'Yalnızca JPEG ve PNG fotoğrafları yüklenebilir.',
      );
    });

    test('5 MB üzerindeki fotoğraf reddedilmeli', () {
      final bytes = Uint8List(5 * 1024 * 1024 + 1);

      expect(
        provider.validateAvatar(bytes),
        'Fotoğraf boyutu 5 MB değerini aşamaz.',
      );
    });

    test('Boş fotoğraf dosyası reddedilmeli', () {
      final bytes = Uint8List(0);

      expect(provider.validateAvatar(bytes), 'Seçilen fotoğraf boş.');
    });

    test('JPEG dosya imzası kabul edilmeli', () {
      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]);

      expect(provider.validateAvatar(bytes), isNull);
    });

    test('PNG dosya imzası kabul edilmeli', () {
      final bytes = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
      ]);

      expect(provider.validateAvatar(bytes), isNull);
    });

    test('Profil fotoğrafı bulunmuyorsa bağlantı oluşturulmamalı', () async {
      await signIn();

      final url = await provider.getAvatarUrl();

      expect(url, isNull);
    });

    test('Kaydedilen fotoğrafın yolu profile yansımalı', () async {
      await signIn();

      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]);

      await provider.updateProfile(
        fullName: 'Ayşe Yılmaz',
        phone: '05551234567',
        city: 'Gaziantep',
        avatarBytes: bytes,
      );

      expect(provider.currentProfile?.avatarUrl, 'test-user-id/avatar.jpg');

      expect(await provider.getAvatarUrl(), isNotNull);
      expect(provider.errorMessage, isNull);
    });
  });

  group('Çıkış işlemi testleri', () {
    test('Çıkış sonrasında oturum bilgileri temizlenmeli', () async {
      await signIn();

      expect(provider.isAuthenticated, isTrue);

      await provider.signOut();

      expect(provider.isAuthenticated, isFalse);
      expect(provider.currentProfile, isNull);
      expect(provider.currentRole, isNull);
      expect(provider.currentEmail, isNull);
      expect(provider.errorMessage, isNull);
    });
  });
}
