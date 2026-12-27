// P-6.6 - Hayvan keşfet ve filtreleme ekranı

import 'package:flutter/material.dart';

import '../../models/animal_card_data.dart';
import '../../providers/animal_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/animal_card.dart';
import '../../widgets/animal_category_chip.dart';
import '../../widgets/animal_filter_sheet.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class AnimalExploreScreen extends StatefulWidget {
  final AnimalProvider animalProvider;

  // P-7.4 - Favori durum yönetimi
  final FavoriteProvider? favoriteProvider;

  final String initialQuery;
  final AnimalCategory initialCategory;
  final bool openFilters;
  final int requestId;

  final VoidCallback? onNotifications;
  final ValueChanged<String>? onAnimalTap;

  final String? Function(AnimalCardData data)? imageUrlBuilder;

  const AnimalExploreScreen({
    super.key,
    required this.animalProvider,
    this.favoriteProvider,
    this.initialQuery = '',
    this.initialCategory = AnimalCategory.all,
    this.openFilters = false,
    this.requestId = 0,
    this.onNotifications,
    this.onAnimalTap,
    this.imageUrlBuilder,
  });

  @override
  State<AnimalExploreScreen> createState() => _AnimalExploreScreenState();
}

class _AnimalExploreScreenState extends State<AnimalExploreScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  bool _isFilterSheetOpen = false;
  bool _isInitializing = true;

  int _initializationId = 0;

  AnimalProvider get _provider => widget.animalProvider;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_handleScroll);

    _searchController.text = widget.requestId == 0
        ? _provider.searchQuery
        : widget.initialQuery;

    _scheduleInitialization();
  }

  @override
  void didUpdateWidget(covariant AnimalExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    final providerChanged = oldWidget.animalProvider != widget.animalProvider;

    final requestChanged = oldWidget.requestId != widget.requestId;

    if (providerChanged || requestChanged) {
      _isInitializing = true;

      _scheduleInitialization();
    }
  }

  void _scheduleInitialization() {
    final id = ++_initializationId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (id != _initializationId) return;

      _initialize(id);
    });
  }

  Future<void> _initialize(int id) async {
    final provider = _provider;

    final fromHome = widget.requestId > 0;

    if (fromHome) {
      _scrollToTop();

      _searchController.text = widget.initialQuery;
    } else {
      _searchController.text = provider.searchQuery;
    }

    await provider.loadAnimalTypes();

    if (!mounted || id != _initializationId) return;

    if (provider.typesError != null) {
      setState(() {
        _isInitializing = false;
      });

      return;
    }

    if (fromHome) {
      provider.setSearchQuery(widget.initialQuery);

      final category = widget.initialCategory;

      final typeIds = _categoryIds(category);

      await provider.applyFilters(animalTypeIds: typeIds, category: category);
    } else {
      await provider.loadAnimals();
    }

    if (!mounted || id != _initializationId) return;

    setState(() {
      _isInitializing = false;
    });

    if (widget.openFilters) {
      await _openFilterSheet();
    }

    _checkPagination();
  }

  // Kategoriye karşılık gelen gerçek tür kimlikleri

  List<int>? _categoryIds(AnimalCategory category) {
    final types = _provider.animalTypes;

    switch (category) {
      case AnimalCategory.all:
        return null;

      case AnimalCategory.cat:
        return types
            .where((type) => type.name == 'Kedi')
            .map((type) => type.id)
            .toList();

      case AnimalCategory.dog:
        return types
            .where((type) => type.name == 'Köpek')
            .map((type) => type.id)
            .toList();

      case AnimalCategory.other:
        return types
            .where((type) => type.name != 'Kedi' && type.name != 'Köpek')
            .map((type) => type.id)
            .toList();
    }
  }

  // Kaydırma ve sayfalama

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.offset == 0) return;

    _scrollController.jumpTo(0);
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;

    if (_isInitializing) return;

    if (_provider.loadMoreError != null) return;

    if (!_provider.hasMore) return;

    final remaining = _scrollController.position.extentAfter;

    if (remaining <= 300) {
      _provider.loadMoreAnimals();
    }
  }

  void _checkPagination() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _handleScroll();
    });
  }

  // Arama işlemleri

  void _handleSearchChanged(String value) {
    _provider.setSearchQuery(value);

    _scrollToTop();
  }

  Future<void> _submitSearch(String value) async {
    FocusScope.of(context).unfocus();

    _provider.setSearchQuery(value);

    _scrollToTop();

    await _provider.submitSearch();
  }

  Future<void> _clearSearch() async {
    _searchController.clear();

    _provider.setSearchQuery('');

    _scrollToTop();

    await _provider.submitSearch();
  }

  // Kategori seçimi

  Future<void> _selectCategory(AnimalCategory category) async {
    FocusScope.of(context).unfocus();

    _scrollToTop();

    await _provider.selectExploreCategory(category);
  }

  // Filtre paneli

  Future<void> _openFilterSheet() async {
    if (_isFilterSheetOpen) return;

    _isFilterSheetOpen = true;

    FocusScope.of(context).unfocus();

    final provider = _provider;

    try {
      await provider.loadAnimalTypes();

      if (!mounted) return;

      if (provider != _provider) return;

      if (provider.typesError != null) {
        return;
      }

      final result = await AnimalFilterSheet.show(
        context: context,
        animalProvider: provider,
      );

      if (!mounted) return;

      if (result == null) return;

      if (provider != _provider) return;

      _scrollToTop();

      await provider.applyFilters(
        animalTypeIds: result.animalTypeIds,
        category: result.category,
        minAge: result.minAge,
        maxAge: result.maxAge,
        gender: result.gender,
      );
    } finally {
      _isFilterSheetOpen = false;
    }
  }

  // Tüm arama ve filtreleri sıfırlama

  Future<void> _resetSearchAndFilters() async {
    FocusScope.of(context).unfocus();

    _searchController.clear();

    _scrollToTop();

    await _provider.resetSearchAndFilters();
  }

  Future<void> _refresh() async {
    await _provider.refreshAnimals();
  }

  Future<void> _retry() async {
    if (_provider.typesError != null) {
      setState(() {
        _isInitializing = true;
      });

      _scheduleInitialization();

      return;
    }

    await _provider.loadAnimals(forceRefresh: true);
  }

  @override
  void dispose() {
    _initializationId++;

    _scrollController.removeListener(_handleScroll);

    _scrollController.dispose();
    _searchController.dispose();

    super.dispose();
  }

  // Keşfet başlığı

  Widget _buildHeader() {
    return Row(
      children: [
        const Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  'Keşfet',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              SizedBox(width: 10),

              Icon(Icons.pets_rounded, size: 24, color: AppColors.primary),
            ],
          ),
        ),

        Material(
          color: AppColors.surface,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: 'Bildirimler',
            onPressed: widget.onNotifications,
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.primary,
              size: 26,
            ),
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          ),
        ),
      ],
    );
  }

  // Arama alanı

  Widget _buildSearchField() {
    return Expanded(
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _searchController,
        builder: (context, value, child) {
          return TextField(
            controller: _searchController,
            enabled: !_isInitializing,
            textInputAction: TextInputAction.search,
            onChanged: _handleSearchChanged,
            onSubmitted: _submitSearch,
            style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Hayvan ara...',
              hintStyle: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
              filled: true,
              fillColor: AppColors.lightSage,
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.primary,
                size: 24,
              ),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Aramayı temizle',
                      onPressed: _clearSearch,
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 21,
                        color: AppColors.primary,
                      ),
                    ),
              constraints: const BoxConstraints(minHeight: 56),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Aktif filtre göstergesi

  Widget _buildFilterButton() {
    final count = _provider.activeFilterCount;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
          child: IconButton(
            tooltip: 'Filtrele',
            onPressed: _isInitializing ? null : _openFilterSheet,
            constraints: const BoxConstraints.tightFor(width: 56, height: 56),
            icon: const Icon(Icons.tune_rounded, color: Colors.white, size: 26),
          ),
        ),

        if (count > 0)
          Positioned(
            top: -5,
            right: -5,
            child: IgnorePointer(
              child: Semantics(
                label: '$count aktif filtre',
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 23,
                    minHeight: 23,
                  ),
                  padding: const EdgeInsets.all(3),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.favorite,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.background, width: 2),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSearchSection() {
    return Row(
      children: [
        _buildSearchField(),

        const SizedBox(width: 12),

        _buildFilterButton(),
      ],
    );
  }

  // Hayvan kategorileri

  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final category in AnimalCategory.values)
            Padding(
              padding: EdgeInsets.only(
                right: category == AnimalCategory.other ? 0 : 10,
              ),
              child: AnimalCategoryChip(
                category: category,
                isSelected:
                    _provider.exploreCategory == category &&
                    (category != AnimalCategory.all ||
                        _provider.selectedTypeIds == null),
                onTap: () {
                  if (_isInitializing) return;

                  _selectCategory(category);
                },
              ),
            ),
        ],
      ),
    );
  }

  // Sonuç başlığı

  Widget _buildResultsHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Dostlarımız',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),

        const SizedBox(width: 8),

        if (!_isInitializing &&
            !_provider.isLoadingAnimals &&
            _provider.animalsError == null &&
            _provider.typesError == null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.lightPink,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_provider.totalCount} sonuç',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.favorite,
              ),
            ),
          ),
      ],
    );
  }

  // Hayvan kartlarının sütun sayısı

  int _columnCount(double availableWidth, double textScale) {
    if (availableWidth < 300 || textScale > 1.6) {
      return 1;
    }

    if (availableWidth >= 680 && textScale <= 1.3) {
      return 3;
    }

    return 2;
  }

  Widget _buildAnimalList() {
    final animals = _provider.animals;

    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final columns = _columnCount(constraints.crossAxisExtent, textScale);

          final rowCount = (animals.length / columns).ceil();

          return SliverList(
            delegate: SliverChildBuilderDelegate((context, rowIndex) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int column = 0; column < columns; column++) ...[
                      if (column > 0) const SizedBox(width: 12),

                      Expanded(
                        child: _buildAnimalAt(
                          animals,
                          rowIndex * columns + column,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }, childCount: rowCount),
          );
        },
      ),
    );
  }

  Widget _buildAnimalAt(List<AnimalCardData> animals, int index) {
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

  // Boş sonuç görünümü

  Widget _buildEmptyState() {
    final filtered =
        _provider.searchQuery.isNotEmpty || _provider.hasActiveFilters;

    return EmptyView(
      message: filtered
          ? 'Aradığın kriterlere uygun bir dost bulunamadı.'
          : 'Henüz sahiplendirilmeyi bekleyen bir dost bulunmuyor.',
      icon: Icons.pets_rounded,
      actionText: filtered ? 'Arama ve filtreleri temizle' : null,
      onAction: filtered ? _resetSearchAndFilters : null,
    );
  }

  // İlk yükleme, hata ve veri durumları

  Widget _buildContent() {
    if (_isInitializing || _provider.isLoadingAnimals) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: LoadingView(),
      );
    }

    final error = _provider.typesError ?? _provider.animalsError;

    if (error != null) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorView(message: error, onRetry: _retry),
      );
    }

    if (_provider.animals.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _buildEmptyState(),
      );
    }

    return _buildAnimalList();
  }

  // Sonraki sayfanın yüklenmesi

  Widget _buildPaginationFooter() {
    if (_provider.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 3,
          ),
        ),
      );
    }

    final error = _provider.loadMoreError;

    if (error != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          children: [
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.error),
            ),

            const SizedBox(height: 8),

            TextButton.icon(
              onPressed: _provider.loadMoreAnimals,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    if (_provider.hasMore) {
      return Center(
        child: TextButton(
          onPressed: _provider.loadMoreAnimals,
          child: const Text('Daha fazla göster'),
        ),
      );
    }

    return const SizedBox(height: 16);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: _provider,
        builder: (context, child) {
          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: _refresh,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),

                        const SizedBox(height: 24),

                        _buildSearchSection(),

                        const SizedBox(height: 24),

                        _buildCategories(),

                        const SizedBox(height: 28),

                        _buildResultsHeader(),
                      ],
                    ),
                  ),
                ),

                _buildContent(),

                if (_provider.animals.isNotEmpty &&
                    !_provider.isLoadingAnimals &&
                    !_isInitializing &&
                    _provider.animalsError == null &&
                    _provider.typesError == null)
                  SliverToBoxAdapter(child: _buildPaginationFooter()),
              ],
            ),
          );
        },
      ),
    );
  }
}
