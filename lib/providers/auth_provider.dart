// P-5.4, P-5.9 - Oturum, kullanıcı ve profil fotoğrafı yönetimi

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/role.dart';
import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';
import '../repositories/profile_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;

  StreamSubscription<AuthState>? _authSubscription;

  bool _isLoading = false;
  bool _isAuthenticated = false;
  bool _isDisposed = false;

  String? _errorMessage;
  UserProfile? _currentProfile;
  Role? _currentRole;

  AuthProvider(this._authRepository, this._profileRepository);

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;
  UserProfile? get currentProfile => _currentProfile;
  Role? get currentRole => _currentRole;
  String? get currentEmail => _authRepository.currentUser?.email;

  String? _sessionUserId;

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void _clearUserData() {
    _currentProfile = null;
    _currentRole = null;
    _isAuthenticated = false;
    _sessionUserId = null;
  }

  Future<void> initialize() async {
    if (_isLoading || _isDisposed) return;

    _authSubscription ??= _authRepository.authStateChanges.listen(
      _handleAuthStateChange,
      onError: (Object error) {
        _errorMessage = 'Oturum bilgileri kontrol edilemedi.';
        _notify();
      },
    );

    await _runOperation(_syncSession, 'Oturum bilgileri yüklenemedi.');
  }

  void _handleAuthStateChange(AuthState state) {
    if (_isDisposed) return;

    final userId = state.session?.user.id;

    if (userId == null) {
      _clearUserData();
      _notify();
      return;
    }

    if (_sessionUserId != userId) {
      _clearUserData();
      _notify();
    }

    if (!_isLoading && _sessionUserId != userId) {
      unawaited(initialize());
    }
  }

  Future<void> _syncSession() async {
    final session = _authRepository.currentSession;

    if (session == null) {
      _clearUserData();
      return;
    }

    final userId = session.user.id;

    if (_sessionUserId != userId) {
      _clearUserData();
    }

    _sessionUserId = userId;
    _isAuthenticated = true;

    try {
      final profile = await _profileRepository.getCurrentProfile();
      final role = await _profileRepository.getCurrentRole(profile.roleId);

      if (_authRepository.currentSession?.user.id != userId || _isDisposed) {
        return;
      }

      _currentProfile = profile;
      _currentRole = role;
    } catch (error) {
      if (_authRepository.currentSession?.user.id == userId) {
        _currentProfile = null;
        _currentRole = null;
        _errorMessage =
            'Profil bilgileri yüklenemedi. Lütfen tekrar deneyiniz.';
      }
    }
  }

  Future<void> signUp({
    required String fullName,
    required String email,
    required String phone,
    required String city,
    required String password,
  }) async {
    await _runOperation(() async {
      await _authRepository.signUp(
        fullName: fullName,
        email: email,
        phone: phone,
        city: city,
        password: password,
      );

      await _syncSession();
    }, 'Kayıt işlemi gerçekleştirilemedi.');
  }

  Future<void> signIn({required String email, required String password}) async {
    await _runOperation(() async {
      await _authRepository.signIn(email: email, password: password);

      await _syncSession();
    }, 'Giriş işlemi gerçekleştirilemedi.');
  }

  Future<void> signOut() async {
    await _runOperation(() async {
      await _authRepository.signOut();
      _clearUserData();
    }, 'Çıkış işlemi gerçekleştirilemedi.');
  }

  Future<void> updateProfile({
    required String fullName,
    required String phone,
    required String city,
    Uint8List? avatarBytes,
  }) async {
    await _runOperation(() async {
      try {
        final profile = await _profileRepository.updateProfile(
          fullName: fullName,
          phone: phone,
          city: city,
          avatarBytes: avatarBytes,
        );

        if (_authRepository.currentSession?.user.id == profile.id) {
          _currentProfile = profile;
        }
      } on FormatException catch (error) {
        _errorMessage = error.message;
      }
    }, 'Profil bilgileri güncellenemedi. Lütfen tekrar deneyiniz.');
  }

  Future<void> _runOperation(
    Future<void> Function() operation,
    String fallbackMessage,
  ) async {
    if (_isLoading || _isDisposed) return;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      await operation();
    } on AuthException catch (error) {
      _errorMessage = _getAuthErrorMessage(error);
    } catch (error) {
      _errorMessage = fallbackMessage;
    } finally {
      _isLoading = false;

      if (!_isDisposed &&
          _authRepository.currentSession?.user.id != _sessionUserId) {
        unawaited(initialize());
      } else {
        _notify();
      }
    }
  }

  String _getAuthErrorMessage(AuthException error) {
    switch (error.code) {
      case 'invalid_credentials':
        return 'E-posta veya şifre hatalı.';
      case 'email_not_confirmed':
        return 'Lütfen e-posta adresinizi doğrulayınız.';
      case 'user_already_exists':
      case 'email_exists':
        return 'Bu e-posta adresi zaten kayıtlı.';
      case 'weak_password':
        return 'Lütfen daha güçlü bir şifre belirleyiniz.';
      case 'over_request_rate_limit':
      case 'over_email_send_rate_limit':
        return 'Çok fazla istek gönderildi. Lütfen daha sonra deneyiniz.';
      default:
        return 'Kimlik doğrulama işlemi gerçekleştirilemedi.';
    }
  }

  String? validateAvatar(Uint8List bytes) {
    try {
      ProfileRepository.validateAvatar(bytes);
      return null;
    } on FormatException catch (error) {
      return error.message;
    }
  }

  Future<String?> getAvatarUrl() async {
    final filePath = _currentProfile?.avatarUrl;

    if (filePath == null || filePath.isEmpty) {
      return null;
    }

    return await _profileRepository.getAvatarUrl(filePath);
  }

  void clearError() {
    _errorMessage = null;
    _notify();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _authSubscription?.cancel();
    super.dispose();
  }
}
