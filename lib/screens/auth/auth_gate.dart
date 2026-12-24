// P-5.7, P-5.8 - Oturum kontrolü ve rol bazlı yönlendirme

import 'package:flutter/material.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/error_view.dart';
import '../home/shelter_manager_home_screen.dart';
import '../home/user_home_screen.dart';
import '../home/veterinarian_home_screen.dart';
import '../home/volunteer_home_screen.dart';
import '../start_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import '../profile/profile_screen.dart';

class AuthGate extends StatefulWidget {
  final AuthProvider authProvider;

  const AuthGate({super.key, required this.authProvider});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _isInitializing = true;
  bool _showRegister = false;
  bool _showProfile = false;

  @override
  void initState() {
    super.initState();

    widget.authProvider.addListener(_handleAuthChange);
    _initialize();
  }

  Future<void> _initialize() async {
    await widget.authProvider.initialize();

    if (!mounted) return;

    setState(() {
      _isInitializing = false;
    });
  }

  void _handleAuthChange() {
    if (!mounted) return;

    setState(() {
      if (widget.authProvider.isAuthenticated) {
        _showRegister = false;
      } else {
        _showProfile = false;
      }
    });
  }

  void _openRegister() {
    setState(() {
      _showRegister = true;
    });
  }

  void _openLogin() {
    setState(() {
      _showRegister = false;
    });
  }

  void _openProfile() {
    setState(() {
      _showProfile = true;
    });
  }

  void _closeProfile() {
    setState(() {
      _showProfile = false;
    });
  }

  @override
  void dispose() {
    widget.authProvider.removeListener(_handleAuthChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = widget.authProvider;

    if (_isInitializing) {
      return const StartScreen();
    }

    if (!authProvider.isAuthenticated) {
      if (_showRegister) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && !authProvider.isLoading) {
              _openLogin();
            }
          },
          child: RegisterScreen(
            authProvider: authProvider,
            onLogin: _openLogin,
          ),
        );
      }

      return LoginScreen(authProvider: authProvider, onRegister: _openRegister);
    }

    final profile = authProvider.currentProfile;
    final role = authProvider.currentRole;

    if (profile == null || role == null) {
      if (authProvider.isLoading) {
        return const StartScreen();
      }

      return _buildErrorScreen(
        authProvider.errorMessage ?? 'Profil veya rol bilgileri yüklenemedi.',
      );
    }

    const supportedRoles = {
      'user',
      'volunteer',
      'veterinarian',
      'shelter_manager',
    };

    if (!supportedRoles.contains(role.name)) {
      return _buildErrorScreen('Kullanıcı rolü tanımlanamadı.');
    }

    if (_showProfile) {
      return ProfileScreen(authProvider: authProvider, onBack: _closeProfile);
    }

    switch (role.name) {
      case 'user':
        return UserHomeScreen(
          authProvider: authProvider,
          onProfile: _openProfile,
        );

      case 'volunteer':
        return VolunteerHomeScreen(
          authProvider: authProvider,
          onProfile: _openProfile,
        );

      case 'veterinarian':
        return VeterinarianHomeScreen(
          authProvider: authProvider,
          onProfile: _openProfile,
        );

      case 'shelter_manager':
        return ShelterManagerHomeScreen(
          authProvider: authProvider,
          onProfile: _openProfile,
        );

      default:
        return _buildErrorScreen('Kullanıcı rolü tanımlanamadı.');
    }
  }

  Widget _buildErrorScreen(String message) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ErrorView(
                message: message,
                onRetry: widget.authProvider.initialize,
              ),
            ),
            TextButton(
              onPressed: widget.authProvider.isLoading
                  ? null
                  : widget.authProvider.signOut,
              child: const Text('Çıkış Yap'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
