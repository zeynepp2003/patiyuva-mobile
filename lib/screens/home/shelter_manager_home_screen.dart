// P-5.7, P-6.8 - Barınak yöneticisi ana ekranı

import 'package:flutter/material.dart';

import '../../providers/animal_management_provider.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/animal_repository.dart';
import '../../repositories/shelter_repository.dart';
import '../../theme/app_colors.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../animals/animal_detail_screen.dart';
import '../animals/animal_management_screen.dart';
import '../animals/animal_form_screen.dart';
import '../../repositories/animal_photo_repository.dart';
import '../animals/animal_photos_screen.dart';
import '../../widgets/animal_photo_url_builder.dart';

class ShelterManagerHomeScreen extends StatefulWidget {
  final AuthProvider authProvider;
  final AnimalRepository animalRepository;
  final ShelterRepository shelterRepository;
  final AnimalPhotoRepository? animalPhotoRepository;
  final VoidCallback onProfile;

  const ShelterManagerHomeScreen({
    super.key,
    required this.authProvider,
    required this.animalRepository,
    required this.shelterRepository,
    this.animalPhotoRepository,
    required this.onProfile,
  });

  @override
  State<ShelterManagerHomeScreen> createState() =>
      _ShelterManagerHomeScreenState();
}

class _ShelterManagerHomeScreenState extends State<ShelterManagerHomeScreen> {
  late final AnimalManagementProvider _provider;

  late Future<String?> _avatarUrl;

  @override
  void initState() {
    super.initState();

    _provider = AnimalManagementProvider(
      widget.animalRepository,
      widget.shelterRepository,
    );

    _avatarUrl = widget.authProvider.getAvatarUrl();

    _provider.initialize();
  }

  @override
  void dispose() {
    _provider.dispose();

    super.dispose();
  }

  // Hayvan detay ekranı

