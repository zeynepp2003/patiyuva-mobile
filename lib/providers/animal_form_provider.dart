// P-6.9 - Hayvan ekleme ve düzenleme durum yönetimi

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/animal.dart';
import '../models/animal_type.dart';
import '../models/breed.dart';
import '../models/shelter.dart';
import '../repositories/animal_repository.dart';
import '../repositories/shelter_repository.dart';
import '../utils/animal_validators.dart';

class AnimalFormProvider extends ChangeNotifier {
  final AnimalRepository _animalRepository;
  final ShelterRepository _shelterRepository;

  final String shelterId;
  final String? animalId;

  AnimalFormProvider(
    this._animalRepository,
    this._shelterRepository, {
    required this.shelterId,
    this.animalId,
  });

  Shelter? _shelter;
  Animal? _existingAnimal;

  List<AnimalType> _animalTypes = [];
  List<Breed> _breeds = [];

  String _name = '';
  String _description = '';
  int? _selectedTypeId;
  int? _selectedBreedId;
  DateTime? _birthDate;
  String? _gender;

  // Bakım ihtiyaçları
  bool _apartmentFriendly = false;
  bool _needsGarden = false;
  bool _childFriendly = false;
  bool _petFriendly = false;
  bool _requiresExperience = false;

  String _dailyMinutes = '';

  // İşlem durumları
  bool _isLoading = false;
  bool _isLoadingBreeds = false;
  bool _isSaving = false;
  bool _isInitialized = false;
  bool _isDisposed = false;

  String? _error;
  String? _breedError;

  int _breedRequestId = 0;

  Object? _initialState;

  // Salt okunur bilgiler
  bool get isEditMode => animalId != null;

  Shelter? get shelter => _shelter;
  Animal? get existingAnimal => _existingAnimal;

  List<AnimalType> get animalTypes => List.unmodifiable(_animalTypes);

  List<Breed> get breeds => List.unmodifiable(_breeds);

  String get name => _name;
  String get description => _description;

  int? get selectedTypeId => _selectedTypeId;
  int? get selectedBreedId => _selectedBreedId;

  DateTime? get birthDate => _birthDate;
  String? get gender => _gender;

  String get status => _existingAnimal?.status ?? 'available';

  bool get apartmentFriendly => _apartmentFriendly;
  bool get needsGarden => _needsGarden;
  bool get childFriendly => _childFriendly;
  bool get petFriendly => _petFriendly;
  bool get requiresExperience => _requiresExperience;

  String get dailyMinutes => _dailyMinutes;

  bool get isLoading => _isLoading;
  bool get isLoadingBreeds => _isLoadingBreeds;
  bool get isSaving => _isSaving;
  bool get isInitialized => _isInitialized;

  String? get error => _error;
  String? get breedError => _breedError;

  bool get hasChanges => _isInitialized && _initialState != _currentState;

