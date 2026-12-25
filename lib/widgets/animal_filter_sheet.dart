// P-6.6 - Hayvan filtreleme paneli

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/animal_type.dart';
import '../providers/animal_provider.dart';
import '../theme/app_colors.dart';
import '../utils/animal_validators.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

// Uygulanan filtrelerin keşfet ekranına aktarılması

class AnimalFilterResult {
  final List<int>? animalTypeIds;
  final AnimalCategory category;
  final int? minAge;
  final int? maxAge;
  final String? gender;

  const AnimalFilterResult({
    required this.animalTypeIds,
    required this.category,
    required this.minAge,
    required this.maxAge,
    required this.gender,
  });
}

class AnimalFilterSheet extends StatefulWidget {
  final List<AnimalType> animalTypes;
  final List<int>? selectedTypeIds;
  final AnimalCategory category;
  final int? minAge;
  final int? maxAge;
  final String? gender;

  const AnimalFilterSheet({
    super.key,
    required this.animalTypes,
    this.selectedTypeIds,
    this.category = AnimalCategory.all,
    this.minAge,
    this.maxAge,
    this.gender,
  });

  static Future<AnimalFilterResult?> show({
    required BuildContext context,
    required AnimalProvider animalProvider,
  }) {
    return showModalBottomSheet<AnimalFilterResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: AppColors.background,
      barrierColor: Colors.black.withValues(alpha: 0.42),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (context) {
        return AnimalFilterSheet(
          animalTypes: animalProvider.animalTypes,
          selectedTypeIds: animalProvider.selectedTypeIds,
          category: animalProvider.exploreCategory,
          minAge: animalProvider.minAge,
          maxAge: animalProvider.maxAge,
          gender: animalProvider.gender,
        );
      },
    );
  }

  @override
  State<AnimalFilterSheet> createState() => _AnimalFilterSheetState();
}

class _AnimalFilterSheetState extends State<AnimalFilterSheet> {
  final _minAgeController = TextEditingController();
  final _maxAgeController = TextEditingController();

  static const String _allTypes = 'all';
  static const String _otherTypes = 'other';

  String _selectedType = _allTypes;

  String? _selectedGender;
  String? _ageError;

  @override
  void initState() {
    super.initState();

    _minAgeController.text = widget.minAge?.toString() ?? '';
    _maxAgeController.text = widget.maxAge?.toString() ?? '';

    _selectedGender = widget.gender;

    _initializeSelectedType();
  }

  void _initializeSelectedType() {
    final ids = widget.selectedTypeIds;

    if (widget.category == AnimalCategory.other) {
      _selectedType = _otherTypes;
      return;
    }

    if (ids == null) return;

    if (ids.length == 1) {
      final exists = widget.animalTypes.any((type) => type.id == ids.first);

      if (exists) {
        _selectedType = ids.first.toString();
      }
    }
  }

  List<int> get _otherTypeIds {
    return widget.animalTypes
        .where((type) => type.name != 'Kedi' && type.name != 'Köpek')
        .map((type) => type.id)
        .toList();
  }

  AnimalCategory _resolveCategory() {
    if (_selectedType == _allTypes) {
      return AnimalCategory.all;
    }

    if (_selectedType == _otherTypes) {
      return AnimalCategory.other;
    }

    final selectedId = int.tryParse(_selectedType);

    for (final type in widget.animalTypes) {
      if (type.id != selectedId) continue;

      switch (type.name) {
        case 'Kedi':
          return AnimalCategory.cat;

        case 'Köpek':
          return AnimalCategory.dog;

        default:
          return AnimalCategory.all;
      }
    }

    return AnimalCategory.all;
  }

  List<int>? _resolveTypeIds() {
    if (_selectedType == _allTypes) {
      return null;
    }

    if (_selectedType == _otherTypes) {
      return _otherTypeIds;
    }

    return [int.parse(_selectedType)];
  }

  void _clearFilters() {
    FocusScope.of(context).unfocus();

    _minAgeController.clear();
    _maxAgeController.clear();

    setState(() {
      _selectedType = _allTypes;
      _selectedGender = null;
      _ageError = null;
    });
  }

  void _clearAgeError() {
    if (_ageError == null) return;

    setState(() {
      _ageError = null;
    });
  }

  void _applyFilters() {
    FocusScope.of(context).unfocus();

    final minText = _minAgeController.text.trim();
    final maxText = _maxAgeController.text.trim();

    final minAge = int.tryParse(minText);
    final maxAge = int.tryParse(maxText);

    if (minText.isNotEmpty && minAge == null) {
      setState(() {
        _ageError = 'Geçerli bir minimum yaş giriniz.';
      });
      return;
    }

    if (maxText.isNotEmpty && maxAge == null) {
      setState(() {
        _ageError = 'Geçerli bir maksimum yaş giriniz.';
      });
      return;
    }

    final error = AnimalValidators.validateAgeRange(minAge, maxAge);

    if (error != null) {
      setState(() {
        _ageError = error;
      });

      return;
    }

    Navigator.pop(
      context,
      AnimalFilterResult(
        animalTypeIds: _resolveTypeIds(),
        category: _resolveCategory(),
        minAge: minAge,
        maxAge: maxAge,
        gender: _selectedGender,
      ),
    );
  }

