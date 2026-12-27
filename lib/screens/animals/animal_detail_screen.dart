// P-6.7 - Hayvan detay ekranı

import 'package:flutter/material.dart';

import '../../models/animal.dart';
import '../../models/animal_photo.dart';
import '../../models/shelter.dart';
import '../../providers/animal_detail_provider.dart';
import '../../repositories/animal_repository.dart';
import '../../theme/app_colors.dart';
import '../../utils/animal_age_helper.dart';
import '../../widgets/animal_need_chip.dart';
import '../../widgets/animal_photo_gallery.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../repositories/animal_photo_repository.dart';
import '../../widgets/animal_photo_url_builder.dart';

class AnimalDetailScreen extends StatefulWidget {
  final String animalId;
  final bool isManagerView;
  final AnimalRepository repository;
  final AnimalPhotoRepository? animalPhotoRepository;
  final ValueChanged<String>? onCompatibility;
  final ValueChanged<String>? onApplication;
  final ValueChanged<String>? onFavoriteTap;

  final bool isFavorite;
  final bool isFavoriteLoading;

  final String? Function(AnimalPhoto photo)? imageUrlBuilder;

  const AnimalDetailScreen({
    super.key,
    required this.animalId,
    this.isManagerView = false,
    required this.repository,
    this.animalPhotoRepository,
    this.onCompatibility,
    this.onApplication,
    this.onFavoriteTap,
    this.isFavorite = false,
    this.isFavoriteLoading = false,
    this.imageUrlBuilder,
  });

  @override
  State<AnimalDetailScreen> createState() => _AnimalDetailScreenState();
}

class _AnimalDetailScreenState extends State<AnimalDetailScreen> {
  late AnimalDetailProvider _provider;

  @override
  void initState() {
    super.initState();

    _initializeProvider();
  }

  void _initializeProvider() {
    _provider = AnimalDetailProvider(widget.repository);

    _provider.loadAnimalDetail(widget.animalId);
  }

  @override
  void didUpdateWidget(covariant AnimalDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.repository != widget.repository) {
      _provider.dispose();

      _initializeProvider();

      return;
    }

