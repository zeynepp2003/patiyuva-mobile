// P-6.4 - Ortak hayvan kartı bileşeni

import 'package:flutter/material.dart';

import '../models/animal_card_data.dart';
import '../theme/app_colors.dart';
import '../utils/animal_age_helper.dart';

class AnimalCard extends StatelessWidget {
  final AnimalCardData data;
  final String? imageUrl;
  final bool isFavorite;
  final bool isFavoriteLoading;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteTap;

  const AnimalCard({
    super.key,
    required this.data,
    required this.onTap,
    this.imageUrl,
    this.isFavorite = false,
    this.isFavoriteLoading = false,
    this.onFavoriteTap,
  });

  static const double _radius = 20;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_buildPhoto(), _buildInformation()],
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: Semantics(
                  button: true,
                  label: '${data.animal.name} detaylarını görüntüle',
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(_radius),
                    splashColor: AppColors.primary.withValues(alpha: 0.12),
                    highlightColor: AppColors.primary.withValues(alpha: 0.06),
                  ),
                ),
              ),
            ),
            Positioned(top: 8, right: 8, child: _buildFavoriteButton()),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    final url = imageUrl?.trim();

    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ColoredBox(
        color: AppColors.lightSage,
        child: url == null || url.isEmpty
            ? _buildPhotoPlaceholder()
            : Image.network(
                url,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                semanticLabel: '${data.animal.name} fotoğrafı',
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }

                  final totalBytes = loadingProgress.expectedTotalBytes;

                  return Center(
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primary,
                        semanticsLabel: 'Fotoğraf yükleniyor',
                        value: totalBytes != null && totalBytes > 0
                            ? loadingProgress.cumulativeBytesLoaded / totalBytes
                            : null,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return _buildPhotoPlaceholder();
                },
              ),
      ),
    );
  }

  Widget _buildPhotoPlaceholder() {
    return const Center(
      child: Icon(
        Icons.pets_rounded,
        size: 48,
        color: AppColors.primary,
        semanticLabel: 'Fotoğraf bulunmuyor',
      ),
    );
  }

  Widget _buildFavoriteButton() {
    final canTap =
        !isFavoriteLoading &&
        onFavoriteTap != null &&
        data.animal.status == 'available';

    final String label;

    if (isFavoriteLoading) {
      label = 'Favori işlemi devam ediyor';
    } else if (isFavorite) {
      label = 'Favorilerden çıkar';
    } else {
      label = 'Favorilere ekle';
    }

    return Listener(
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: true,
        enabled: canTap,
        toggled: isFavorite,
        label: label,
        onTap: canTap ? onFavoriteTap : null,
        child: ExcludeSemantics(
          child: Tooltip(
            message: label,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: animation,
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: isFavoriteLoading
                            ? const SizedBox(
                                key: ValueKey('favoriteLoading'),
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : Icon(
                                isFavorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                key: ValueKey(isFavorite),
                                size: 22,
                                color: isFavorite
                                    ? AppColors.favorite
                                    : AppColors.primary,
                              ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: canTap ? onFavoriteTap : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInformation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: AppColors.lightPink,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildNameAndGender(),
          const SizedBox(height: 6),
          _buildTypeAndAge(),
          const SizedBox(height: 6),
          _buildLocation(),
        ],
      ),
    );
  }

  Widget _buildNameAndGender() {
    return Row(
      children: [
        Expanded(
          child: Text(
            data.animal.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 6),
        _buildGenderIcon(),
      ],
    );
  }

  Widget _buildGenderIcon() {
    switch (data.animal.gender) {
      case 'female':
        return const Icon(
          Icons.female_rounded,
          size: 20,
          color: AppColors.favorite,
          semanticLabel: 'Dişi',
        );

      case 'male':
        return const Icon(
          Icons.male_rounded,
          size: 20,
          color: AppColors.primary,
          semanticLabel: 'Erkek',
        );

      default:
        return const Icon(
          Icons.help_outline_rounded,
          size: 20,
          color: AppColors.textSecondary,
          semanticLabel: 'Cinsiyet bilinmiyor',
        );
    }
  }

  Widget _buildTypeAndAge() {
    final age = AnimalAgeHelper.formatAge(data.animal.birthDate);

    return Text(
      '${data.typeName} · $age',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildLocation() {
    return Row(
      children: [
        const Icon(
          Icons.location_on_outlined,
          size: 16,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            data.shelterCity,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
