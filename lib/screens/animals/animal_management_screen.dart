// P-6.8 - S-18 Hayvan Yönetimi ekranı

import 'package:flutter/material.dart';

import '../../models/animal_card_data.dart';
import '../../providers/animal_management_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/animal_management_card.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../repositories/animal_repository.dart';
import '../../widgets/animal_delete_dialog.dart';

class AnimalManagementScreen extends StatefulWidget {
  final AnimalManagementProvider provider;

  final ValueChanged<String> onAnimalTap;

  final VoidCallback? onAddAnimal;
  final ValueChanged<String>? onEditAnimal;
  final ValueChanged<String>? onManagePhotos;
  final ValueChanged<String>? onEditNeeds;
  final ValueChanged<String>? onDeleteAnimal;

  final String? Function(AnimalCardData data)? imageUrlBuilder;

  const AnimalManagementScreen({
    super.key,
    required this.provider,
    required this.onAnimalTap,
    this.onAddAnimal,
    this.onEditAnimal,
    this.onManagePhotos,
    this.onEditNeeds,
    this.onDeleteAnimal,
    this.imageUrlBuilder,
  });

  @override
  State<AnimalManagementScreen> createState() => _AnimalManagementScreenState();
}

class _AnimalManagementScreenState extends State<AnimalManagementScreen> {
  late final TextEditingController _searchController;

  AnimalManagementProvider get provider => widget.provider;
  // P-6.11 - Hayvan silme işlemleri

  bool _deletionFlowActive = false;

  void _showDeletionMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.error : AppColors.primary,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  // Fotoğrafı bulunan hayvanlar için bilgilendirme

  Future<void> _showPhotoDeletionWarning(String animalId) async {
    final managePhotos = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          scrollable: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: const Icon(
            Icons.photo_library_outlined,
            size: 40,
            color: AppColors.primary,
          ),
          title: const Text(
            'Kayıtlı fotoğraflar var',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'Bu hayvanın kayıtlı fotoğrafları bulunmaktadır. '
            'Öncelikle fotoğrafları kaldırınız.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Vazgeç'),
            ),