    if (oldWidget.animalId != widget.animalId) {
      _provider.loadAnimalDetail(widget.animalId);
    }
  }

  @override
  void dispose() {
    _provider.dispose();

    super.dispose();
  }

  void _goBack() {
    Navigator.maybePop(context);
  }

  void _showInformation(String message) {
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

  // Fotoğraf adreslerini dışarıdan alır.

  List<String> _getImageUrls(Map<String, String> signedUrls) {
    final urls = <String>[];

    for (final photo in _provider.photos) {
      final url =
          (widget.imageUrlBuilder?.call(photo) ?? signedUrls[photo.photoPath])
              ?.trim();

      if (url == null || url.isEmpty) continue;

      urls.add(url);
    }

    return urls;
  }

  // Favori işlemi

  void _handleFavorite() {
    if (widget.isFavoriteLoading) return;

    final animal = _provider.animal;

    if (animal == null) return;

    if (!_provider.isAvailable && !widget.isFavorite) {
      _showInformation('Bu hayvan şu anda favorilere eklenemiyor.');

      return;
    }

    final callback = widget.onFavoriteTap;

    if (callback == null) {
      _showInformation('Favoriler özelliği geliştirme aşamasındadır.');

      return;
    }

    callback(animal.id);
  }

  // Uyumluluk kontrolü

  void _handleCompatibility() {
    final animal = _provider.animal;

    if (animal == null) return;

    final callback = widget.onCompatibility;

    if (callback == null) {
      _showInformation('Uyumluluk testi geliştirme aşamasındadır.');

      return;
    }

    callback(animal.id);
  }

  // Sahiplenme başvurusu

  void _handleApplication() {
    final animal = _provider.animal;

    if (animal == null) return;

    if (!_provider.isAvailable) return;

    final callback = widget.onApplication;

    if (callback == null) {
      _showInformation(
        'Sahiplenme başvurusu özelliği '
        'geliştirme aşamasındadır.',
      );

      return;
    }

    callback(animal.id);
  }

  // Hayvanın sahiplendirme durumu

  String _statusText(String status) {
    switch (status) {
      case 'available':
        return 'Yuva arıyor';

      case 'under_treatment':
        return 'Tedavi altında';

      case 'adopted':
        return 'Sahiplendirildi';

      default:
        return 'Durum bilinmiyor';
    }
  }

  Color _statusBackground(String status) {
    switch (status) {
      case 'available':
        return AppColors.lightSage;

      case 'under_treatment':
        return const Color(0xFFFFF1D6);

      case 'adopted':
        return AppColors.lightPink;

      default:
        return AppColors.border;
    }
  }

  Color _statusForeground(String status) {
    switch (status) {
      case 'available':
        return AppColors.success;

      case 'under_treatment':
        return AppColors.warning;

      case 'adopted':
        return AppColors.favorite;

      default:
        return AppColors.textSecondary;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'available':
        return Icons.home_rounded;

      case 'under_treatment':
        return Icons.medical_services_rounded;

      case 'adopted':
        return Icons.favorite_rounded;

      default:
        return Icons.info_outline_rounded;
    }
  }

  Widget _buildStatusBadge(String status) {
    final foreground = _statusForeground(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _statusBackground(status),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_statusIcon(status), size: 17, color: foreground),

          const SizedBox(width: 6),

          Flexible(
            child: Text(
              _statusText(status),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Hayvan adı ve durum etiketi

  Widget _buildAnimalHeader(Animal animal) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);

        final name = Text(
          animal.name,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            height: 1.2,
          ),
        );

        if (constraints.maxWidth < 300 || textScale > 1.3) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              name,

              const SizedBox(height: 10),

              _buildStatusBadge(animal.status),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: name),

            const SizedBox(width: 12),

            Flexible(child: _buildStatusBadge(animal.status)),
          ],
        );
      },
    );
  }

  // Temel bilgiler

  String _genderText(String gender) {
    switch (gender) {
      case 'female':
        return 'Dişi';

      case 'male':
        return 'Erkek';

      default:
        return 'Cinsiyet bilinmiyor';
    }
  }

  Widget _buildBasicInformation(Animal animal) {
    final breed = _provider.breed?.name.trim();

    final information = [
      _provider.typeName,

      if (breed != null && breed.isNotEmpty) breed,

      AnimalAgeHelper.formatAge(animal.birthDate),

      _genderText(animal.gender),
    ];

    return Text(
      information.join(' · '),
      softWrap: true,
      style: const TextStyle(
        fontSize: 15,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      ),
    );
  }

  // Ortak bölüm başlığı

  Widget _buildSectionTitle({required String title, required IconData icon}) {
    return Row(
      children: [
        Icon(icon, size: 24, color: AppColors.primary),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  // Hakkında bölümü

  Widget _buildDescription(Animal animal) {
    final description = animal.description?.trim();

    final hasDescription = description != null && description.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(title: 'Hakkında', icon: Icons.pets_rounded),

        const SizedBox(height: 12),

        Text(
          hasDescription
              ? description
              : 'Bu dostumuz hakkında henüz açıklama eklenmemiş.',
          style: const TextStyle(
            fontSize: 15,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // Barınak iletişim bilgileri

  Widget _buildContactRow({required IconData icon, required String text}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppColors.primary),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShelterCard(Shelter shelter) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: ValueKey(shelter.id),
          tilePadding: const EdgeInsets.all(16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          iconColor: AppColors.primary,
          collapsedIconColor: AppColors.primary,
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.lightSage,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.home_work_rounded,
              color: AppColors.primary,
              size: 26,
            ),
          ),
          title: Text(
            shelter.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.primary,
                  size: 17,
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
          ),
          children: [
            const Divider(height: 1, color: AppColors.border),

            const SizedBox(height: 16),

            _buildContactRow(
              icon: Icons.location_on_outlined,
              text: shelter.address,
            ),

            const SizedBox(height: 12),

            _buildContactRow(icon: Icons.phone_outlined, text: shelter.phone),
          ],
        ),
      ),
    );
  }

  // Barınak bölümü

  Widget _buildShelterSection() {
    final shelter = _provider.shelter;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(
          title: 'Barınak bilgileri',
          icon: Icons.home_rounded,
        ),

        const SizedBox(height: 16),

        if (shelter != null)
          _buildShelterCard(shelter)
        else
          const Text(
            'Barınak bilgilerine ulaşılamadı.',
            style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
          ),
      ],
    );
  }

  // Başvuru yapılamayan durumlar

  String _applicationInformation() {
    if (_provider.isAdopted) {
      return 'Bu dostumuz yeni yuvasına kavuştu.';
    }

    if (_provider.isUnderTreatment) {
      return 'Bu dostumuz tedavi altında olduğu için '
          'şu anda başvuru kabul edilmiyor.';
    }

    return 'Bu hayvan için şu anda başvuru yapılamıyor.';
  }

  Widget _buildApplicationInformation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightPink,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 22,
            color: AppColors.favorite,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              _applicationInformation(),
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // İşlem butonları

  Widget _buildActions() {
    final available = _provider.isAvailable;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.isManagerView && !available) ...[
          _buildApplicationInformation(),

          const SizedBox(height: 16),
        ],

        SecondaryButton(
          text: 'Uyumluluğu Kontrol Et',
          onPressed: _handleCompatibility,
        ),

        if (!widget.isManagerView) ...[
          const SizedBox(height: 12),

          PrimaryButton(
            text: 'Sahiplenme Başvurusu Yap',
            onPressed: available ? _handleApplication : null,
          ),
        ],
      ],
    );
  }

  // Bölümler arasındaki ayırıcı

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Divider(height: 1, thickness: 1, color: AppColors.border),
    );
  }

  // Fotoğraf galerisi ve yuvarlatılmış geçiş

  Widget _buildGallery() {
    return Stack(
      children: [
        AnimalPhotoUrlBuilder(
          key: ValueKey(widget.animalId),
          repository: widget.animalPhotoRepository,
          paths: _provider.photos.map((photo) => photo.photoPath),
          builder: (urls) {
            return AnimalPhotoGallery(
              key: ValueKey(widget.animalId),
              imageUrls: _getImageUrls(urls),
              onBack: _goBack,
              onFavoriteTap: _handleFavorite,
              isFavorite: widget.isFavorite,
              isFavoriteLoading: widget.isFavoriteLoading,
            );
          },
        ),

        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            child: SizedBox(
              height: 24,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Yenileme hatası

  Widget _buildRefreshError() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.lightPink,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _provider.errorMessage ?? 'Bilgiler güncellenemedi.',
              style: const TextStyle(color: AppColors.error, fontSize: 14),
            ),

            TextButton(
              onPressed: _provider.retry,
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }

  // Ana içerik

  Widget _buildDetailContent(Animal animal) {
    return RefreshIndicator(
      onRefresh: _provider.refreshAnimalDetail,
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: SingleChildScrollView(
        key: ValueKey(animal.id),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGallery(),

            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_provider.hasError) _buildRefreshError(),

                    _buildAnimalHeader(animal),

                    const SizedBox(height: 10),

                    _buildBasicInformation(animal),

                    _buildDivider(),

                    _buildDescription(animal),

                    _buildDivider(),

                    AnimalNeedsSection(needs: _provider.animalNeeds),

                    _buildDivider(),

                    _buildShelterSection(),

                    const SizedBox(height: 28),

                    _buildActions(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Yüklenme ve hata durumlarında geri dönüş

  Widget _buildStateScreen(Widget child) {
    return SafeArea(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: IconButton(
                tooltip: 'Geri dön',
                onPressed: _goBack,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),

          Expanded(child: child),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListenableBuilder(
        listenable: _provider,
        builder: (context, child) {
          if (_provider.isLoading) {
            return _buildStateScreen(const LoadingView());
          }

          if (_provider.isNotFound) {
            return _buildStateScreen(
              ErrorView(
                message: 'Hayvan kaydına ulaşılamadı.',
                onRetry: _provider.retry,
              ),
            );
          }

          final animal = _provider.animal;

          if (animal == null) {
            return _buildStateScreen(
              ErrorView(
                message:
                    _provider.errorMessage ?? 'Hayvan bilgileri yüklenemedi.',
                onRetry: _provider.retry,
              ),
            );
          }

          return _buildDetailContent(animal);
        },
      ),
    );
  }
}
