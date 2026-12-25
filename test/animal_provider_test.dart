// P-6.3 - Hayvan durum yönetimi birim testleri

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:patiyuva_mobile/models/animal.dart';
import 'package:patiyuva_mobile/models/animal_card_data.dart';
import 'package:patiyuva_mobile/models/animal_page_result.dart';
import 'package:patiyuva_mobile/models/animal_type.dart';
import 'package:patiyuva_mobile/providers/animal_provider.dart';
import 'package:patiyuva_mobile/repositories/animal_repository.dart';

// Testlerde kullanılacak örnek hayvan verisi
AnimalCardData createAnimal(String id) {
  return AnimalCardData(
    animal: Animal(
      id: id,
      shelterId: 'shelter-1',
      animalTypeId: 1,
      name: 'Hayvan $id',
      gender: 'female',
      status: 'available',
      createdAt: DateTime(2026, 12, 25),
    ),
    typeName: 'Kedi',
    shelterCity: 'Gaziantep',
  );
}

// Gerçek Supabase bağlantısı gerektirmeyen repository
class FakeAnimalRepository extends Fake implements AnimalRepository {
  int typeCallCount = 0;
  int recentCallCount = 0;
  int animalCallCount = 0;

  bool failTypes = false;
  bool failRecent = false;
  bool failAnimals = false;

  int totalCount = 25;

  String lastSearchQuery = '';
  List<int>? lastTypeIds;
  int? lastMinAge;
  int? lastMaxAge;
  String? lastGender;
  int lastPage = 1;

  bool duplicateFirstItem = false;

  Future<AnimalPageResult> Function(String)? customPageHandler;

  @override
  Future<List<AnimalType>> getAnimalTypes() async {
    typeCallCount++;

    if (failTypes) {
      throw Exception('Tür yükleme hatası');
    }

    return [
      AnimalType(id: 1, name: 'Kedi'),
      AnimalType(id: 2, name: 'Köpek'),
      AnimalType(id: 3, name: 'Kuş'),
      AnimalType(id: 4, name: 'Tavşan'),
      AnimalType(id: 5, name: 'Diğer'),
    ];
  }

  @override
  Future<List<AnimalCardData>> getRecentAnimals({
    Iterable<int>? animalTypeIds,
  }) async {
    recentCallCount++;
    lastTypeIds = animalTypeIds?.toList();

    if (failRecent) {
      throw Exception('Son hayvanlar yüklenemedi');
    }

    return List.generate(6, (index) => createAnimal('recent-$index'));
  }

  @override
  Future<AnimalPageResult> getAvailableAnimalsPage({
    String searchQuery = '',
    Iterable<int>? animalTypeIds,
    int? minAge,
    int? maxAge,
    String? gender,
    int page = 1,
    int pageSize = 12,
  }) async {
    animalCallCount++;

    lastSearchQuery = searchQuery;
    lastTypeIds = animalTypeIds?.toList();
    lastMinAge = minAge;
    lastMaxAge = maxAge;
    lastGender = gender;
    lastPage = page;

    if (failAnimals) {
      throw Exception('Hayvanlar yüklenemedi');
    }

    if (customPageHandler != null) {
      return customPageHandler!(searchQuery);
    }

    final start = (page - 1) * pageSize;

    final count = (totalCount - start).clamp(0, pageSize).toInt();

    final items = List.generate(
      count,
      (index) => createAnimal('${start + index}'),
    );

    if (duplicateFirstItem && page > 1 && items.isNotEmpty) {
      items[0] = createAnimal('0');
    }

    return AnimalPageResult(
      items: items,
      totalCount: totalCount,
      page: page,
      pageSize: pageSize,
    );
  }
}

