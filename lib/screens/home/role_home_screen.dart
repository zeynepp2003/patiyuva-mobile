// P-5.7 - Ortak geçici ana ekran

import 'package:flutter/material.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';

class RoleHomeScreen extends StatelessWidget {
  final String roleName;
  final AuthProvider authProvider;
  final VoidCallback onProfile;

  const RoleHomeScreen({
    super.key,
    required this.roleName,
    required this.authProvider,
    required this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: authProvider,
          builder: (context, child) {
            final profile = authProvider.currentProfile;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _HomeAvatar(
                      key: ValueKey((profile?.id, profile?.avatarUrl)),
                      authProvider: authProvider,
                      onPressed: authProvider.isLoading ? null : onProfile,
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'PatiYuva',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Hoş geldin, ${profile?.fullName ?? ''}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightSage,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        roleName,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    PrimaryButton(
                      text: 'Profilim',
                      onPressed: authProvider.isLoading ? null : onProfile,
                    ),

                    const SizedBox(height: 16),

                    SecondaryButton(
                      text: 'Çıkış Yap',
                      onPressed: authProvider.signOut,
                      isLoading: authProvider.isLoading,
                    ),

                    if (authProvider.errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        authProvider.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HomeAvatar extends StatefulWidget {
  final AuthProvider authProvider;
  final VoidCallback? onPressed;

  const _HomeAvatar({
    super.key,
    required this.authProvider,
    required this.onPressed,
  });

  @override
  State<_HomeAvatar> createState() => _HomeAvatarState();
}

class _HomeAvatarState extends State<_HomeAvatar> {
  late final Future<String?> _avatarUrl;

  @override
  void initState() {
    super.initState();
    _avatarUrl = widget.authProvider.getAvatarUrl();
  }

  Widget _defaultAvatar() {
    return const Icon(Icons.pets, size: 56, color: AppColors.primary);
  }

  Widget _loadingIndicator() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
        strokeWidth: 3,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Profilimi aç',
      button: true,
      child: Material(
        color: AppColors.lightPink,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 100,
            height: 100,
            child: FutureBuilder<String?>(
              future: _avatarUrl,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _loadingIndicator();
                }

                final url = snapshot.data;

                if (snapshot.hasError || url == null || url.isEmpty) {
                  return _defaultAvatar();
                }

                return Image.network(
                  url,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;

                    return _loadingIndicator();
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return _defaultAvatar();
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
