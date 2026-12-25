// P-5.8, P-5.9 - Profil ve ayarlar ekranı

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';

import 'dart:typed_data';

class ProfileScreen extends StatefulWidget {
  final AuthProvider authProvider;
  final VoidCallback onBack;
  final Future<XFile?> Function()? pickImage;

  const ProfileScreen({
    super.key,
    required this.authProvider,
    required this.onBack,
    this.pickImage,
  });

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();

  late Future<String?> _avatarUrl;

  bool _isPickingImage = false;
  Uint8List? _pendingAvatar;
  bool _isConfirmingExit = false;

  @override
  void initState() {
    super.initState();

    final profile = widget.authProvider.currentProfile;

    _fullNameController.text = profile?.fullName ?? '';
    _emailController.text = widget.authProvider.currentEmail ?? '';
    _phoneController.text = profile?.phone ?? '';
    _cityController.text = profile?.city ?? '';

    _avatarUrl = widget.authProvider.getAvatarUrl();
  }

  String get _roleName {
    switch (widget.authProvider.currentRole?.name) {
      case 'user':
        return 'Kullanıcı';
      case 'volunteer':
        return 'Gönüllü';
      case 'veterinarian':
        return 'Veteriner';
      case 'shelter_manager':
        return 'Barınak Yöneticisi';
      default:
        return 'Bilinmeyen rol';
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  bool get _hasChanges {
    final profile = widget.authProvider.currentProfile;

    if (profile == null) return false;

    return _pendingAvatar != null ||
        _fullNameController.text.trim() != profile.fullName.trim() ||
        _phoneController.text.trim() != profile.phone.trim() ||
        _cityController.text.trim() != profile.city.trim();
  }

  Future<void> _saveProfile() async {
    final authProvider = widget.authProvider;

    if (authProvider.isLoading || _isPickingImage || !_hasChanges) {
      return;
    }

    FocusScope.of(context).unfocus();

    authProvider.clearError();

    if (!_formKey.currentState!.validate()) return;

    final hasNewAvatar = _pendingAvatar != null;

    await authProvider.updateProfile(
      fullName: _fullNameController.text,
      phone: _phoneController.text,
      city: _cityController.text,
      avatarBytes: _pendingAvatar,
    );

    if (!mounted || !authProvider.isAuthenticated) return;

    if (authProvider.errorMessage == null) {
      final profile = authProvider.currentProfile;

      if (profile == null) return;

      _fullNameController.text = profile.fullName;
      _phoneController.text = profile.phone;
      _cityController.text = profile.city;

      setState(() {
        _pendingAvatar = null;

        if (hasNewAvatar) {
          _avatarUrl = authProvider.getAvatarUrl();
        }
      });

      _showMessage('Profil bilgileri güncellendi.');
    }
  }

  Future<void> _pickAvatar() async {
    final authProvider = widget.authProvider;

    if (_isPickingImage || authProvider.isLoading) return;

    setState(() {
      _isPickingImage = true;
    });

    authProvider.clearError();

    try {
      final image = widget.pickImage != null
          ? await widget.pickImage!()
          : await _imagePicker.pickImage(
              source: ImageSource.gallery,
              requestFullMetadata: false,
            );

      if (image == null || !mounted) return;

      final fileSize = await image.length();

      if (!mounted) return;

      if (fileSize > 5 * 1024 * 1024) {
        _showMessage('Fotoğraf boyutu 5 MB değerini aşamaz.', isError: true);
        return;
      }

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      final error = authProvider.validateAvatar(bytes);

      if (error != null) {
        _showMessage(error, isError: true);
        return;
      }

      setState(() {
        _pendingAvatar = bytes;
      });
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        'Fotoğraf seçilemedi. Lütfen tekrar deneyiniz.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  Future<bool> _confirmDiscardChanges() async {
    if (!_hasChanges) return true;
    if (_isConfirmingExit) return false;

    _isConfirmingExit = true;

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Kaydedilmemiş Değişiklikler'),
            content: const Text(
              'Değişiklikleriniz kaydedilmedi. '
              'Çıkmak istediğinize emin misiniz?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Düzenlemeye Devam Et'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Değişiklikleri Sil',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ],
          );
        },
      );

      return result ?? false;
    } finally {
      _isConfirmingExit = false;
    }
  }

