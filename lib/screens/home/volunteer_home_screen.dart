// P-5.7 - Gönüllü ana ekranı

import 'package:flutter/material.dart';

import '../../providers/auth_provider.dart';
import 'role_home_screen.dart';

class VolunteerHomeScreen extends StatelessWidget {
  final AuthProvider authProvider;
  final VoidCallback onProfile;

  const VolunteerHomeScreen({
    super.key,
    required this.authProvider,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    return RoleHomeScreen(
      roleName: 'Gönüllü',
      authProvider: authProvider,
      onProfile: onProfile,
    );
  }
}
