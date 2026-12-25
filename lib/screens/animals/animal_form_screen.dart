// P-6.9 - Hayvan ekleme ve düzenleme ekranı

import 'package:flutter/material.dart';

import '../../providers/animal_form_provider.dart';
import '../../repositories/animal_repository.dart';
import '../../repositories/shelter_repository.dart';
import '../../theme/app_colors.dart';
import '../../utils/animal_age_helper.dart';
import '../../utils/animal_validators.dart';
import '../../widgets/animal_needs_form.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/primary_button.dart';

class AnimalFormScreen extends StatefulWidget {
  final String shelterId;
  final String? animalId;

  final AnimalRepository animalRepository;
  final ShelterRepository shelterRepository;

  final bool openNeedsSection;
  final Future<void> Function(String animalId)? onManagePhotos;
  const AnimalFormScreen({
    super.key,
    required this.shelterId,
    this.animalId,
    required this.animalRepository,
    required this.shelterRepository,
    this.openNeedsSection = false,
    this.onManagePhotos,
  });

  @override
  State<AnimalFormScreen> createState() => _AnimalFormScreenState();
}

class _AnimalFormScreenState extends State<AnimalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _needsKey = GlobalKey();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  late final AnimalFormProvider _provider;

  bool _allowPop = false;
  bool _showingDialog = false;
  bool _formReady = false;

  @override
  void initState() {
    super.initState();

    _provider = AnimalFormProvider(
      widget.animalRepository,
      widget.shelterRepository,
      shelterId: widget.shelterId,
      animalId: widget.animalId,
    );

    _nameController.addListener(_updateName);

    _descriptionController.addListener(_updateDescription);

    _initialize();
  }

  Future<void> _initialize() async {
    await _provider.initialize();

    if (!mounted) return;

    if (_provider.isInitialized) {
      _nameController.text = _provider.name;

      _descriptionController.text = _provider.description;

      setState(() {
        _formReady = true;
      });

      if (widget.openNeedsSection) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;

          final needsContext = _needsKey.currentContext;

          if (needsContext != null) {
            Scrollable.ensureVisible(
              needsContext,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOut,
              alignment: 0.05,
            );
          }
        });
      }
    }
  }

  void _updateName() {
    _provider.setName(_nameController.text);
  }

  void _updateDescription() {
    _provider.setDescription(_descriptionController.text);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();

    _provider.dispose();

    super.dispose();
  }

  // Doğum tarihi seçimi
  Future<void> _selectBirthDate() async {
    FocusScope.of(context).unfocus();

    final today = DateUtils.dateOnly(DateTime.now());

    final currentDate = _provider.birthDate;

    final firstDate = DateTime(1900);

    final initialDate =
        currentDate != null &&
            !currentDate.isAfter(today) &&
            !currentDate.isBefore(firstDate)
        ? currentDate
        : today;

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: today,
      helpText: 'Doğum tarihi seçiniz',
      cancelText: 'Vazgeç',
      confirmText: 'Seç',
    );

    if (!mounted || selectedDate == null) return;

    _provider.setBirthDate(selectedDate);
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');

    final month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }

  // Kaydedilmemiş değişiklikler
  Future<void> _handleBack() async {
    if (_provider.isSaving || _showingDialog) return;

    if (!_provider.hasChanges) {
      Navigator.of(context).pop();
      return;
    }

    _showingDialog = true;

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.warning,
            size: 38,
          ),
          title: const Text('Kaydedilmemiş değişiklikler'),
          content: const Text(
            'Yaptığınız değişiklikler kaybolacak. '
            'Çıkmak istediğinize emin misiniz?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Vazgeç'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text(
                'Çık',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );

    _showingDialog = false;

    if (!mounted || shouldExit != true) return;

    _closeScreen();
  }

  void _closeScreen([String? animalId]) {
    if (_allowPop) return;

    setState(() {
      _allowPop = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Navigator.of(context).pop(animalId);
    });
  }

  // Hayvan kaydetme
  Future<void> _saveAnimal() async {
    if (_provider.isSaving || _allowPop) return;

    FocusScope.of(context).unfocus();

    _provider.clearError();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final savedId = await _provider.saveAnimal();

    if (!mounted) return;

    if (savedId == null) {
      final message = _provider.error;

      if (message != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(message), backgroundColor: AppColors.error),
          );
      }

      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.success,
          content: Text(
            _provider.isEditMode
                ? 'Hayvan bilgileri başarıyla güncellendi.'
                : 'Hayvan kaydı başarıyla oluşturuldu.',
          ),
        ),
      );

    _closeScreen(savedId);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, child) {
        return PopScope<String>(
          canPop: _allowPop || (!_provider.hasChanges && !_provider.isSaving),
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _handleBack();
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              surfaceTintColor: Colors.transparent,
              centerTitle: true,
              leading: IconButton(
                tooltip: 'Geri',
                onPressed: _provider.isSaving ? null : _handleBack,
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.primary,
                ),
              ),
              title: Text(
                _provider.isEditMode ? 'Hayvan Düzenle' : 'Hayvan Ekle',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            body: SafeArea(child: _buildBody()),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    if (_provider.isLoading) {
      return const LoadingView(message: 'Form bilgileri yükleniyor...');
    }

    if (!_provider.isInitialized) {
      return ErrorView(
        message: _provider.error ?? 'Form bilgileri yüklenemedi.',
        onRetry: _initialize,
      );
    }

    if (!_formReady) {
      return const LoadingView();
    }

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildShelterInfo(),

            const SizedBox(height: 20),

            _buildBasicInfo(),

            const SizedBox(height: 20),

            _buildDescription(),

            const SizedBox(height: 20),

            AnimalNeedsForm(key: _needsKey, provider: _provider),

            const SizedBox(height: 20),

            _buildPhotoSection(),

            const SizedBox(height: 28),

            PrimaryButton(
              text: _provider.isEditMode
                  ? 'Değişiklikleri Kaydet'
                  : 'Hayvanı Kaydet',
              isLoading: _provider.isSaving,
              onPressed:
                  _provider.isSaving ||
                      _provider.isLoadingBreeds ||
                      _provider.breedError != null
                  ? null
                  : _saveAnimal,
            ),
          ],
        ),
      ),
    );
  }

  // Barınak bilgileri
  Widget _buildShelterInfo() {
    final shelter = _provider.shelter!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightSage,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.home_work_rounded,
              color: AppColors.primary,
              size: 26,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shelter.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: AppColors.primary,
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Ortak form kartı
  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 24),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            ...children,
          ],
        ),
      ),
    );
  }

  // Temel bilgiler
  Widget _buildBasicInfo() {
    return _buildSection(
      title: 'Temel bilgiler',
      icon: Icons.pets_rounded,
      children: [
        AppTextField(
          controller: _nameController,
          label: 'Hayvan adı',
          hint: 'Hayvanın adını giriniz',
          prefixIcon: Icons.pets_rounded,
          validator: AnimalValidators.validateName,
          enabled: !_provider.isSaving,
        ),

        const SizedBox(height: 20),

        _buildAnimalType(),

        const SizedBox(height: 20),

        _buildBreed(),

        const SizedBox(height: 20),

        _buildGender(),

        const SizedBox(height: 20),

        _buildBirthDate(),

        const SizedBox(height: 20),

        _buildStatus(),
      ],
    );
  }

  // Hayvan türü
  Widget _buildAnimalType() {
    return DropdownButtonFormField<int>(
      initialValue:
          _provider.animalTypes.any(
            (type) => type.id == _provider.selectedTypeId,
          )
          ? _provider.selectedTypeId
          : null,
      isExpanded: true,
      decoration: _inputDecoration(
        label: 'Hayvan türü',
        icon: Icons.category_outlined,
      ),
      hint: const Text('Tür seçiniz'),
      items: _provider.animalTypes.map((type) {
        return DropdownMenuItem<int>(value: type.id, child: Text(type.name));
      }).toList(),
      onChanged: _provider.isSaving
          ? null
          : (value) {
              _provider.selectAnimalType(value);
            },
      validator: (value) {
        return AnimalValidators.validateAnimalType(
          value,
          _provider.animalTypes,
        );
      },
    );
  }

  // Hayvan ırkı
  Widget _buildBreed() {
    if (_provider.isLoadingBreeds) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: LinearProgressIndicator(color: AppColors.primary),
      );
    }

    if (_provider.breedError != null) {
      return Column(
        children: [
          Text(
            _provider.breedError!,
            style: const TextStyle(color: AppColors.error),
          ),
          TextButton.icon(
            onPressed: _provider.loadBreeds,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Tekrar Dene'),
          ),
        ],
      );
    }

    final hasType = _provider.selectedTypeId != null;

    final selectedBreed =
        _provider.breeds.any((breed) => breed.id == _provider.selectedBreedId)
        ? _provider.selectedBreedId
        : null;

    return DropdownButtonFormField<int>(
      key: ValueKey('breed-${_provider.selectedTypeId}'),
      initialValue: hasType ? selectedBreed ?? 0 : null,
      isExpanded: true,
      decoration: _inputDecoration(
        label: 'Hayvan ırkı',
        icon: Icons.pets_outlined,
      ),
      hint: const Text('Irk seçiniz'),
      items: [
        const DropdownMenuItem<int>(value: 0, child: Text('Bilinmiyor')),
        ..._provider.breeds.map((breed) {
          return DropdownMenuItem<int>(
            value: breed.id,
            child: Text(breed.name),
          );
        }),
      ],
      onChanged: !hasType || _provider.isSaving
          ? null
          : (value) {
              _provider.selectBreed(value == 0 ? null : value);
            },
      validator: (value) {
        return AnimalValidators.validateBreed(
          value == 0 ? null : value,
          _provider.selectedTypeId,
          _provider.breeds,
        );
      },
    );
  }

  // Cinsiyet seçimi
  Widget _buildGender() {
    return FormField<String>(
      initialValue: _provider.gender,
      validator: AnimalValidators.validateGender,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Cinsiyet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                _genderChip(
                  label: 'Dişi',
                  value: 'female',
                  icon: Icons.female_rounded,
                  field: field,
                ),
                _genderChip(
                  label: 'Erkek',
                  value: 'male',
                  icon: Icons.male_rounded,
                  field: field,
                ),
              ],
            ),

            if (field.hasError) ...[
              const SizedBox(height: 8),
              Text(
                field.errorText!,
                style: const TextStyle(fontSize: 12, color: AppColors.error),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _genderChip({
    required String label,
    required String value,
    required IconData icon,
    required FormFieldState<String> field,
  }) {
    final selected = _provider.gender == value;

    return ChoiceChip(
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      side: BorderSide(color: selected ? AppColors.primary : AppColors.sage),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      avatar: Icon(
        icon,
        size: 22,
        color: selected ? AppColors.surface : AppColors.primary,
      ),
      label: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: selected ? AppColors.surface : AppColors.primary,
        ),
      ),
      onSelected: _provider.isSaving
          ? null
          : (_) {
              field.didChange(value);
              _provider.setGender(value);
            },
    );
  }

  // Doğum tarihi ve otomatik yaş bilgisi
  Widget _buildBirthDate() {
    final date = _provider.birthDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: _provider.isSaving ? null : _selectBirthDate,
          borderRadius: BorderRadius.circular(16),
          child: InputDecorator(
            decoration:
                _inputDecoration(
                  label: 'Doğum tarihi',
                  icon: Icons.calendar_month_rounded,
                ).copyWith(
                  suffixIcon: date == null
                      ? const Icon(Icons.expand_more_rounded)
                      : IconButton(
                          tooltip: 'Tarihi temizle',
                          onPressed: _provider.isSaving
                              ? null
                              : () {
                                  _provider.setBirthDate(null);
                                },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
            child: Text(
              date == null ? 'Tarih seçiniz' : _formatDate(date),
              style: TextStyle(
                color: date == null
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
              ),
            ),
          ),
        ),

        if (date != null) ...[
          const SizedBox(height: 10),

          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.primary,
                size: 18,
              ),

              const SizedBox(width: 6),

              Expanded(
                child: Text(
                  'Yaş: ${AnimalAgeHelper.formatAge(date)}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  // Salt okunur hayvan durumu
  Widget _buildStatus() {
    final label = switch (_provider.status) {
      'available' => 'Yuva Arıyor',
      'under_treatment' => 'Tedavi Altında',
      'adopted' => 'Sahiplendirildi',
      _ => 'Bilinmiyor',
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightSage,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.home_rounded, color: AppColors.primary),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          const Icon(
            Icons.lock_outline_rounded,
            size: 18,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }

  // Hayvan açıklaması
  Widget _buildDescription() {
    return _buildSection(
      title: 'Hayvan açıklaması',
      icon: Icons.description_outlined,
      children: [
        TextFormField(
          controller: _descriptionController,
          enabled: !_provider.isSaving,
          minLines: 4,
          maxLines: 8,
          keyboardType: TextInputType.multiline,
          decoration:
              _inputDecoration(
                label: 'Açıklama',
                icon: Icons.edit_note_rounded,
              ).copyWith(
                alignLabelWithHint: true,
                hintText:
                    'Hayvanın karakteri, alışkanlıkları ve özel '
                    'durumları hakkında bilgi veriniz.',
              ),
        ),
      ],
    );
  }

  // Fotoğraf yönetimi P-6.10 aşamasında bağlanacak.
  // Hayvan fotoğraflarının yönetimi

  Widget _buildPhotoSection() {
    final animalId = widget.animalId;

    return _buildSection(
      title: 'Fotoğraflar',
      icon: Icons.photo_library_outlined,
      children: [
        if (_provider.isEditMode &&
            animalId != null &&
            widget.onManagePhotos != null)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _provider.isSaving
                  ? null
                  : () async {
                      await widget.onManagePhotos!(animalId);
                    },
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Fotoğrafları Yönet'),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightPink,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  color: AppColors.primary,
                  size: 26,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Hayvanı kaydettikten sonra fotoğraf '
                    'ekleyebilirsiniz.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.primary),
      filled: true,
      fillColor: AppColors.surface,
      errorMaxLines: 3,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.sage),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    );
  }
}
