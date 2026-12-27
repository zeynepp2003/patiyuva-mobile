// P-5.7, P-6.5 - Standart kullanıcı ana sayfası

import 'package:flutter/material.dart';

import '../../models/animal_card_data.dart';
import '../../providers/animal_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/animal_card.dart';
import '../../widgets/animal_category_chip.dart';
import '../../widgets/compatibility_banner.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

typedef ExploreCallback = void Function(
  String query,
  AnimalCategory category,
  bool openFilters,
);

class UserHomeScreen extends StatefulWidget {
  final AuthProvider authProvider;
  final AnimalProvider animalProvider;

  // P-7.4 - Favori durum yönetimi
  final FavoriteProvider? favoriteProvider;
  final VoidCallback onProfile;
  final VoidCallback? onNotifications;
  final VoidCallback? onStartTest;

  final ExploreCallback? onExplore;
  final ValueChanged<String>? onAnimalTap;

  final String? Function(AnimalCardData data)? imageUrlBuilder;

  const UserHomeScreen({
    super.key,
    required this.authProvider,
    required this.onProfile,
    required this.animalProvider,
    this.favoriteProvider,
    this.onNotifications,
    this.onStartTest,
    this.onExplore,
    this.onAnimalTap,
    this.imageUrlBuilder,
  });

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  Future<String?>? _avatarFuture;
  String? _avatarPath;
  String? _profileId;

  @override
  void initState() {
    super.initState();

    widget.authProvider.addListener(_handleAuthChange);

    _updateAvatar();
    _loadInitialData();
  }

  @override
  void didUpdateWidget(covariant UserHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.authProvider != widget.authProvider) {
      oldWidget.authProvider.removeListener(_handleAuthChange);

      widget.authProvider.addListener(_handleAuthChange);

      _avatarPath = null;
      _profileId = null;
      _avatarFuture = null;

      _updateAvatar();
    }

