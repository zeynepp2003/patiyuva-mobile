// P-5.7 - Barınak yöneticisi ana ekranı

import 'package:flutter/material.dart';

import '../../providers/auth_provider.dart';
import 'role_home_screen.dart';

class ShelterManagerHomeScreen extends StatelessWidget {
  final AuthProvider authProvider;
  final VoidCallback onProfile;

  const ShelterManagerHomeScreen({
    super.key,
    required this.authProvider,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    return RoleHomeScreen(
      roleName: 'Barınak Yöneticisi',
      authProvider: authProvider,
      onProfile: onProfile,
    );
  }
}