  Future<bool> canLeaveProfile() async {
    if (!mounted) return false;

    if (widget.authProvider.isLoading || _isPickingImage) {
      return false;
    }

    if (_isConfirmingExit) return false;

    final canLeave = await _confirmDiscardChanges();

    return mounted && canLeave;
  }

  Future<void> _handleBack() async {
    final canLeave = await canLeaveProfile();

    if (!mounted || !canLeave) return;

    widget.onBack();
  }

  Widget _buildAvatar(bool isBusy) {
    return Stack(
      children: [
        Container(
          width: 112,
          height: 112,
          decoration: const BoxDecoration(
            color: AppColors.lightPink,
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: FutureBuilder<String?>(
              future: _avatarUrl,
              builder: (context, snapshot) {
                if (_pendingAvatar != null && !_isPickingImage) {
                  return Image.memory(
                    _pendingAvatar!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.broken_image_outlined,
                        size: 40,
                        color: AppColors.primary,
                      );
                    },
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting ||
                    _isPickingImage) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                if (snapshot.hasError) {
                  return IconButton(
                    tooltip: 'Fotoğrafı yeniden yükle',
                    onPressed: () {
                      setState(() {
                        _avatarUrl = widget.authProvider.getAvatarUrl();
                      });
                    },
                    icon: const Icon(
                      Icons.refresh,
                      color: AppColors.primary,
                      size: 40,
                    ),
                  );
                }

                if (snapshot.data == null) {
                  return const Icon(
                    Icons.pets,
                    size: 56,
                    color: AppColors.primary,
                  );
                }

                return Image.network(
                  snapshot.data!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.broken_image_outlined,
                      size: 40,
                      color: AppColors.primary,
                    );
                  },
                );
              },
            ),
          ),
        ),

        Positioned(
          right: 0,
          bottom: 0,
          child: Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Profil fotoğrafını değiştir',
              onPressed: isBusy ? null : _pickAvatar,
              icon: const Icon(
                Icons.photo_camera_outlined,
                color: AppColors.surface,
                size: 22,
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cityController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: ListenableBuilder(
        listenable: Listenable.merge([
          widget.authProvider,
          _fullNameController,
          _phoneController,
          _cityController,
        ]),
        builder: (context, child) {
          final authProvider = widget.authProvider;
          final isBusy = authProvider.isLoading || _isPickingImage;

          return Scaffold(
            backgroundColor: AppColors.background,
            resizeToAvoidBottomInset: true,
            appBar: AppBar(
              title: const Text('Profilim'),
              centerTitle: true,
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: isBusy ? null : _handleBack,
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildAvatar(isBusy),

                      const SizedBox(height: 16),

                      Text(
                        authProvider.currentProfile?.fullName ?? '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 8),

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
                          _roleName,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      AppTextField(
                        controller: _fullNameController,
                        label: 'Ad Soyad',
                        prefixIcon: Icons.person_outline,
                        validator: Validators.validateFullName,
                        enabled: !isBusy,
                      ),

                      const SizedBox(height: 16),

                      AppTextField(
                        controller: _emailController,
                        label: 'E-posta',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        enabled: false,
                      ),

                      const SizedBox(height: 16),

                      AppTextField(
                        controller: _phoneController,
                        label: 'Telefon Numarası',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: Validators.validatePhone,
                        enabled: !isBusy,
                      ),

                      const SizedBox(height: 16),

                      AppTextField(
                        controller: _cityController,
                        label: 'Şehir',
                        prefixIcon: Icons.location_city_outlined,
                        validator: Validators.validateCity,
                        enabled: !isBusy,
                      ),

                      if (authProvider.errorMessage != null) ...[
                        const SizedBox(height: 16),

                        Text(
                          authProvider.errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 14,
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),

                      PrimaryButton(
                        text: 'Değişiklikleri Kaydet',
                        onPressed: isBusy || !_hasChanges ? null : _saveProfile,
                        isLoading: authProvider.isLoading && !_isPickingImage,
                      ),

                      const SizedBox(height: 16),

                      SecondaryButton(
                        text: 'Çıkış Yap',
                        onPressed: isBusy
                            ? null
                            : () async {
                                final canLeave = await _confirmDiscardChanges();

                                if (!mounted || !canLeave) return;

                                await authProvider.signOut();
                              },
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
