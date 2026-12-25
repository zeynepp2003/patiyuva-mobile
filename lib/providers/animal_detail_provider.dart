// P-6.7 - Hayvan detay durum yönetimi

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/animal.dart';
import '../models/animal_need.dart';
import '../models/animal_photo.dart';
import '../models/animal_type.dart';
import '../models/breed.dart';
import '../models/shelter.dart';
import '../repositories/animal_repository.dart';

class AnimalDetailProvider extends ChangeNotifier {
  final AnimalRepository _repository;

  AnimalDetailProvider(this._repository);

  // Hayvan detay bilgileri

  Animal? _animal;
  AnimalType? _animalType;
  Breed? _breed;
  AnimalNeed? _animalNeeds;
  Shelter? _shelter;

  List<AnimalPhoto> _photos = [];

  // Yüklenme ve hata durumları

  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _isDisposed = false;
  bool _isNotFound = false;

  String? _errorMessage;

  String? _currentAnimalId;

  // Eski sorgu sonuçlarının engellenmesi

  int _requestId = 0;

  // Salt okunur getter metotları

  Animal? get animal => _animal;

  AnimalType? get animalType => _animalType;

  Breed? get breed => _breed;

  AnimalNeed? get animalNeeds => _animalNeeds;

  Shelter? get shelter => _shelter;

  List<AnimalPhoto> get photos => List.unmodifiable(_photos);

  bool get isLoading => _isLoading;

  bool get isRefreshing => _isRefreshing;

  bool get isNotFound => _isNotFound;

  String? get errorMessage => _errorMessage;

  String? get currentAnimalId => _currentAnimalId;

  bool get hasError => _errorMessage != null;

  bool get hasAnimal => _animal != null;

  bool get hasPhotos => _photos.isNotEmpty;

  bool get hasAnimalNeeds => _animalNeeds != null;

  bool get hasShelter => _shelter != null;

  bool get hasBreed => _breed != null;

  // Sahiplendirme uygunluğu

  bool get isAvailable => _animal?.status == 'available';

  bool get isAdopted => _animal?.status == 'adopted';

  bool get isUnderTreatment => _animal?.status == 'under_treatment';

  // Tür ve ırk bilgileri

  String get typeName => _animalType?.name ?? 'Tür bilgisi bulunmuyor';

  String get breedName => _breed?.name ?? 'Irk bilgisi bulunmuyor';

  // Ana fotoğraf

  AnimalPhoto? get primaryPhoto {
    if (_photos.isEmpty) return null;

    for (final photo in _photos) {
      if (photo.isPrimary) {
        return photo;
      }
    }

    return _photos.first;
  }

  // Güvenli durum bildirimi

  void _notify() {
    if (_isDisposed) return;

    notifyListeners();
  }

  bool _isCurrentRequest(int requestId) {
    return !_isDisposed && requestId == _requestId;
  }

  // Mevcut hayvan bilgilerinin temizlenmesi

  void _clearDetailData() {
    _animal = null;
    _animalType = null;
    _breed = null;
    _animalNeeds = null;
    _shelter = null;
    _photos = [];
  }

  // Hayvan detay bilgilerinin yüklenmesi