  // Formun mevcut değerlerini karşılaştırmak için saklar.
  Object get _currentState => (
    _name,
    _description,
    _selectedTypeId,
    _selectedBreedId,
    _birthDate,
    _gender,
    _apartmentFriendly,
    _needsGarden,
    _childFriendly,
    _petFriendly,
    _requiresExperience,
    _dailyMinutes,
  );

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  // Formun başlangıç verilerini yükler.
  Future<void> initialize() async {
    if (_isDisposed || _isLoading || _isSaving || _isInitialized) {
      return;
    }

    _isLoading = true;
    _error = null;

    _notify();

    try {
      final shelterError = AnimalValidators.validateShelter(shelterId);

      if (shelterError != null) {
        _error = shelterError;
        return;
      }

      final shelters = await _shelterRepository.getManagedShelters();

      if (_isDisposed) return;

      _shelter = null;

      for (final shelter in shelters) {
        if (shelter.id == shelterId) {
          _shelter = shelter;
          break;
        }
      }

      if (_shelter == null) {
        throw const ShelterAccessException();
      }

      await loadAnimalTypes();

      if (_isDisposed) return;

      if (isEditMode) {
        await loadExistingAnimal();
      }

      if (_isDisposed) return;

      _initialState = _currentState;
      _isInitialized = true;
    } catch (error) {
      _error = _getErrorMessage(
        error,
        'Form bilgileri yüklenemedi. Lütfen tekrar deneyiniz.',
      );
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  // Hayvan türlerini getirir.
  Future<void> loadAnimalTypes() async {
    final types = await _animalRepository.getAnimalTypes();

    if (_isDisposed) return;

    _animalTypes = types;

    _notify();
  }

  // Düzenlenecek hayvanın mevcut bilgilerini yükler.
  Future<void> loadExistingAnimal() async {
    final id = animalId;

    if (id == null || _isDisposed || _isSaving) return;

    final animal = await _animalRepository.getAnimalById(id);

    if (_isDisposed) return;

    if (animal == null) {
      throw StateError('Hayvan kaydı bulunamadı.');
    }

    if (animal.shelterId != shelterId) {
      throw const ShelterAccessException();
    }

    final needs = await _animalRepository.getAnimalNeeds(id);

    if (_isDisposed) return;

    _existingAnimal = animal;

    _name = animal.name;
    _description = animal.description ?? '';

    _selectedTypeId = animal.animalTypeId;
    _selectedBreedId = animal.breedId;

    _birthDate = animal.birthDate;
    _gender = animal.gender;

    _apartmentFriendly = needs?.apartmentFriendly ?? false;
    _needsGarden = needs?.needsGarden ?? false;
    _childFriendly = needs?.childFriendly ?? false;
    _petFriendly = needs?.petFriendly ?? false;
    _requiresExperience = needs?.requiresExperience ?? false;

    _dailyMinutes = needs?.requiredDailyMinutes.toString() ?? '';

    await loadBreeds();
  }

  // Tür değiştiğinde önceki ırk seçimini temizler.
  Future<void> selectAnimalType(int? typeId) async {
    if (_isDisposed || _isSaving || !_isInitialized) return;

    if (_selectedTypeId == typeId) return;

    _selectedTypeId = typeId;
    _selectedBreedId = null;

    _breeds = [];
    _breedError = null;

    _notify();

    await loadBreeds();
  }

  // Seçilen türe ait ırkları yükler.
  Future<void> loadBreeds() async {
    if (_isDisposed || _isSaving) return;

    final requestId = ++_breedRequestId;
    final typeId = _selectedTypeId;

    _breedError = null;

    if (typeId == null) {
      _breeds = [];
      _isLoadingBreeds = false;

      _notify();
      return;
    }

    _isLoadingBreeds = true;

    _notify();

    try {
      final result = await _animalRepository.getBreedsByType(typeId);

      if (_isDisposed || requestId != _breedRequestId) {
        return;
      }

      _breeds = result;
    } catch (_) {
      if (_isDisposed || requestId != _breedRequestId) {
        return;
      }

      _breeds = [];

      _breedError = 'Irk bilgileri yüklenemedi. Lütfen tekrar deneyiniz.';
    } finally {
      if (!_isDisposed && requestId == _breedRequestId) {
        _isLoadingBreeds = false;
        _notify();
      }
    }
  }

  void setName(String value) {
    if (_isSaving || _name == value) return;

    _name = value;
    _notify();
  }

  void setDescription(String value) {
    if (_isSaving || _description == value) return;

    _description = value;
    _notify();
  }

  void selectBreed(int? breedId) {
    if (_isSaving || _isLoadingBreeds) return;

    if (_selectedBreedId == breedId) return;

    _selectedBreedId = breedId;
    _notify();
  }

  void setGender(String? value) {
    if (_isSaving || _gender == value) return;

    _gender = value;
    _notify();
  }

  void setBirthDate(DateTime? value) {
    if (_isSaving || _birthDate == value) return;

    _birthDate = value;
    _notify();
  }

  // Bakım ihtiyaçlarını günceller.
  void updateAnimalNeeds({
    bool? apartmentFriendly,
    bool? needsGarden,
    bool? childFriendly,
    bool? petFriendly,
    bool? requiresExperience,
    String? dailyMinutes,
  }) {
    if (_isDisposed || _isSaving) return;

    _apartmentFriendly = apartmentFriendly ?? _apartmentFriendly;

    _needsGarden = needsGarden ?? _needsGarden;
    _childFriendly = childFriendly ?? _childFriendly;
    _petFriendly = petFriendly ?? _petFriendly;

    _requiresExperience = requiresExperience ?? _requiresExperience;

    _dailyMinutes = dailyMinutes ?? _dailyMinutes;

    _notify();
  }

  // Form doğrulamaları
  String? _validateForm() {
    return AnimalValidators.validateShelter(shelterId) ??
        AnimalValidators.validateName(_name) ??
        AnimalValidators.validateAnimalType(_selectedTypeId, _animalTypes) ??
        AnimalValidators.validateBreed(
          _selectedBreedId,
          _selectedTypeId,
          _breeds,
        ) ??
        AnimalValidators.validateGender(_gender) ??
        AnimalValidators.validateBirthDate(_birthDate) ??
        AnimalValidators.validateDailyMinutes(_dailyMinutes);
  }

  // Hayvan kaydını oluşturur veya günceller.
  Future<String?> saveAnimal() async {
    if (_isDisposed ||
        _isSaving ||
        _isLoading ||
        _isLoadingBreeds ||
        !_isInitialized) {
      return null;
    }

    if (_breedError != null) {
      _error = _breedError;
      _notify();
      return null;
    }

    final validationError = _validateForm();

    if (validationError != null) {
      _error = validationError;
      _notify();
      return null;
    }

    _isSaving = true;
    _error = null;

    _notify();

    try {
      final description = _description.trim();

      final minutes = int.parse(_dailyMinutes.trim(), radix: 10);

      final String savedId;

      if (isEditMode) {
        // Düzenleme sırasında kapasite kontrolü uygulanmaz.
        await _animalRepository.updateAnimal(
          animalId: animalId!,
          animalTypeId: _selectedTypeId!,
          breedId: _selectedBreedId,
          name: _name.trim(),
          birthDate: _birthDate,
          gender: _gender!,
          description: description.isEmpty ? null : description,
          apartmentFriendly: _apartmentFriendly,
          needsGarden: _needsGarden,
          childFriendly: _childFriendly,
          petFriendly: _petFriendly,
          requiredDailyMinutes: minutes,
          requiresExperience: _requiresExperience,
        );

        savedId = animalId!;
      } else {
        // Yeni kayıt öncesinde kapasiteyi kontrol eder.
        final occupancy = await _shelterRepository.getShelterOccupancy(
          shelterId,
        );

        if (_isDisposed) return null;

        if (occupancy >= _shelter!.capacity) {
          _error = 'Barınak kapasitesi dolmuştur.';
          return null;
        }

        savedId = await _animalRepository.createAnimal(
          shelterId: shelterId,
          animalTypeId: _selectedTypeId!,
          breedId: _selectedBreedId,
          name: _name.trim(),
          birthDate: _birthDate,
          gender: _gender!,
          description: description.isEmpty ? null : description,
          apartmentFriendly: _apartmentFriendly,
          needsGarden: _needsGarden,
          childFriendly: _childFriendly,
          petFriendly: _petFriendly,
          requiredDailyMinutes: minutes,
          requiresExperience: _requiresExperience,
        );
      }

      if (_isDisposed) return null;

      _initialState = _currentState;

      return savedId;
    } catch (error) {
      _error = _getErrorMessage(
        error,
        'Hayvan bilgileri kaydedilemedi. Lütfen tekrar deneyiniz.',
      );

      return null;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  // Veritabanı hatalarını kullanıcı mesajlarına dönüştürür.
  String _getErrorMessage(Object error, String fallback) {
    if (error is ShelterAccessException) {
      return 'Bu işlem için yetkiniz bulunmamaktadır.';
    }

    if (error is StateError && error.message == 'Hayvan kaydı bulunamadı.') {
      return 'Hayvan kaydı bulunamadı.';
    }

    if (error is PostgrestException) {
      if (error.code == '42501') {
        return 'Bu işlem için yetkiniz bulunmamaktadır.';
      }

      if (error.code == 'P0002') {
        return 'Hayvan kaydı bulunamadı.';
      }

      if (error.message.toLowerCase().contains('kapasite')) {
        return 'Barınak kapasitesi dolmuştur.';
      }

      if (error.code == '23514' ||
          error.code == '23503' ||
          error.code == '22023') {
        return 'Girilen hayvan bilgilerini kontrol ediniz.';
      }
    }

    return fallback;
  }

  void clearError() {
    if (_error == null) return;

    _error = null;
    _notify();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _breedRequestId++;

    super.dispose();
  }
}