  @override
  void dispose() {
    _minAgeController.dispose();
    _maxAgeController.dispose();

    super.dispose();
  }

  // Panel başlığı

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 44,
          height: 5,
          decoration: BoxDecoration(
            color: AppColors.sage,
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            const Expanded(
              child: Text(
                'Filtrele',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            IconButton(
              tooltip: 'Filtre panelini kapat',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.close_rounded,
                size: 28,
                color: AppColors.primary,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  // Ortak giriş alanı tasarımı

  InputDecoration _inputDecoration({String? hintText, Widget? prefixIcon}) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      constraints: const BoxConstraints(minHeight: 56),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.sage),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.sage),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  // Hayvan türü seçimi

  Widget _buildTypeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Hayvan türü'),

        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          key: ValueKey(_selectedType),
          initialValue: _selectedType,
          isExpanded: true,
          dropdownColor: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          menuMaxHeight: 320,
          decoration: _inputDecoration(
            prefixIcon: const Icon(
              Icons.pets_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.primary,
          ),
          style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
          items: [
            const DropdownMenuItem<String>(
              value: _allTypes,
              child: Text('Tümü'),
            ),

            if (_otherTypeIds.isNotEmpty || _selectedType == _otherTypes)
              const DropdownMenuItem<String>(
                value: _otherTypes,
                child: Text(
                  'Diğer türlerin tümü',
                  overflow: TextOverflow.ellipsis,
                ),
              ),

            for (final type in widget.animalTypes)
              DropdownMenuItem<String>(
                value: type.id.toString(),
                child: Text(type.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (value) {
            if (value == null) return;

            setState(() {
              _selectedType = value;
            });
          },
        ),
      ],
    );
  }

  // Yaş aralığı

  Widget _buildAgeField({
    required TextEditingController controller,
    required String hintText,
    required TextInputAction action,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      textInputAction: action,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (_) => _clearAgeError(),
      decoration: _inputDecoration(hintText: hintText),
      style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
    );
  }

  Widget _buildAgeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Yaş aralığı (yıl)'),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _buildAgeField(
                controller: _minAgeController,
                hintText: 'En az',
                action: TextInputAction.next,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _buildAgeField(
                controller: _maxAgeController,
                hintText: 'En fazla',
                action: TextInputAction.done,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 17,
              color: AppColors.primary,
            ),

            SizedBox(width: 6),

            Expanded(
              child: Text(
                '0 yaş, 1 yaşından küçükleri kapsar.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),

        if (_ageError != null) ...[
          const SizedBox(height: 8),

          Semantics(
            liveRegion: true,
            child: Text(
              _ageError!,
              style: const TextStyle(fontSize: 13, color: AppColors.error),
            ),
          ),
        ],
      ],
    );
  }

  // Cinsiyet seçimi

  Widget _buildGenderOption({
    required String label,
    required String? value,
    required IconData icon,
  }) {
    final selected = _selectedGender == value;

    return ChoiceChip(
      selected: selected,
      showCheckmark: true,
      checkmarkColor: Colors.white,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      side: BorderSide(color: selected ? AppColors.primary : AppColors.sage),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      avatar: selected ? null : Icon(icon, size: 19, color: AppColors.primary),
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : AppColors.primary,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      onSelected: (_) {
        setState(() {
          _selectedGender = value;
        });
      },
    );
  }

  Widget _buildGenderFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Cinsiyet'),

        const SizedBox(height: 12),

        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            _buildGenderOption(
              label: 'Tümü',
              value: null,
              icon: Icons.pets_rounded,
            ),

            _buildGenderOption(
              label: 'Dişi',
              value: 'female',
              icon: Icons.female_rounded,
            ),

            _buildGenderOption(
              label: 'Erkek',
              value: 'male',
              icon: Icons.male_rounded,
            ),
          ],
        ),
      ],
    );
  }

  // Temizle ve uygula işlemleri

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: SecondaryButton(text: 'Temizle', onPressed: _clearFilters),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: PrimaryButton(text: 'Uygula', onPressed: _applyFilters),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    final screenHeight = MediaQuery.sizeOf(context).height;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: screenHeight * 0.72,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),

                const SizedBox(height: 24),

                _buildTypeFilter(),

                const SizedBox(height: 24),

                _buildAgeFilter(),

                const SizedBox(height: 24),

                _buildGenderFilter(),

                const SizedBox(height: 32),

                _buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