void main() {
  late FakeAnimalRepository repository;
  late AnimalProvider provider;

  setUp(() {
    repository = FakeAnimalRepository();
    provider = AnimalProvider(repository);
  });

  tearDown(() {
    provider.dispose();
  });

  group('Başlangıç durumu', () {
    test('Başlangıç değerleri doğrudur', () {
      expect(provider.animals, isEmpty);
      expect(provider.recentAnimals, isEmpty);
      expect(provider.animalTypes, isEmpty);
      expect(provider.searchQuery, isEmpty);
      expect(provider.currentPage, 1);
      expect(provider.pageSize, 12);
      expect(provider.totalCount, 0);
      expect(provider.hasActiveFilters, isFalse);
      expect(provider.isLoadingAnimals, isFalse);
      expect(provider.isLoadingRecent, isFalse);
    });

    test('Başlangıç kategorileri Tümü olarak seçilir', () {
      expect(provider.selectedCategory, AnimalCategory.all);
      expect(provider.exploreCategory, AnimalCategory.all);
    });
  });

  group('Hayvan türleri', () {
    test('Hayvan türleri yüklenir', () async {
      await provider.loadAnimalTypes();

      expect(provider.animalTypes.length, 5);
      expect(provider.typesError, isNull);
      expect(provider.isLoadingTypes, isFalse);
    });

    test('Yüklenen türler gereksiz yere tekrar sorgulanmaz', () async {
      await provider.loadAnimalTypes();
      await provider.loadAnimalTypes();

      expect(repository.typeCallCount, 1);
    });

    test('Türler zorunlu olarak yenilenebilir', () async {
      await provider.loadAnimalTypes();

      await provider.loadAnimalTypes(forceRefresh: true);

      expect(repository.typeCallCount, 2);
    });

    test('Tür yükleme hatası yönetilir', () async {
      repository.failTypes = true;

      await provider.loadAnimalTypes();

      expect(provider.typesError, isNotNull);
      expect(provider.animalTypes, isEmpty);
      expect(provider.isLoadingTypes, isFalse);
    });

    test('Tür yükleme hatasından sonra tekrar denenebilir', () async {
      repository.failTypes = true;

      await provider.loadAnimalTypes();

      repository.failTypes = false;

      await provider.loadAnimalTypes();

      expect(provider.animalTypes.length, 5);
      expect(provider.typesError, isNull);
    });
  });

  group('Ana sayfa hayvanları', () {
    test('Son eklenen 6 hayvan yüklenir', () async {
      await provider.loadRecentAnimals();

      expect(provider.recentAnimals.length, 6);
      expect(provider.recentError, isNull);
    });

    test('Ana sayfa gereksiz yere tekrar yüklenmez', () async {
      await provider.loadRecentAnimals();
      await provider.loadRecentAnimals();

      expect(repository.recentCallCount, 1);
    });

    test('Kedi kategorisi seçilir', () async {
      await provider.selectCategory(AnimalCategory.cat);

      expect(provider.selectedCategory, AnimalCategory.cat);
      expect(repository.lastTypeIds, [1]);
    });

    test('Köpek kategorisi seçilir', () async {
      await provider.selectCategory(AnimalCategory.dog);

      expect(provider.selectedCategory, AnimalCategory.dog);
      expect(repository.lastTypeIds, [2]);
    });

    test('Diğer kategorisi kedi ve köpek dışındaki türleri getirir', () async {
      await provider.selectCategory(AnimalCategory.other);

      expect(repository.lastTypeIds, [3, 4, 5]);
    });

    test('Aynı kategori tekrar sorgulanmaz', () async {
      await provider.selectCategory(AnimalCategory.cat);
      await provider.selectCategory(AnimalCategory.cat);

      expect(repository.recentCallCount, 1);
    });

    test('Tümü kategorisinde tür filtresi kaldırılır', () async {
      await provider.selectCategory(AnimalCategory.cat);
      await provider.selectCategory(AnimalCategory.all);

      expect(repository.lastTypeIds, isNull);
    });

    test('Ana sayfa yenilenir', () async {
      await provider.loadRecentAnimals();
      await provider.refreshRecentAnimals();

      expect(repository.recentCallCount, 2);
      expect(provider.isRefreshingRecent, isFalse);
    });

    test('Ana sayfa yükleme hatası yönetilir', () async {
      repository.failRecent = true;

      await provider.loadRecentAnimals();

      expect(provider.recentError, isNotNull);
      expect(provider.isLoadingRecent, isFalse);
    });
  });

  group('Keşfet ekranı', () {
    test('İlk sayfada 12 hayvan yüklenir', () async {
      await provider.loadAnimals();

      expect(provider.animals.length, 12);
      expect(provider.currentPage, 1);
      expect(provider.totalCount, 25);
      expect(provider.hasMore, isTrue);
    });

    test('Boş sonuç hata olarak değerlendirilmez', () async {
      repository.totalCount = 0;

      await provider.loadAnimals();

      expect(provider.animals, isEmpty);
      expect(provider.animalsError, isNull);
      expect(provider.hasMore, isFalse);
    });

    test('Keşfet ve ana sayfa kategorileri bağımsızdır', () async {
      await provider.selectCategory(AnimalCategory.cat);

      await provider.selectExploreCategory(AnimalCategory.dog);

      expect(provider.selectedCategory, AnimalCategory.cat);
      expect(provider.exploreCategory, AnimalCategory.dog);
    });

    test('Keşfet listesi ana sayfa listesini değiştirmez', () async {
      await provider.loadRecentAnimals();
      await provider.loadAnimals();

      expect(provider.recentAnimals.length, 6);
      expect(provider.animals.length, 12);
    });

    test('Bağlantı hatasında hata mesajı gösterilir', () async {
      repository.failAnimals = true;

      await provider.loadAnimals();

      expect(provider.animalsError, isNotNull);
      expect(provider.isLoadingAnimals, isFalse);
    });

    test('Hata sonrasında tekrar yükleme yapılır', () async {
      repository.failAnimals = true;

      await provider.loadAnimals();

      repository.failAnimals = false;

      await provider.loadAnimals();

      expect(provider.animals.length, 12);
      expect(provider.animalsError, isNull);
    });
  });

  group('Arama işlemleri', () {
    testWidgets('Arama 400 milisaniye sonra gerçekleştirilir', (tester) async {
      provider.setSearchQuery('Pamuk');

      await tester.pump(const Duration(milliseconds: 399));

      expect(repository.animalCallCount, 0);

      await tester.pump(const Duration(milliseconds: 1));

      expect(repository.animalCallCount, 1);
      expect(repository.lastSearchQuery, 'Pamuk');
    });

    testWidgets('Hızlı yazılan metinde yalnızca son sorgu gönderilir', (
      tester,
    ) async {
      provider.setSearchQuery('P');
      provider.setSearchQuery('Pa');
      provider.setSearchQuery('Pam');
      provider.setSearchQuery('Pamuk');

      await tester.pump(const Duration(milliseconds: 400));

      expect(repository.animalCallCount, 1);
      expect(repository.lastSearchQuery, 'Pamuk');
    });

    test('Arama metnindeki boşluklar temizlenir', () async {
      provider.setSearchQuery('  Tarçın  ');

      await provider.submitSearch();

      expect(provider.searchQuery, 'Tarçın');
      expect(repository.lastSearchQuery, 'Tarçın');
    });

    test('Arama beklemeden gerçekleştirilebilir', () async {
      provider.setSearchQuery('Luna');

      await provider.submitSearch();

      expect(repository.animalCallCount, 1);
      expect(repository.lastSearchQuery, 'Luna');
    });
  });

  group('Filtreleme işlemleri', () {
    test('Birden fazla filtre birlikte uygulanır', () async {
      await provider.applyFilters(
        animalTypeIds: [1],
        minAge: 1,
        maxAge: 5,
        gender: 'female',
        category: AnimalCategory.cat,
      );

      expect(repository.lastTypeIds, [1]);
      expect(repository.lastMinAge, 1);
      expect(repository.lastMaxAge, 5);
      expect(repository.lastGender, 'female');
    });

    test('Geçersiz yaş aralığında sorgu gönderilmez', () async {
      await provider.applyFilters(minAge: 8, maxAge: 3);

      expect(provider.filterError, isNotNull);
      expect(repository.animalCallCount, 0);
    });

    test('Geçersiz cinsiyet reddedilir', () async {
      await provider.applyFilters(gender: 'invalid');

      expect(provider.filterError, isNotNull);
      expect(repository.animalCallCount, 0);
    });

    test('Yaş aralığı tek filtre olarak sayılır', () async {
      await provider.applyFilters(minAge: 1, maxAge: 5);

      expect(provider.activeFilterCount, 1);
    });

    test('Aktif filtre sayısı doğru hesaplanır', () async {
      await provider.applyFilters(
        animalTypeIds: [1],
        minAge: 1,
        maxAge: 5,
        gender: 'female',
        category: AnimalCategory.cat,
      );

      expect(provider.activeFilterCount, 3);
      expect(provider.hasActiveFilters, isTrue);
    });

    test('Filtre temizleme arama metnini korur', () async {
      provider.setSearchQuery('Pamuk');

      await provider.applyFilters(gender: 'female');

      await provider.clearFilters();

      expect(provider.searchQuery, 'Pamuk');
      expect(provider.gender, isNull);
      expect(provider.hasActiveFilters, isFalse);
    });

    test('Arama ve filtreler birlikte sıfırlanır', () async {
      provider.setSearchQuery('Pamuk');

      await provider.applyFilters(gender: 'female', minAge: 2);

      await provider.resetSearchAndFilters();

      expect(provider.searchQuery, isEmpty);
      expect(provider.gender, isNull);
      expect(provider.minAge, isNull);
      expect(provider.activeFilterCount, 0);
    });

    test('Aynı filtreler gereksiz sorgu oluşturmaz', () async {
      await provider.applyFilters(gender: 'male');
      await provider.applyFilters(gender: 'male');

      expect(repository.animalCallCount, 1);
    });
  });

  group('Sayfalama işlemleri', () {
    test('İkinci sayfa mevcut listeye eklenir', () async {
      await provider.loadAnimals();
      await provider.loadMoreAnimals();

      expect(provider.animals.length, 24);
      expect(provider.currentPage, 2);
      expect(provider.hasMore, isTrue);
    });

    test('Son sayfa doğru belirlenir', () async {
      await provider.loadAnimals();
      await provider.loadMoreAnimals();
      await provider.loadMoreAnimals();

      expect(provider.animals.length, 25);
      expect(provider.currentPage, 3);
      expect(provider.hasMore, isFalse);
    });

    test('Son sayfadan sonra yeni sorgu gönderilmez', () async {
      repository.totalCount = 12;

      await provider.loadAnimals();
      await provider.loadMoreAnimals();

      expect(repository.animalCallCount, 1);
    });

    test('Tekrarlanan hayvanlar listeye eklenmez', () async {
      repository.duplicateFirstItem = true;

      await provider.loadAnimals();
      await provider.loadMoreAnimals();

      expect(provider.animals.length, 23);

      final ids = provider.animals.map((item) => item.animal.id).toSet();

      expect(ids.length, provider.animals.length);
    });

    test('Sayfalama hatasında mevcut liste korunur', () async {
      await provider.loadAnimals();

      repository.failAnimals = true;

      await provider.loadMoreAnimals();

      expect(provider.animals.length, 12);
      expect(provider.currentPage, 1);
      expect(provider.loadMoreError, isNotNull);
    });

    test('Sayfalama hatasından sonra tekrar denenebilir', () async {
      await provider.loadAnimals();

      repository.failAnimals = true;

      await provider.loadMoreAnimals();

      repository.failAnimals = false;

      await provider.loadMoreAnimals();

      expect(provider.currentPage, 2);
      expect(provider.animals.length, 24);
      expect(provider.loadMoreError, isNull);
    });
  });

  group('Yenileme işlemleri', () {
    test('Yenileme işlemi ilk sayfaya döner', () async {
      await provider.loadAnimals();
      await provider.loadMoreAnimals();
      await provider.refreshAnimals();

      expect(provider.currentPage, 1);
      expect(provider.animals.length, 12);
      expect(provider.isRefreshing, isFalse);
    });

    test('Yenileme sırasında filtreler korunur', () async {
      await provider.applyFilters(minAge: 2, gender: 'female');

      await provider.refreshAnimals();

      expect(repository.lastMinAge, 2);
      expect(repository.lastGender, 'female');
    });

    test('Yenileme hatasında mevcut kayıtlar korunur', () async {
      await provider.loadAnimals();

      repository.failAnimals = true;

      await provider.refreshAnimals();

      expect(provider.animals.length, 12);
      expect(provider.animalsError, isNotNull);
    });

    test('Hata mesajları temizlenebilir', () async {
      repository.failAnimals = true;

      await provider.loadAnimals();

      provider.clearErrors();

      expect(provider.animalsError, isNull);
    });
  });

  group('Eş zamanlı istekler', () {
    test('Eski sorgu yeni sonuçların üzerine yazılmaz', () async {
      final first = Completer<AnimalPageResult>();
      final second = Completer<AnimalPageResult>();

      repository.customPageHandler = (query) {
        if (query == 'Kedi') {
          return first.future;
        }

        return second.future;
      };

      provider.setSearchQuery('Kedi');
      final firstRequest = provider.submitSearch();

      provider.setSearchQuery('Köpek');
      final secondRequest = provider.submitSearch();

      second.complete(
        AnimalPageResult(
          items: [createAnimal('new')],
          totalCount: 1,
          page: 1,
          pageSize: 12,
        ),
      );

      await secondRequest;

      first.complete(
        AnimalPageResult(
          items: [createAnimal('old')],
          totalCount: 1,
          page: 1,
          pageSize: 12,
        ),
      );

      await firstRequest;

      expect(provider.animals.single.animal.id, 'new');
      expect(provider.searchQuery, 'Köpek');
    });

    test('Aynı anda iki sayfalama isteği gönderilmez', () async {
      await provider.loadAnimals();

      await Future.wait([
        provider.loadMoreAnimals(),
        provider.loadMoreAnimals(),
      ]);

      expect(repository.animalCallCount, 2);
      expect(provider.currentPage, 2);
    });

    test('Dispose sonrasında bildirim gönderilmez', () async {
      final localProvider = AnimalProvider(repository);

      final completer = Completer<AnimalPageResult>();

      repository.customPageHandler = (_) => completer.future;

      int notificationCount = 0;

      localProvider.addListener(() {
        notificationCount++;
      });

      final operation = localProvider.loadAnimals();

      final countBeforeDispose = notificationCount;

      localProvider.dispose();

      completer.complete(
        AnimalPageResult(items: [], totalCount: 0, page: 1, pageSize: 12),
      );

      await operation;

      expect(notificationCount, countBeforeDispose);
    });
  });
}
