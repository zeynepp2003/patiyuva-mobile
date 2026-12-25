// P-6.9 - Hayvan bakım ihtiyaçları formu

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../providers/animal_form_provider.dart';
import '../theme/app_colors.dart';
import '../utils/animal_validators.dart';

class AnimalNeedsForm extends StatelessWidget {
  final AnimalFormProvider provider;

  const AnimalNeedsForm({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, child) {
        final enabled = provider.isInitialized && !provider.isSaving;

        return Material(
          color: AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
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
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                const Text(
                  'Hayvanın yaşam koşullarını ve bakım '
                  'gereksinimlerini belirleyiniz.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 16),

                _buildSwitch(
                  icon: Icons.apartment_rounded,
                  title: 'Apartman yaşamına uygun',
                  value: provider.apartmentFriendly,
                  enabled: enabled,
                  onChanged: (value) {
                    provider.updateAnimalNeeds(apartmentFriendly: value);
                  },
                ),

                const Divider(color: AppColors.border),

                _buildSwitch(
                  icon: Icons.grass_rounded,
                  title: 'Bahçeye ihtiyaç duyuyor',
                  value: provider.needsGarden,
                  enabled: enabled,
                  onChanged: (value) {
                    provider.updateAnimalNeeds(needsGarden: value);
                  },
                ),

                const Divider(color: AppColors.border),

                _buildSwitch(
                  icon: Icons.child_care_rounded,
                  title: 'Çocuklarla uyumlu',
                  value: provider.childFriendly,
                  enabled: enabled,
                  onChanged: (value) {
                    provider.updateAnimalNeeds(childFriendly: value);
                  },
                ),

                const Divider(color: AppColors.border),

                _buildSwitch(
                  icon: Icons.pets_rounded,
                  title: 'Diğer hayvanlarla uyumlu',
                  value: provider.petFriendly,
                  enabled: enabled,
                  onChanged: (value) {
                    provider.updateAnimalNeeds(petFriendly: value);
                  },
                ),

                const Divider(color: AppColors.border),

                _buildSwitch(
                  icon: Icons.workspace_premium_rounded,
                  title: 'Deneyimli bir sahibe ihtiyaç duyuyor',
                  value: provider.requiresExperience,
                  enabled: enabled,
                  onChanged: (value) {
                    provider.updateAnimalNeeds(requiresExperience: value);
                  },
                ),

                const SizedBox(height: 24),

                const Text(
                  'Günlük bakım süresi (dakika)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 10),

                TextFormField(
                  key: ValueKey(
                    'daily-minutes-${provider.animalId}-'
                    '${provider.isInitialized}',
                  ),
                  initialValue: provider.dailyMinutes,
                  enabled: enabled,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: AnimalValidators.validateDailyMinutes,
                  onChanged: (value) {
                    provider.updateAnimalNeeds(dailyMinutes: value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Örneğin 30',
                    suffixText: 'dk',
                    errorMaxLines: 3,
                    prefixIcon: const Icon(
                      Icons.schedule_rounded,
                      color: AppColors.primary,
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.sage),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 2,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightPink,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Günlük bakım süresi 0 ile 1440 dakika '
                          'arasında olmalıdır.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSwitch({
    required IconData icon,
    required String title,
    required bool value,
    required bool enabled,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      activeThumbColor: AppColors.surface,
      activeTrackColor: AppColors.primary,
      inactiveThumbColor: AppColors.textSecondary,
      inactiveTrackColor: AppColors.border,
      value: value,
      onChanged: enabled ? onChanged : null,
      secondary: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: value ? AppColors.lightSage : AppColors.lightPink,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 22, color: AppColors.primary),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
