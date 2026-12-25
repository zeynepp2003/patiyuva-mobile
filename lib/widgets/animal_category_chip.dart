// P-6.5 - Hayvan kategorisi seçim bileşeni

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../providers/animal_provider.dart';
import '../theme/app_colors.dart';

class AnimalCategoryChip extends StatelessWidget {
  final AnimalCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  const AnimalCategoryChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  String get _label {
    return switch (category) {
      AnimalCategory.all => 'Tümü',
      AnimalCategory.cat => 'Kedi',
      AnimalCategory.dog => 'Köpek',
      AnimalCategory.other => 'Diğer',
    };
  }

  Widget _buildIcon(Color color) {
    switch (category) {
      case AnimalCategory.all:
        return Icon(Icons.grid_view_rounded, size: 20, color: color);

      case AnimalCategory.cat:
        return FaIcon(FontAwesomeIcons.cat, size: 18, color: color);

      case AnimalCategory.dog:
        return FaIcon(FontAwesomeIcons.dog, size: 18, color: color);

      case AnimalCategory.other:
        return FaIcon(FontAwesomeIcons.paw, size: 18, color: color);
    }
  }

  @override
  Widget build(BuildContext context) {
    final foregroundColor = isSelected ? AppColors.surface : AppColors.primary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: _label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          constraints: const BoxConstraints(minHeight: 48),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(24),
              splashColor: foregroundColor.withValues(alpha: 0.12),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Center(child: _buildIcon(foregroundColor)),
                    ),
                    const SizedBox(width: 4),
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: foregroundColor,
                      ),
                      child: Text(_label),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