            if (widget.onManagePhotos != null)
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                },
                child: const Text('Fotoğrafları Yönet'),
              ),
          ],
        );
      },
    );

    if (!mounted || managePhotos != true) return;

    if (provider.deletionAnimalId != animalId) return;

    widget.onManagePhotos?.call(animalId);
  }

  // Silme uygunluğu ve kullanıcı onayı

  Future<void> _handleDeleteAnimal(AnimalCardData data) async {
    if (_deletionFlowActive ||
        provider.isCheckingDeletion ||
        provider.isDeleting) {
      return;
    }

    _deletionFlowActive = true;

    final managementProvider = provider;
    final animal = data.animal;
    final shelterId = managementProvider.selectedShelter?.id;

    try {
      final status = await managementProvider.checkAnimalDeletion(animal.id);

      if (!mounted ||
          managementProvider.selectedShelter?.id != shelterId ||
          managementProvider.deletionAnimalId != animal.id) {
        return;
      }

      if (status == AnimalDeletionStatus.hasPhotos) {
        await _showPhotoDeletionWarning(animal.id);
        return;
      }

      if (status != AnimalDeletionStatus.allowed) {
        _showDeletionMessage(
          managementProvider.deletionError ??
              'Silme işlemi gerçekleştirilemedi. '
                  'Lütfen tekrar deneyiniz.',
          isError: true,
        );

        return;
      }

      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AnimalDeleteDialog(animalName: animal.name);
        },
      );

      if (!mounted || confirmed != true) return;

      if (managementProvider.selectedShelter?.id != shelterId ||
          managementProvider.deletionAnimalId != animal.id ||
          !managementProvider.canDeleteAnimal) {
        return;
      }

      final success = await managementProvider.deleteAnimal(animal.id);

      if (!mounted || managementProvider.selectedShelter?.id != shelterId) {
        return;
      }

      if (success) {
        _showDeletionMessage('Hayvan kaydı başarıyla silindi.');
      } else {
        _showDeletionMessage(
          managementProvider.deletionError ??
              'Silme işlemi gerçekleştirilemedi. '
                  'Lütfen tekrar deneyiniz.',
          isError: true,
        );
      }
    } finally {
      _deletionFlowActive = false;

      if (managementProvider.deletionAnimalId == animal.id) {
        managementProvider.clearDeletionState();
      }
    }
  }

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController(text: provider.searchQuery);

    _initializeIfNeeded();
  }

  void _initializeIfNeeded() {
    final currentProvider = provider;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (currentProvider != provider) return;

      if (!provider.isInitialized && !provider.isInitializing) {
        provider.initialize();
      }
    });
  }

  @override
  void didUpdateWidget(covariant AnimalManagementScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.provider != provider) {
      _searchController.text = provider.searchQuery;

      _initializeIfNeeded();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();

    super.dispose();
  }

  // Bilgilendirme mesajı

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
        ),
      );
  }

  // Barınak seçimi

  Future<void> _selectShelter(String? shelterId) async {
    if (shelterId == null) return;

    if (shelterId == provider.selectedShelter?.id) return;

    FocusScope.of(context).unfocus();

    _searchController.clear();

    await provider.selectShelter(shelterId);
  }

  // Arama ve filtrelerin temizlenmesi

  Future<void> _clearFilters() async {
    FocusScope.of(context).unfocus();

    _searchController.clear();

    await provider.clearFilters();
  }

  // Hayvan ekleme işlemi

  void _addAnimal() {
    if (!provider.canAddAnimal) return;

    final callback = widget.onAddAnimal;

    if (callback == null) {
      _showMessage('Hayvan ekleme özelliği geliştirme aşamasındadır.');

      return;
    }

    callback();
  }

  // Barınak seçim alanı

  Widget _buildShelterSelector() {
    return DropdownButtonFormField<String>(
      key: ValueKey(provider.selectedShelter?.id),
      initialValue: provider.selectedShelter?.id,
      isExpanded: true,
      dropdownColor: AppColors.surface,
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.primary,
      ),
      decoration: InputDecoration(
        labelText: 'Barınak seçimi',
        prefixIcon: const Icon(
          Icons.home_work_outlined,
          color: AppColors.primary,
        ),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
      hint: const Text('Barınak seçiniz'),
      items: provider.shelters.map((shelter) {
        return DropdownMenuItem<String>(
          value: shelter.id,
          child: Text(
            shelter.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: _selectShelter,
    );
  }

  // Kapasite ve doluluk göstergesi

  Widget _buildCapacityCard() {
    final shelter = provider.selectedShelter!;

    final isFull = provider.isCapacityFull;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightSage,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.home_work_rounded,
                color: AppColors.primary,
                size: 24,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  shelter.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.primary,
                size: 18,
              ),

              const SizedBox(width: 5),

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

          const SizedBox(height: 20),

          if (provider.isLoadingOccupancy)
            const LinearProgressIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
            )
          else if (provider.occupancyError != null)
            ErrorView(
              message: provider.occupancyError!,
              onRetry: provider.refreshOccupancy,
            )
          else if (provider.hasOccupancy) ...[
            const Text(
              'Barınak kapasitesi',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 10),

            Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${provider.occupancy} / '
                  '${provider.totalCapacity}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightPink,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${provider.availableCapacity} boş yer',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.favorite,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: provider.occupancyRatio,
                minHeight: 10,
                color: isFull ? AppColors.error : AppColors.primary,
                backgroundColor: AppColors.surface,
                semanticsLabel: 'Barınak doluluk oranı',
              ),
            ),

            if (isFull) ...[
              const SizedBox(height: 12),

              const Text(
                'Barınak kapasitesi dolmuştur.',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  // Hayvan adı arama alanı

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: provider.setSearchQuery,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) {
        FocusScope.of(context).unfocus();
      },
      decoration: InputDecoration(
        hintText: 'Hayvan ara...',
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _searchController,
          builder: (context, value, child) {
            if (value.text.isEmpty) {
              return const SizedBox.shrink();
            }

            return IconButton(
              tooltip: 'Aramayı temizle',
              icon: const Icon(Icons.close_rounded, color: AppColors.primary),
              onPressed: () {
                _searchController.clear();

                provider.setSearchQuery('');
              },
            );
          },
        ),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  // Hayvan türü filtresi

  Widget _buildTypeFilter() {
    return DropdownButtonFormField<int>(
      key: ValueKey(provider.selectedTypeId ?? 0),
      initialValue: provider.selectedTypeId ?? 0,
      isExpanded: true,
      dropdownColor: AppColors.surface,
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.primary,
      ),
      decoration: InputDecoration(
        labelText: 'Hayvan türü',
        prefixIcon: const Icon(Icons.pets_rounded, color: AppColors.primary),
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
      items: [
        const DropdownMenuItem<int>(value: 0, child: Text('Tüm türler')),

        ...provider.animalTypes.map(
          (type) => DropdownMenuItem<int>(
            value: type.id,
            child: Text(type.name, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: (value) {
        provider.applyFilters(
          animalTypeId: value == 0 ? null : value,
          status: provider.selectedStatus,
        );
      },
    );
  }

  // Hayvan durum kategorisi

  Widget _buildStatusChip({
    required String label,
    required String? status,
    required IconData icon,
  }) {
    final selected = provider.selectedStatus == status;

    final foreground = selected ? AppColors.surface : AppColors.primary;

    return ChoiceChip(
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      avatar: Icon(icon, size: 18, color: foreground),
      label: Text(label),
      labelStyle: TextStyle(
        color: foreground,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      onSelected: (_) {
        provider.applyFilters(
          animalTypeId: provider.selectedTypeId,
          status: status,
        );
      },
    );
  }

  Widget _buildStatusFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildStatusChip(
            label: 'Tümü',
            status: null,
            icon: Icons.grid_view_rounded,
          ),

          const SizedBox(width: 10),

          _buildStatusChip(
            label: 'Yuva Arıyor',
            status: 'available',
            icon: Icons.home_rounded,
          ),

          const SizedBox(width: 10),

          _buildStatusChip(
            label: 'Tedavi Altında',
            status: 'under_treatment',
            icon: Icons.medical_services_rounded,
          ),

          const SizedBox(width: 10),

          _buildStatusChip(
            label: 'Sahiplendirildi',
            status: 'adopted',
            icon: Icons.favorite_rounded,
          ),
        ],
      ),
    );
  }

  // Liste başlığı ve sonuç sayısı

  Widget _buildListHeader() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'Hayvanlar',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),

        const SizedBox(width: 8),

        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.lightPink,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${provider.totalCount} sonuç',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.favorite,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Hayvan yönetimi kartı

  Widget _buildAnimalCard(AnimalCardData data) {
    final id = data.animal.id;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AnimalManagementCard(
        key: ValueKey(id),
        data: data,
        imageUrl: widget.imageUrlBuilder?.call(data),

        onTap: () => widget.onAnimalTap(id),

        onEdit: widget.onEditAnimal == null
            ? null
            : () => widget.onEditAnimal!(id),

        onManagePhotos: widget.onManagePhotos == null
            ? null
            : () => widget.onManagePhotos!(id),

        onEditNeeds: widget.onEditNeeds == null
            ? null
            : () => widget.onEditNeeds!(id),

        onDelete: () {
          if (widget.onDeleteAnimal != null) {
            widget.onDeleteAnimal!(id);
            return;
          }

          _handleDeleteAnimal(data);
        },
      ),
    );
  }

  // Boş liste durumu

  Widget _buildEmptyState() {
    final filtered = provider.hasActiveFilters || provider.hasSearchQuery;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: EmptyView(
        message: filtered
            ? 'Arama kriterlerine uygun hayvan bulunamadı.'
            : 'Bu barınakta henüz hayvan kaydı bulunmuyor.',
        actionText: filtered ? 'Filtreleri temizle' : null,
        onAction: filtered ? _clearFilters : null,
      ),
    );
  }

  // Sayfalama

  Widget _buildPagination() {
    if (provider.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (provider.loadMoreError != null) {
      return ErrorView(
        message: provider.loadMoreError!,
        onRetry: provider.loadMoreAnimals,
      );
    }

    if (!provider.hasMore) {
      return const SizedBox.shrink();
    }

    return Center(
      child: OutlinedButton.icon(
        onPressed: provider.loadMoreAnimals,
        icon: const Icon(Icons.expand_more_rounded),
        label: const Text('Daha fazla göster'),
      ),
    );
  }

  // Ana içerik

  Widget _buildContent() {
    final animals = provider.animals;

    return RefreshIndicator(
      onRefresh: provider.hasSelectedShelter
          ? provider.refreshAnimals
          : provider.initialize,
      color: AppColors.primary,
      child: CustomScrollView(
        key: ValueKey(provider.selectedShelter?.id),
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (provider.hasMultipleShelters) ...[
                    _buildShelterSelector(),

                    const SizedBox(height: 20),
                  ],

                  if (provider.hasSelectedShelter) ...[
                    _buildCapacityCard(),

                    const SizedBox(height: 24),

                    _buildSearchField(),

                    const SizedBox(height: 16),

                    _buildTypeFilter(),

                    const SizedBox(height: 16),

                    _buildStatusFilters(),

                    if (provider.hasActiveFilters || provider.hasSearchQuery)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _clearFilters,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Arama ve filtreleri temizle'),
                        ),
                      ),

                    const SizedBox(height: 20),

                    _buildListHeader(),

                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),

          if (!provider.hasSelectedShelter)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyView(
                icon: Icons.home_work_outlined,
                message: 'Lütfen bir barınak seçiniz.',
              ),
            )
          else if (provider.isLoadingAnimals)
            const SliverToBoxAdapter(
              child: Padding(padding: EdgeInsets.all(32), child: LoadingView()),
            )
          else ...[
            if (provider.animalsError != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: ErrorView(
                    message: provider.animalsError!,
                    onRetry: provider.loadAnimals,
                  ),
                ),
              ),

            if (animals.isEmpty && provider.animalsError == null)
              SliverToBoxAdapter(child: _buildEmptyState()),

            if (animals.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.builder(
                  itemCount: animals.length,
                  itemBuilder: (context, index) {
                    return _buildAnimalCard(animals[index]);
                  },
                ),
              ),

            if (animals.isNotEmpty)
              SliverToBoxAdapter(child: _buildPagination()),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 112)),
        ],
      ),
    );
  }

  // Yüklenme, hata ve boş barınak durumları

  Widget _buildBody() {
    if (provider.isInitializing) {
      return const LoadingView(message: 'Barınak bilgileri yükleniyor...');
    }

    if (provider.initializationError != null) {
      return ErrorView(
        message: provider.initializationError!,
        onRetry: provider.initialize,
      );
    }

    if (!provider.isInitialized) {
      return const LoadingView();
    }

    if (provider.hasNoShelters) {
      return EmptyView(
        icon: Icons.home_work_outlined,
        message: 'Henüz bir barınağa atanmadınız.',
        actionText: 'Yenile',
        onAction: provider.initialize,
      );
    }

    return _buildContent();
  }

  // Hayvan ekleme butonu

  Widget? _buildAddButton() {
    if (!provider.hasSelectedShelter || provider.isInitializing) {
      return null;
    }

    final enabled = provider.canAddAnimal;

    return FloatingActionButton.extended(
      heroTag: 'animal-management-add',
      onPressed: enabled ? _addAnimal : null,
      backgroundColor: enabled ? AppColors.primary : AppColors.border,
      foregroundColor: enabled ? AppColors.surface : AppColors.textSecondary,
      elevation: enabled ? 3 : 0,
      disabledElevation: 0,
      icon: const Icon(Icons.add_rounded),
      label: const Text(
        'Hayvan Ekle',
        style: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text(
              'Hayvan Yönetimi',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            centerTitle: true,
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.textPrimary,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              tooltip: 'Geri dön',
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
          ),
          body: SafeArea(child: _buildBody()),
          floatingActionButton: _buildAddButton(),
        );
      },
    );
  }
}
