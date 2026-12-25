// P-6.7 - Hayvan bakım ihtiyaçları bilgi etiketleri

import 'package:flutter/material.dart';

import '../models/animal_need.dart';
import '../theme/app_colors.dart';

class AnimalNeedChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const AnimalNeedChip({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.lightPink,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.primary),

              const SizedBox(width: 8),

              Flexible(
                child: Text(
                  label,
                  softWrap: true,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Bakım ihtiyaçlarının birlikte görüntülenmesi

class AnimalNeedsSection extends StatelessWidget {
  final AnimalNeed? needs;

  const AnimalNeedsSection({super.key, required this.needs});

  // Apartman yaşamına uygunluk

  Widget _buildApartmentChip(AnimalNeed data) {
    return AnimalNeedChip(
      icon: Icons.apartment_rounded,
      label: data.apartmentFriendly
          ? 'Apartman yaşamına uygun'
          : 'Apartman yaşamına uygun değil',
    );
  }

  // Bahçe ihtiyacı

  Widget _buildGardenChip(AnimalNeed data) {
    return AnimalNeedChip(
      icon: Icons.grass_rounded,
      label: data.needsGarden ? 'Bahçe gerekli' : 'Bahçe gerekmiyor',
    );
  }

  // Çocuklarla uyumluluk

  Widget _buildChildChip(AnimalNeed data) {
    return AnimalNeedChip(
      icon: Icons.child_care_rounded,
      label: data.childFriendly
          ? 'Çocuklarla uyumlu'
          : 'Çocuklarla uyumlu değil',
    );
  }

  // Diğer hayvanlarla uyumluluk

  Widget _buildPetChip(AnimalNeed data) {
    return AnimalNeedChip(
      icon: Icons.pets_rounded,
      label: data.petFriendly
          ? 'Diğer hayvanlarla uyumlu'
          : 'Diğer hayvanlarla uyumlu değil',
    );
  }

  // Günlük bakım süresi

  Widget _buildDailyCareChip(AnimalNeed data) {
    return AnimalNeedChip(
      icon: Icons.schedule_rounded,
      label: 'Günde ${data.requiredDailyMinutes} dk bakım',
    );
  }

  // Deneyimli sahip ihtiyacı

  Widget _buildExperienceChip(AnimalNeed data) {
    return AnimalNeedChip(
      icon: Icons.workspace_premium_rounded,
      label: data.requiresExperience
          ? 'Deneyimli sahip gerekli'
          : 'Önceden deneyim gerekmiyor',
    );
  }

  // Bakım bilgileri bulunmadığında gösterilecek görünüm

  Widget _buildEmptyNeeds() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightSage,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 22, color: AppColors.primary),

          SizedBox(width: 10),

          Expanded(
            child: Text(
              'Bu dostumuzun bakım ihtiyaçları '
              'henüz eklenmemiş.',
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = needs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.volunteer_activism_rounded,
              color: AppColors.primary,
              size: 24,
            ),

            SizedBox(width: 10),

            Expanded(
              child: Text(
                'Bakım ihtiyaçları',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        if (data == null)
          _buildEmptyNeeds()
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildApartmentChip(data),
              _buildGardenChip(data),
              _buildChildChip(data),
              _buildPetChip(data),
              _buildDailyCareChip(data),
              _buildExperienceChip(data),
            ],
          ),
      ],
    );
  }
}
