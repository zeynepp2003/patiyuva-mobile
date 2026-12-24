// P-5.7 - Veteriner ana ekranı

import 'package:flutter/material.dart';

import '../../providers/auth_provider.dart';
import 'role_home_screen.dart';

class VeterinarianHomeScreen extends StatelessWidget {
  final AuthProvider authProvider;
  final VoidCallback onProfile;

  const VeterinarianHomeScreen({
    super.key,
    required this.authProvider,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    return RoleHomeScreen(
      roleName: 'Veteriner',
      authProvider: authProvider,
      onProfile: onProfile,
    );
  }
}