  void _openAnimalDetail(String animalId) {
    if (animalId.trim().isEmpty) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          return AnimalDetailScreen(
            animalId: animalId,
            repository: widget.animalRepository,
            animalPhotoRepository: widget.animalPhotoRepository,
            isManagerView: true,
          );
        },
      ),
    );
  }
  // P-6.9 - Hayvan ekleme ve düzenleme ekranı

  Future<void> _openAnimalForm({
    String? animalId,
    bool openNeedsSection = false,
  }) async {
    final shelter = _provider.selectedShelter;

    if (shelter == null) return;

    if (animalId == null && !_provider.canAddAnimal) {
      return;
    }

    final savedId = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (context) {
          return AnimalFormScreen(
            shelterId: shelter.id,
            animalId: animalId,
            animalRepository: widget.animalRepository,
            shelterRepository: widget.shelterRepository,
            openNeedsSection: openNeedsSection,
            onManagePhotos: widget.animalPhotoRepository == null
                ? null
                : _openAnimalPhotos,
          );
        },
      ),
    );

    if (!mounted || savedId == null) return;

    if (_provider.selectedShelter?.id != shelter.id) return;

    await _provider.refreshAnimals();

    if (!mounted) return;

    if (_provider.selectedShelter?.id != shelter.id) return;

    if (animalId == null && widget.animalPhotoRepository != null) {
      final addPhotos = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            icon: const Icon(
              Icons.add_photo_alternate_rounded,
              color: AppColors.primary,
              size: 42,
            ),
            title: const Text('Fotoğraf eklemek ister misiniz?'),
            content: const Text(
              'Hayvan kaydı başarıyla oluşturuldu. '
              'Şimdi fotoğraf ekleyebilirsiniz.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(false);
                },
                child: const Text('Daha Sonra'),
              ),

              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                },
                child: const Text('Fotoğraf Ekle'),
              ),
            ],
          );
        },
      );

      if (!mounted || addPhotos != true) return;

      await _openAnimalPhotos(savedId);
    }
  }
  // P-6.10 - Hayvan fotoğrafları yönetimi

  Future<void> _openAnimalPhotos(String animalId) async {
    final shelter = _provider.selectedShelter;

    final repository = widget.animalPhotoRepository;

    if (shelter == null || repository == null) return;

    if (animalId.trim().isEmpty) return;

    try {
      final animal = await widget.animalRepository.getAnimalById(animalId);

      if (!mounted) return;

      if (_provider.selectedShelter?.id != shelter.id) {
        return;
      }

      if (animal == null || animal.shelterId != shelter.id) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hayvan kaydı bulunamadı.')),
        );

        return;
      }

      final changed = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (context) {
            return AnimalPhotosScreen(
              animalId: animal.id,
              animalName: animal.name,
              shelterId: shelter.id,
              repository: repository,
            );
          },
        ),
      );

      if (!mounted || changed != true) return;

      if (_provider.selectedShelter?.id != shelter.id) {
        return;
      }

      await _provider.refreshAnimals();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Fotoğraf yönetimi açılamadı. '
            'Lütfen tekrar deneyiniz.',
          ),
        ),
      );
    }
  }
  // Hayvan yönetimi ekranı

  Future<void> _openManagement() async {
    if (!_provider.hasSelectedShelter) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          return ListenableBuilder(
            listenable: _provider,
            builder: (context, child) {
              return AnimalPhotoUrlBuilder(
                repository: widget.animalPhotoRepository,
                paths: _provider.animals.map((data) => data.primaryPhotoPath),
                builder: (urls) {
                  return AnimalManagementScreen(
                    provider: _provider,

                    imageUrlBuilder: (data) {
                      return urls[data.primaryPhotoPath];
                    },

                    onAnimalTap: _openAnimalDetail,

                    onAddAnimal: () {
                      _openAnimalForm();
                    },

                    onEditAnimal: (animalId) {
                      _openAnimalForm(animalId: animalId);
                    },

                    onManagePhotos: widget.animalPhotoRepository == null
                        ? null
                        : _openAnimalPhotos,

                    onEditNeeds: (animalId) {
                      _openAnimalForm(
                        animalId: animalId,
                        openNeedsSection: true,
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );

    if (!mounted) return;

    await _provider.refreshOccupancy();
  }

  // Profil fotoğrafı

  Widget _buildAvatar() {
    const placeholder = Icon(
      Icons.pets_rounded,
      size: 32,
      color: AppColors.primary,
    );

    return Tooltip(
      message: 'Profilimi aç',
      child: Material(
        color: AppColors.lightPink,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: widget.authProvider.isLoading ? null : widget.onProfile,
          child: SizedBox(
            width: 68,
            height: 68,
            child: FutureBuilder<String?>(
              future: _avatarUrl,
              builder: (context, snapshot) {
                final url = snapshot.data;

                if (url == null || url.trim().isEmpty) {
                  return placeholder;
                }

                return Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return placeholder;
                  },
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;

                    return placeholder;
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // Yönetici karşılama alanı

  Widget _buildHeader() {
    final profile = widget.authProvider.currentProfile;

    return Row(
      children: [
        _buildAvatar(),

        const SizedBox(width: 16),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hoş geldin, ${profile?.fullName ?? ''}',
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightSage,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Barınak Yöneticisi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Barınak seçimi

  Widget _buildShelterSelector() {
    return DropdownButtonFormField<String>(
      key: ValueKey(_provider.selectedShelter?.id),
      initialValue: _provider.selectedShelter?.id,
      isExpanded: true,
      dropdownColor: AppColors.surface,
      decoration: InputDecoration(
        labelText: 'Barınak seçimi',
        filled: true,
        fillColor: AppColors.surface,
        prefixIcon: const Icon(
          Icons.home_work_outlined,
          color: AppColors.primary,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
      hint: const Text('Barınak seçiniz'),
      items: _provider.shelters.map((shelter) {
        return DropdownMenuItem<String>(
          value: shelter.id,
          child: Text(shelter.name, overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _provider.selectShelter(value);
        }
      },
    );
  }

  // Barınak bilgileri

  Widget _buildShelterHeader() {
    final shelter = _provider.selectedShelter!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightSage,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.home_work_rounded,
              color: AppColors.primary,
              size: 28,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shelter.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 6),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 17,
                      color: AppColors.primary,
                    ),

                    const SizedBox(width: 4),

                    Expanded(
                      child: Text(
                        shelter.city,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // İstatistik kartı

  Widget _buildStatCard({
    required String title,
    required int value,
    required IconData icon,
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: foreground, size: 26),

          const SizedBox(height: 10),

          Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Kapasite özet kartları

  Widget _buildStatistics() {
    if (_provider.isLoadingOccupancy) {
      return const LoadingView();
    }

    if (_provider.occupancyError != null) {
      return ErrorView(
        message: _provider.occupancyError!,
        onRetry: _provider.refreshOccupancy,
      );
    }

    if (!_provider.hasOccupancy) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);

        final compact = constraints.maxWidth < 300 || textScale > 1.3;

        final width = compact
            ? constraints.maxWidth
            : (constraints.maxWidth - 24) / 3;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: width,
              child: _buildStatCard(
                title: 'Kapasite',
                value: _provider.totalCapacity,
                icon: Icons.home_rounded,
                background: AppColors.lightSage,
                foreground: AppColors.primary,
              ),
            ),

            SizedBox(
              width: width,
              child: _buildStatCard(
                title: 'Hayvan',
                value: _provider.occupancy,
                icon: Icons.pets_rounded,
                background: AppColors.lightPink,
                foreground: AppColors.favorite,
              ),
            ),

            SizedBox(
              width: width,
              child: _buildStatCard(
                title: 'Boş yer',
                value: _provider.availableCapacity,
                icon: Icons.add_home_outlined,
                background: AppColors.lightSage,
                foreground: AppColors.primary,
              ),
            ),
          ],
        );
      },
    );
  }

  // Hayvan yönetimi yönlendirme kartı

  Widget _buildManagementCard() {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: _openManagement,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.lightPink,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.pets_rounded,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),

              const SizedBox(width: 14),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hayvan Yönetimi',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    SizedBox(height: 6),

                    Text(
                      'Barınağındaki dostlarını görüntüle ve yönet.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.primary,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Yönetim paneli içeriği

  Widget _buildDashboard() {
    if (_provider.isInitializing) {
      return const LoadingView(message: 'Barınak bilgileri yükleniyor...');
    }

    if (_provider.initializationError != null) {
      return ErrorView(
        message: _provider.initializationError!,
        onRetry: _provider.initialize,
      );
    }

    if (_provider.hasNoShelters) {
      return EmptyView(
        icon: Icons.home_work_outlined,
        message: 'Henüz bir barınağa atanmadınız.',
        actionText: 'Yenile',
        onAction: _provider.initialize,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_provider.hasMultipleShelters) ...[
          _buildShelterSelector(),

          const SizedBox(height: 20),
        ],

        if (_provider.hasSelectedShelter) ...[
          _buildShelterHeader(),

          const SizedBox(height: 24),

          const Text(
            'Barınak özeti',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 16),

          _buildStatistics(),

          if (_provider.isCapacityFull) ...[
            const SizedBox(height: 12),

            const Text(
              'Barınak kapasitesi dolmuştur.',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          const SizedBox(height: 28),

          const Text(
            'Yönetim işlemleri',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 16),

          _buildManagementCard(),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([_provider, widget.authProvider]),
          builder: (context, child) {
            final authProvider = widget.authProvider;

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _provider.initialize,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),

                    const SizedBox(height: 28),

                    _buildDashboard(),

                    const SizedBox(height: 32),

                    PrimaryButton(
                      text: 'Profilim',
                      onPressed: authProvider.isLoading
                          ? null
                          : widget.onProfile,
                    ),

                    const SizedBox(height: 14),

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

                    const SizedBox(height: 12),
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
