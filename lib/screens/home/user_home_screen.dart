// P-5.7 - Kullanıcı ana ekranı

import 'package:flutter/material.dart';

import '../../providers/auth_provider.dart';
import 'role_home_screen.dart';

class UserHomeScreen extends StatelessWidget {
  final AuthProvider authProvider;
  final VoidCallback onProfile;

  const UserHomeScreen({
    super.key,
    required this.authProvider,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    return RoleHomeScreen(
      roleName: 'Kullanıcı',
      authProvider: authProvider,
      onProfile: onProfile,
    );
  }
}
