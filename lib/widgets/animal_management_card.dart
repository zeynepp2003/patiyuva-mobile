// P-6.8 - Barınak yöneticisi hayvan kartı

import 'package:flutter/material.dart';

import '../models/animal_card_data.dart';
import '../theme/app_colors.dart';
import '../utils/animal_age_helper.dart';

// Hayvan yönetimi menü seçenekleri

enum AnimalManagementAction { details, edit, photos, needs, delete }

class AnimalManagementCard extends StatelessWidget {
  final AnimalCardData data;
  final String? imageUrl;

  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onManagePhotos;
  final VoidCallback? onEditNeeds;
  final VoidCallback? onDelete;

  const AnimalManagementCard({
    super.key,
    required this.data,
    required this.onTap,
    this.imageUrl,
    this.onEdit,
    this.onManagePhotos,
    this.onEditNeeds,
    this.onDelete,
  });

  // Hayvan durumu

  String get _statusText {
    return switch (data.animal.status) {
      'available' => 'Yuva Arıyor',
      'under_treatment' => 'Tedavi Altında',
      'adopted' => 'Sahiplendirildi',
      _ => 'Durum bilinmiyor',
    };
  }

  Color get _statusBackground {
    return switch (data.animal.status) {
      'available' => AppColors.lightSage,
      'under_treatment' => const Color(0xFFFFF1D6),
      'adopted' => AppColors.lightPink,
      _ => AppColors.border,
    };
  }

  Color get _statusForeground {
    return switch (data.animal.status) {
      'available' => AppColors.success,
      'under_treatment' => AppColors.warning,
      'adopted' => AppColors.favorite,
      _ => AppColors.textSecondary,
    };
  }

  // Cinsiyet bilgisi

  String get _genderText {
    return switch (data.animal.gender) {
      'female' => 'Dişi',
      'male' => 'Erkek',
      _ => 'Cinsiyet bilinmiyor',
    };
  }

  IconData get _genderIcon {
    return switch (data.animal.gender) {
      'female' => Icons.female_rounded,
      'male' => Icons.male_rounded,
      _ => Icons.help_outline_rounded,
    };
  }

  Color get _genderColor {
    return switch (data.animal.gender) {
      'female' => AppColors.favorite,
      'male' => AppColors.primary,
      _ => AppColors.textSecondary,
    };
  }

  // Fotoğraf bulunmadığında gösterilecek alan

  Widget _buildPlaceholder() {
    return const ColoredBox(
      color: AppColors.lightSage,
      child: Center(
        child: Icon(Icons.pets_rounded, size: 36, color: AppColors.primary),
      ),
    );
  }

  // Hayvan fotoğrafı

  Widget _buildPhoto() {
    final url = imageUrl?.trim();

    return SizedBox(
      width: 88,
      height: 88,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: url == null || url.isEmpty
            ? _buildPlaceholder()
            : Image.network(
                url,
                width: 88,
                height: 88,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (context, error, stackTrace) {
                  return _buildPlaceholder();
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) {
                    return child;
                  }

                  return _buildPlaceholder();
                },
              ),
      ),
    );
  }

  // Durum etiketi

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _statusBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        _statusText,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _statusForeground,
        ),
      ),
    );
  }

  // Cinsiyet satırı

  Widget _buildGender() {
    return Row(
      children: [
        Icon(_genderIcon, color: _genderColor, size: 17),

        const SizedBox(width: 4),

        Flexible(
          child: Text(
            _genderText,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  // Hayvan bilgileri

  Widget _buildInformation() {
    final animal = data.animal;

    final age = AnimalAgeHelper.formatAge(animal.birthDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          animal.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          '${data.typeName} · $age',
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),

        const SizedBox(height: 5),

        _buildGender(),

        const SizedBox(height: 7),

        _buildStatusBadge(),
      ],
    );
  }

  // Menü işlemlerini yönetir.

  void _handleAction(AnimalManagementAction action) {
    switch (action) {
      case AnimalManagementAction.details:
        onTap();

      case AnimalManagementAction.edit:
        onEdit?.call();

      case AnimalManagementAction.photos:
        onManagePhotos?.call();

      case AnimalManagementAction.needs:
        onEditNeeds?.call();

      case AnimalManagementAction.delete:
        onDelete?.call();
    }
  }

  // Menü satırı

  PopupMenuItem<AnimalManagementAction> _buildMenuItem({
    required AnimalManagementAction action,
    required IconData icon,
    required String title,
    bool isDelete = false,
    bool enabled = true,
  }) {
    final color = isDelete ? AppColors.error : AppColors.textPrimary;

    return PopupMenuItem<AnimalManagementAction>(
      value: action,
      enabled: enabled,
      child: Row(
        children: [
          Icon(
            icon,
            size: 21,
            color: isDelete ? AppColors.error : AppColors.primary,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Üç noktalı işlem menüsü

  Widget _buildMenu() {
    return PopupMenuButton<AnimalManagementAction>(
      tooltip: 'Hayvan işlemleri',
      icon: const Icon(Icons.more_vert_rounded, color: AppColors.primary),
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 4,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: _handleAction,
      itemBuilder: (context) {
        return [
          _buildMenuItem(
            action: AnimalManagementAction.details,
            icon: Icons.visibility_outlined,
            title: 'Detayları Gör',
          ),

          _buildMenuItem(
            action: AnimalManagementAction.edit,
            icon: Icons.edit_outlined,
            title: 'Düzenle',
            enabled: onEdit != null,
          ),

          _buildMenuItem(
            action: AnimalManagementAction.photos,
            icon: Icons.photo_library_outlined,
            title: 'Fotoğrafları Yönet',
            enabled: onManagePhotos != null,
          ),

          _buildMenuItem(
            action: AnimalManagementAction.needs,
            icon: Icons.volunteer_activism_outlined,
            title: 'Bakım İhtiyaçlarını Düzenle',
            enabled: onEditNeeds != null,
          ),

          const PopupMenuDivider(),

          _buildMenuItem(
            action: AnimalManagementAction.delete,
            icon: Icons.delete_outline_rounded,
            title: 'Sil',
            isDelete: true,
            enabled: onDelete != null,
          ),
        ];
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final age = AnimalAgeHelper.formatAge(data.animal.birthDate);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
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
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label:
                    '${data.animal.name}, '
                    '${data.typeName}, '
                    '$age, '
                    '$_genderText, '
                    '$_statusText',
                hint: 'Hayvan detaylarını görüntüle',
                onTap: onTap,
                child: ExcludeSemantics(
                  child: InkWell(
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
                      child: Row(
                        children: [
                          _buildPhoto(),

                          const SizedBox(width: 12),

                          Expanded(child: _buildInformation()),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(top: 4, right: 4),
              child: _buildMenu(),
            ),
          ],
        ),
      ),
    );
  }
}