  Future<void> loadAnimalDetail(
    String animalId, {
    bool forceRefresh = false,
  }) async {
    if (_isDisposed) return;

    final id = animalId.trim();

    if (id.isEmpty) {
      _requestId++;

      _clearDetailData();

      _currentAnimalId = null;

      _isLoading = false;
      _isRefreshing = false;
      _isNotFound = false;

      _errorMessage = 'Geçersiz hayvan bilgisi.';

      _notify();

      return;
    }

    final sameAnimal = _currentAnimalId == id;

    // Aynı hayvan için devam eden sorguları tekrarlama

    if (sameAnimal && _isLoading) return;

    if (sameAnimal && _isRefreshing) return;

    // Yüklenmiş verileri gereksiz yere tekrar sorgulama

    if (sameAnimal &&
        _animal != null &&
        _errorMessage == null &&
        !forceRefresh) {
      return;
    }

    final requestId = ++_requestId;

    final refreshing = sameAnimal && _animal != null;

    if (!sameAnimal) {
      _clearDetailData();
    }

    _currentAnimalId = id;

    _isLoading = !refreshing;
    _isRefreshing = refreshing;

    _isNotFound = false;
    _errorMessage = null;

    _notify();

    try {
      // İlk olarak hayvan kaydını getir.

      final animal = await _repository.getAnimalById(id);

      if (!_isCurrentRequest(requestId)) return;

      if (animal == null) {
        _clearDetailData();

        _isNotFound = true;

        _errorMessage = 'Hayvan kaydı bulunamadı.';

        return;
      }

      // Birbirinden bağımsız sorguları paralel çalıştır.

      final results = await (
        _repository.getAnimalTypes(),

        animal.breedId == null
            ? Future<List<Breed>>.value(const <Breed>[])
            : _repository.getBreedsByType(animal.animalTypeId),

        _repository.getAnimalPhotos(animal.id),

        _repository.getAnimalNeeds(animal.id),

        _repository.getShelterById(animal.shelterId),
      ).wait;

      if (!_isCurrentRequest(requestId)) return;

      final types = results.$1;
      final breeds = results.$2;
      final photos = results.$3;
      final needs = results.$4;
      final shelter = results.$5;

      // Hayvan türünü belirle.

      AnimalType? selectedType;

      for (final type in types) {
        if (type.id == animal.animalTypeId) {
          selectedType = type;
          break;
        }
      }

      // Hayvanın türüyle uyumlu ırkı belirle.

      Breed? selectedBreed;

      if (animal.breedId != null) {
        for (final breed in breeds) {
          if (breed.id == animal.breedId &&
              breed.animalTypeId == animal.animalTypeId) {
            selectedBreed = breed;
            break;
          }
        }
      }

      // Ana fotoğrafı ilk sıraya yerleştir.

      final orderedPhotos = <AnimalPhoto>[
        ...photos.where((photo) => photo.isPrimary),

        ...photos.where((photo) => !photo.isPrimary),
      ];

      // Tüm sonuçları birlikte güncelle.

      _animal = animal;
      _animalType = selectedType;
      _breed = selectedBreed;
      _photos = orderedPhotos;
      _animalNeeds = needs;
      _shelter = shelter;

      _isNotFound = false;
      _errorMessage = null;
    } catch (error) {
      if (!_isCurrentRequest(requestId)) return;

      _errorMessage =
          'Hayvan bilgileri yüklenemedi. '
          'Lütfen tekrar deneyiniz.';
    } finally {
      if (_isCurrentRequest(requestId)) {
        _isLoading = false;
        _isRefreshing = false;

        _notify();
      }
    }
  }

  // Mevcut hayvan bilgilerini yenile

  Future<void> refreshAnimalDetail() async {
    if (_isDisposed) return;

    final animalId = _currentAnimalId;

    if (animalId == null) return;

    await loadAnimalDetail(animalId, forceRefresh: true);
  }

  // Başarısız işlemi tekrar dene

  Future<void> retry() async {
    if (_isDisposed) return;

    final animalId = _currentAnimalId;

    if (animalId == null) return;

    await loadAnimalDetail(animalId, forceRefresh: true);
  }

  // Hata mesajını temizle

  void clearError() {
    if (_isDisposed) return;

    if (_errorMessage == null) return;

    _errorMessage = null;

    _notify();
  }

  // Detay bilgilerini sıfırla

  void reset() {
    if (_isDisposed) return;

    _requestId++;

    _clearDetailData();

    _currentAnimalId = null;

    _isLoading = false;
    _isRefreshing = false;
    _isNotFound = false;

    _errorMessage = null;

    _notify();
  }

  // Kaynakları serbest bırak

  @override
  void dispose() {
    _isDisposed = true;

    _requestId++;

    _clearDetailData();

    super.dispose();
  }
}
