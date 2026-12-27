// P-7.5 - Favorilerim ekranı

import 'package:flutter/material.dart';

import '../../models/animal_card_data.dart';
import '../../providers/favorite_provider.dart';
import '../../repositories/animal_photo_repository.dart';
import '../../theme/app_colors.dart';
import '../../widgets/animal_card.dart';
import '../../widgets/animal_photo_url_builder.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/primary_button.dart';

class FavoritesScreen extends StatefulWidget {
  final FavoriteProvider favoriteProvider;
  final AnimalPhotoRepository? animalPhotoRepository;
  final ValueChanged<String> onAnimalTap;
  final VoidCallback onExplore;

  const FavoritesScreen({
    super.key,
    required this.favoriteProvider,
    required this.onAnimalTap,
    required this.onExplore,
    this.animalPhotoRepository,
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final ScrollController _scrollController = ScrollController();

  FavoriteProvider get provider => widget.favoriteProvider;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_handleScroll);
    _scheduleLoad();
  }

  void _scheduleLoad() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final current = provider;

      if (!current.isInitialized) {
        await current.initialize();
      }

      if (!mounted || current != provider) return;

      await current.loadFavorites();
    });
  }

  @override
  void didUpdateWidget(covariant FavoritesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.favoriteProvider != widget.favoriteProvider) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }

      _scheduleLoad();
    }
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 300 &&
        provider.hasMore &&
        !provider.isLoadingMore &&
        !provider.isRefreshing &&
        provider.loadMoreError == null) {
      provider.loadMoreFavorites();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: provider,
        builder: (context, child) {
          return Column(
            children: [
              _buildHeader(),

              Expanded(child: _buildContent()),
            ],
          );
        },
      ),
    );
  }

  // Başlık ve favori sayısı

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Favorilerim',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          const SizedBox(width: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.lightPink,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.favorite_rounded,
                  color: AppColors.favorite,
                  size: 20,
                ),

                const SizedBox(width: 6),

                Text(
                  '${provider.favoriteCount}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Yükleme, hata ve liste durumları

  Widget _buildContent() {
    final animals = provider.favoriteAnimals;

    if (animals.isEmpty &&
        (provider.isLoading ||
            provider.isInitializing ||
            provider.isRefreshing ||
            (provider.currentPage == 0 && provider.errorMessage == null))) {
      return const LoadingView(message: 'Favorilerin yükleniyor...');
    }

    if (provider.errorMessage != null && animals.isEmpty) {
      return ErrorView(
        message: 'Favorilerin yüklenemedi. Lütfen tekrar dene.',
        onRetry: provider.refreshFavorites,
      );
    }

    if (animals.isEmpty) {
      return _buildEmptyState();
    }

    return AnimalPhotoUrlBuilder(
      repository: widget.animalPhotoRepository,
      paths: animals
          .map((item) => item.primaryPhotoPath)
          .whereType<String>()
          .where((path) => path.trim().isNotEmpty)
          .toSet(),
      builder: (urls) {
        return _buildList(animals, urls);
      },
    );
  }

  // Favori hayvanların listelenmesi

  Widget _buildList(List<AnimalCardData> animals, Map<String, String> urls) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;

        final columns = width < 360 || scale > 1.3
            ? 1
            : width >= 700
            ? ((width - 28) / 210).floor().clamp(2, 6).toInt()
            : 2;

        final rowCount = (animals.length / columns).ceil();

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: provider.refreshFavorites,
          child: ListView.builder(
            key: const PageStorageKey('favorites-list'),
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            itemCount: rowCount + 2,
            itemBuilder: (context, index) {
              if (index == 0) {
                if (provider.errorMessage == null) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      const Text(
                        'Favorilerin yenilenemedi.',
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: provider.refreshFavorites,
                        child: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                );
              }

              if (index == rowCount + 1) {
                return _buildFooter();
              }

              final start = (index - 1) * columns;

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < columns; i++) ...[
                      if (i > 0) const SizedBox(width: 12),

                      Expanded(
                        child: start + i < animals.length
                            ? _buildCard(animals[start + i], urls)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // Ortak hayvan kartı

  Widget _buildCard(AnimalCardData data, Map<String, String> urls) {
    final id = data.animal.id;
    final adopted = data.animal.status == 'adopted';

    return Column(
      key: ValueKey(id),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimalCard(
          data: data,
          imageUrl: urls[data.primaryPhotoPath],
          isFavorite: provider.isFavorite(id),
          isFavoriteLoading: provider.isProcessing(id),
          onFavoriteTap: () {
            handleFavoriteToggle(context, provider, id);
          },
          onTap: () {
            widget.onAnimalTap(id);
          },
        ),

        if (adopted) ...[
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.lightSage,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Sahiplendirildi',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ],
    );
  }

  // Sayfalama durumları

  Widget _buildFooter() {
    if (provider.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    if (provider.loadMoreError != null) {
      return Column(
        children: [
          const Text(
            'Diğer favoriler yüklenemedi.',
            textAlign: TextAlign.center,
          ),

          TextButton(
            onPressed: provider.loadMoreFavorites,
            child: const Text('Tekrar Dene'),
          ),
        ],
      );
    }

    if (provider.hasMore) {
      return TextButton(
        onPressed: provider.loadMoreFavorites,
        child: const Text('Daha fazla göster'),
      );
    }

    return const SizedBox.shrink();
  }

  // Favori bulunmadığında gösterilecek ekran

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: provider.refreshFavorites,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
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
                        child: const Icon(
                          Icons.favorite_border_rounded,
                          size: 48,
                          color: AppColors.favorite,
                        ),
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Henüz favorilerine eklediğin bir hayvan yok.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'Beğendiğin dostların kalp simgesine dokunarak '
                        'onları favorilerine ekleyebilirsin.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),

                      const SizedBox(height: 28),

                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 340),
                        child: PrimaryButton(
                          text: 'Hayvanları Keşfet',
                          onPressed: widget.onExplore,
                        ),
                      ),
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
