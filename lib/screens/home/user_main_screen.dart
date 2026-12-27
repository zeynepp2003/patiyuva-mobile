// P-6.5 - Standart kullanıcı navigasyonu ve sekme yönetimi

import 'package:flutter/material.dart';

import '../../providers/animal_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/user_bottom_navigation.dart';
import '../../widgets/animal_card.dart';
import '../animals/animal_detail_screen.dart';
import '../animals/animal_explore_screen.dart';
import '../profile/profile_screen.dart';
import 'user_home_screen.dart';
import '../favorites/favorites_screen.dart';
import '../../repositories/animal_photo_repository.dart';
import '../../widgets/animal_photo_url_builder.dart';

class UserMainScreen extends StatefulWidget {
  final AuthProvider authProvider;
  final AnimalProvider animalProvider;

  // P-7.4 - Ortak favori durum yönetimi
  final FavoriteProvider? favoriteProvider;
  final AnimalPhotoRepository? animalPhotoRepository;

  const UserMainScreen({
    super.key,
    required this.authProvider,
    required this.animalProvider,
    this.favoriteProvider,
    this.animalPhotoRepository,
  });

  @override
  State<UserMainScreen> createState() => _UserMainScreenState();
}

class _UserMainScreenState extends State<UserMainScreen> {
  final GlobalKey<ProfileScreenState> _profileKey =
      GlobalKey<ProfileScreenState>();
  int _selectedIndex = 0;
  int _previousIndex = 0;

  final Set<int> _visitedTabs = {0};

  String _exploreQuery = '';
  AnimalCategory _exploreCategory = AnimalCategory.all;
  bool _openFilters = false;
  int _exploreRequestId = 0;
  Future<void> _selectTab(int index) async {
    if (index < 0 || index > 4) return;

    if (_selectedIndex == index) return;

    FocusScope.of(context).unfocus();

    if (_selectedIndex == 4) {
      final profileState = _profileKey.currentState;

      if (profileState == null) return;

      final canLeave = await profileState.canLeaveProfile();

      if (!mounted || !canLeave) return;

      if (_selectedIndex != 4) return;
    }

    _changeTab(index);
  }

  void _changeTab(int index) {
    if (!mounted) return;

    setState(() {
      if (_selectedIndex == 4 && index != 4) {
        _visitedTabs.remove(4);
      }

      if (index == 4) {
        _previousIndex = _selectedIndex;
      }

      _selectedIndex = index;
      _visitedTabs.add(index);
    });
  }

  void _openProfile() {
    _selectTab(4);
  }

  void _closeProfile() {
    _changeTab(_previousIndex);
  }

  void _openExplore(String query, AnimalCategory category, bool openFilters) {
    FocusScope.of(context).unfocus();

    setState(() {
      _exploreQuery = query;
      _exploreCategory = category;
      _openFilters = openFilters;

      _exploreRequestId++;

      _selectedIndex = 1;
      _visitedTabs.add(1);
    });
  }

  // P-7.4 - Hayvan detay ve favori bağlantısı

  void _openAnimalDetail(String animalId) {
    final id = animalId.trim();

    if (id.isEmpty) return;

    FocusScope.of(context).unfocus();

    final favorites = widget.favoriteProvider;
    final repository = widget.animalProvider.repository;
    final photoRepository = widget.animalPhotoRepository;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          if (favorites == null) {
            return AnimalDetailScreen(
              animalId: id,
              repository: repository,
              animalPhotoRepository: photoRepository,
            );
          }

          return ListenableBuilder(
            listenable: favorites,
            builder: (context, child) {
              return AnimalDetailScreen(
                key: ValueKey(id),
                animalId: id,
                repository: repository,
                animalPhotoRepository: photoRepository,
                isFavorite: favorites.isFavorite(id),
                isFavoriteLoading:
                    favorites.isInitializing || favorites.isProcessing(id),
                onFavoriteTap: (selectedId) {
                  handleFavoriteToggle(context, favorites, selectedId);
                },
              );
            },
          );
        },
      ),
    );
  }

  void _openNotifications() {
    _showInformation('Bildirimler özelliği geliştirme aşamasındadır.');
  }

  void _openCompatibilityTest() {
    _showInformation('Uyumluluk testi geliştirme aşamasındadır.');
  }

  void _showInformation(String message) {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void _handleBack() {
    if (_selectedIndex == 4) return;

    if (_selectedIndex != 0) {
      _selectTab(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: ListenableBuilder(
          listenable: widget.animalProvider,
          builder: (context, child) {
            final provider = widget.animalProvider;

            return AnimalPhotoUrlBuilder(
              repository: widget.animalPhotoRepository,
              paths: [
                ...provider.recentAnimals.map((data) => data.primaryPhotoPath),
                ...provider.animals.map((data) => data.primaryPhotoPath),
              ],
              builder: (urls) {
                return IndexedStack(
                  index: _selectedIndex,
                  children: List.generate(5, (index) {
                    if (!_visitedTabs.contains(index)) {
                      return const SizedBox.shrink();
                    }

                    return TickerMode(
                      enabled: index == _selectedIndex,
                      child: _buildTab(index, urls),
                    );
                  }),
                );
              },
            );
          },
        ),
        bottomNavigationBar: UserBottomNavigation(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectTab,
        ),
      ),
    );
  }

  Widget _buildTab(int index, Map<String, String> urls) {
    switch (index) {
      case 0:
        return UserHomeScreen(
          authProvider: widget.authProvider,
          animalProvider: widget.animalProvider,
          favoriteProvider: widget.favoriteProvider,
          onProfile: _openProfile,
          onNotifications: _openNotifications,
          onStartTest: _openCompatibilityTest,
          onExplore: _openExplore,
          onAnimalTap: _openAnimalDetail,
          imageUrlBuilder: (data) {
            return urls[data.primaryPhotoPath];
          },
        );

      case 1:
        return AnimalExploreScreen(
          animalProvider: widget.animalProvider,
          favoriteProvider: widget.favoriteProvider,
          initialQuery: _exploreQuery,
          initialCategory: _exploreCategory,
          openFilters: _openFilters,
          requestId: _exploreRequestId,
          onNotifications: _openNotifications,
          onAnimalTap: _openAnimalDetail,
          imageUrlBuilder: (data) {
            return urls[data.primaryPhotoPath];
          },
        );

      case 2:
        final favorites = widget.favoriteProvider;

        if (favorites != null) {
          return FavoritesScreen(
            favoriteProvider: favorites,
            animalPhotoRepository: widget.animalPhotoRepository,
            onAnimalTap: _openAnimalDetail,
            onExplore: () {
              _selectTab(1);
            },
          );
        }
        return const _TemporaryTab(
          icon: Icons.favorite_outline_rounded,
          title: 'Favorilerim',
          description:
              'Favorilerine eklediğin dostlarını burada görebileceksin.',
        );

      case 3:
        return const _TemporaryTab(
          icon: Icons.assignment_outlined,
          title: 'Başvurularım',
          description:
              'Sahiplendirme başvurularını burada takip edebileceksin.',
        );

      case 4:
        return ProfileScreen(
          key: _profileKey,
          authProvider: widget.authProvider,
          onBack: _closeProfile,
        );

      default:
        return const SizedBox.shrink();
    }
  }
}

// Henüz geliştirilmemiş modüller için geçici görünüm

class _TemporaryTab extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _TemporaryTab({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  color: AppColors.lightPink,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 48, color: AppColors.primary),
              ),

              const SizedBox(height: 24),

              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