    if (oldWidget.animalProvider != widget.animalProvider) {
      _loadInitialData();
    }
  }

  void _loadInitialData() {
    final provider = widget.animalProvider;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (provider != widget.animalProvider) return;

      provider.loadRecentAnimals();
    });
  }

  void _handleAuthChange() {
    if (!mounted) return;

    setState(() {
      _updateAvatar();
    });
  }

  void _updateAvatar() {
    final profile = widget.authProvider.currentProfile;

    final newPath = profile?.avatarUrl;
    final newProfileId = profile?.id;

    if (_avatarPath == newPath && _profileId == newProfileId) {
      return;
    }

    _avatarPath = newPath;
    _profileId = newProfileId;

    if (newPath == null || newPath.trim().isEmpty) {
      _avatarFuture = null;
      return;
    }

    _avatarFuture = widget.authProvider.getAvatarUrl();
  }

  String get _greeting {
    final fullName = widget.authProvider.currentProfile?.fullName.trim() ?? '';

    if (fullName.isEmpty) {
      return 'Merhaba!';
    }

    final firstName = fullName.split(RegExp(r'\s+')).first;

    return 'Merhaba, $firstName!';
  }

  void _openExplore({bool openFilters = false, bool includeSearch = true}) {
    FocusScope.of(context).unfocus();

    widget.onExplore?.call(
      includeSearch ? _searchController.text.trim() : '',
      widget.animalProvider.selectedCategory,
      openFilters,
    );
  }

  Future<void> _refresh() async {
    await widget.animalProvider.refreshRecentAnimals();
  }

  @override
  void dispose() {
    widget.authProvider.removeListener(_handleAuthChange);

    _searchController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.animalProvider;

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: _refresh,
          child: CustomScrollView(
            key: const PageStorageKey<String>('user-home-scroll'),
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: _buildWelcomeSection(),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: _buildSearchSection(),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: _buildCategories(provider),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: CompatibilityBanner(onStartTest: widget.onStartTest),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                  child: _buildRecentHeader(),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                sliver: ListenableBuilder(
                  listenable: provider,
                  builder: (context, child) {
                    return _buildRecentAnimals(provider);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Kullanıcı karşılama alanı

  Widget _buildWelcomeSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildProfileAvatar(),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _greeting,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Bugün yeni bir dostla tanış.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        _buildNotificationButton(),
      ],
    );
  }

  // Profil fotoğrafı

  Widget _buildProfileAvatar() {
    return Semantics(
      button: true,
      label: 'Profilimi aç',
      child: Tooltip(
        message: 'Profilim',
        child: Material(
          color: AppColors.lightPink,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onProfile,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 52,
              height: 52,
              child: FutureBuilder<String?>(
                key: ValueKey(_avatarPath),
                future: _avatarFuture,
                builder: (context, snapshot) {
                  final url = snapshot.data;

                  if (url == null || url.trim().isEmpty || snapshot.hasError) {
                    return _buildAvatarPlaceholder();
                  }

                  return Image.network(
                    url,
                    fit: BoxFit.cover,
                    width: 52,
                    height: 52,
                    excludeFromSemantics: true,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildAvatarPlaceholder();
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarPlaceholder() {
    return const Center(
      child: Icon(Icons.pets_rounded, size: 28, color: AppColors.primary),
    );
  }

  // Bildirim butonu

  Widget _buildNotificationButton() {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: 'Bildirimler',
        onPressed: widget.onNotifications,
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        icon: const Icon(
          Icons.notifications_none_rounded,
          color: AppColors.primary,
          size: 26,
        ),
      ),
    );
  }

  // Arama ve filtreleme alanı

  Widget _buildSearchSection() {
    return Row(
      children: [
        Expanded(
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _searchController,
            builder: (context, value, child) {
              return TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _openExplore(),
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Hayvan ara...',
                  hintStyle: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  suffixIcon: value.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Aramayı temizle',
                          onPressed: _searchController.clear,
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                        ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 17,
                  ),
                  border: _searchBorder(AppColors.border),
                  enabledBorder: _searchBorder(AppColors.border),
                  focusedBorder: _searchBorder(AppColors.primary),
                ),
              );
            },
          ),
        ),

        const SizedBox(width: 12),

        SizedBox(
          width: 56,
          height: 56,
          child: Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: IconButton(
              tooltip: 'Filtrele',
              onPressed: () => _openExplore(openFilters: true),
              icon: const Icon(
                Icons.tune_rounded,
                size: 26,
                color: AppColors.surface,
              ),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _searchBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: 1),
    );
  }

  // Hayvan kategorileri

  Widget _buildCategories(AnimalProvider provider) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, child) {
        return SingleChildScrollView(
          key: const PageStorageKey<String>('home-animal-categories'),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Row(
            children: [
              for (final category in AnimalCategory.values) ...[
                AnimalCategoryChip(
                  category: category,
                  isSelected: provider.selectedCategory == category,
                  onTap: () {
                    provider.selectCategory(category);
                  },
                ),

                if (category != AnimalCategory.values.last)
                  const SizedBox(width: 10),
              ],
            ],
          ),
        );
      },
    );
  }

  // Son eklenenler başlığı

  Widget _buildRecentHeader() {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        const Text(
          'Son eklenenler',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),

        TextButton(
          onPressed: () => _openExplore(includeSearch: false),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          ),
          child: const Text(
            'Tümünü gör',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  // Hayvan listesi ve veri durumları

  Widget _buildRecentAnimals(AnimalProvider provider) {
    if (provider.isLoadingRecent) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: LoadingView(message: 'Dostlarımız yükleniyor...'),
        ),
      );
    }

    final error = provider.recentError;

    if (error != null) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: ErrorView(
            message: error,
            onRetry: () {
              provider.loadRecentAnimals(forceRefresh: true);
            },
          ),
        ),
      );
    }

    final animals = provider.recentAnimals.take(6).toList(growable: false);

    if (animals.isEmpty) {
      final isAll = provider.selectedCategory == AnimalCategory.all;

      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: EmptyView(
            message: isAll
                ? 'Henüz sahiplendirilmeyi bekleyen bir dost bulunmuyor.'
                : 'Bu kategoride henüz bir dost bulunmuyor.',
            icon: Icons.pets_rounded,
          ),
        ),
      );
    }

    return _buildAnimalGrid(animals);
  }

  // Ekran genişliğine uyumlu kart yerleşimi

  Widget _buildAnimalGrid(List<AnimalCardData> animals) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;

        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

        final int columnCount;

        if (width < 300 || textScale > 1.6) {
          columnCount = 1;
        } else if (width >= 680 && textScale <= 1.3) {
          columnCount = 3;
        } else {
          columnCount = 2;
        }

        final rowCount = (animals.length / columnCount).ceil();

        return SliverList(
          delegate: SliverChildBuilderDelegate((context, rowIndex) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: rowIndex == rowCount - 1 ? 0 : 16,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int column = 0; column < columnCount; column++) ...[
                    if (column > 0) const SizedBox(width: 12),

                    Expanded(
                      child: _buildGridItem(
                        animals,
                        rowIndex * columnCount + column,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }, childCount: rowCount),
        );
      },
    );
  }

  Widget _buildGridItem(List<AnimalCardData> animals, int index) {
    if (index >= animals.length) {
      return const SizedBox.shrink();
    }

    final data = animals[index];

    return FavoriteAnimalCard(
      key: ValueKey('favorite-card-${data.animal.id}'),
      favoriteProvider: widget.favoriteProvider,
      data: data,
      imageUrl: widget.imageUrlBuilder?.call(data),
      onTap: () {
        widget.onAnimalTap?.call(data.animal.id);
      },
    );
  }
}
