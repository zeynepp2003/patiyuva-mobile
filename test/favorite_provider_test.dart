// P-7.3 - Favori durum yönetimi birim testleri

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:patiyuva_mobile/models/animal_card_data.dart';
import 'package:patiyuva_mobile/providers/favorite_provider.dart';
import 'package:patiyuva_mobile/repositories/favorite_repository.dart';

import 'animal_provider_test.dart' show createAnimal;

// Gerçek Supabase bağlantısı gerektirmeyen veri kaynağı

class FakeFavoriteRepository extends Fake implements FavoriteRepository {
  Set<String> ids = {};

  int idsCallCount = 0;
  int listCallCount = 0;
  int addCallCount = 0;
  int removeCallCount = 0;

  bool failIds = false;
  bool failList = false;
  bool failAdd = false;
  bool failRemove = false;

  int lastPage = 0;
  int lastPageSize = 0;

  Completer<Set<String>>? pendingIds;

  Completer<List<AnimalCardData>>? pendingList;

  Completer<void>? pendingAdd;
  Completer<void>? pendingRemove;

  @override
  Future<Set<String>> getFavoriteAnimalIds() async {
    idsCallCount++;

    if (failIds) {
      throw const FavoriteException('Favorileriniz yüklenemedi.');
    }

    if (pendingIds != null) {
      return pendingIds!.future;
    }

    return Set.of(ids);
  }

  @override
  Future<List<AnimalCardData>> getFavoriteAnimals({
    int page = 1,
    int pageSize = 12,
  }) async {
    listCallCount++;

    lastPage = page;
    lastPageSize = pageSize;

    if (failList) {
      throw const FavoriteException('Favori listesi yüklenemedi.');
    }

    if (pendingList != null) {
      return pendingList!.future;
    }

    final start = (page - 1) * pageSize;

    return ids.skip(start).take(pageSize).map(createAnimal).toList();
  }

  @override
  Future<void> addFavorite(String animalId) async {
    addCallCount++;

    if (failAdd) {
      throw const FavoriteException('Hayvan favorilere eklenemedi.');
    }

    if (pendingAdd != null) {
      await pendingAdd!.future;
    }

    ids.add(animalId);
  }

  @override
  Future<void> removeFavorite(String animalId) async {
    removeCallCount++;

    if (failRemove) {
      throw const FavoriteException('Hayvan favorilerden çıkarılamadı.');
    }

    if (pendingRemove != null) {
      await pendingRemove!.future;
    }

    ids.remove(animalId);
  }
}

void main() {
  late FakeFavoriteRepository repository;
  late FavoriteProvider provider;

  setUp(() {
    repository = FakeFavoriteRepository();
    provider = FavoriteProvider(repository);
  });

  tearDown(() {
    provider.dispose();
  });

  // Başlangıç ve oturum kontrolleri

  group('Favori başlangıç durumu', () {
    test('Başlangıç değerleri doğrudur', () {
      expect(provider.favoriteAnimalIds, isEmpty);
      expect(provider.favoriteAnimals, isEmpty);
      expect(provider.favoriteCount, 0);
      expect(provider.isInitialized, isFalse);
      expect(provider.isInitializing, isFalse);
      expect(provider.isLoading, isFalse);
      expect(provider.isRefreshing, isFalse);
      expect(provider.isLoadingMore, isFalse);
      expect(provider.hasMore, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.actionError, isNull);
    });

    test('Favori kimlikleri yüklenir', () async {
      repository.ids = {'1', '2', '3'};

      await provider.initialize();

      expect(provider.isInitialized, isTrue);
      expect(provider.favoriteCount, 3);
      expect(provider.isFavorite('1'), isTrue);
      expect(provider.isFavorite('4'), isFalse);
    });

    test('Tekrarlanan başlatma engellenir', () async {
      await provider.initialize();
      await provider.initialize();

      expect(repository.idsCallCount, 1);
    });

    test('Başlatma sırasında yükleme durumu gösterilir', () async {
      repository.pendingIds = Completer<Set<String>>();

      final operation = provider.initialize();

      expect(provider.isInitializing, isTrue);

      repository.pendingIds!.complete({'1'});

      await operation;

      expect(provider.isInitializing, isFalse);
      expect(provider.isInitialized, isTrue);
    });

    test('Başlatma hatası yönetilir', () async {
      repository.failIds = true;

      await provider.initialize();

      expect(provider.isInitialized, isFalse);
      expect(provider.isInitializing, isFalse);
      expect(provider.errorMessage, isNotNull);
    });

    test('Başlatma hatasından sonra tekrar denenebilir', () async {
      repository.failIds = true;

      await provider.initialize();

      repository.failIds = false;
      repository.ids = {'1'};

      await provider.initialize();

      expect(provider.isInitialized, isTrue);
      expect(provider.errorMessage, isNull);
      expect(provider.favoriteCount, 1);
    });

    test('Başlatılmadan favori işlemi yapılamaz', () async {
      final result = await provider.toggleFavorite('1');

      expect(result, isFalse);
      expect(repository.addCallCount, 0);
    });
  });

  // Favorilere ekleme ve çıkarma

  group('Favori işlemleri', () {
    test('Hayvan favorilere eklenir', () async {
      await provider.initialize();

      final result = await provider.toggleFavorite('1');

      expect(result, isTrue);
      expect(provider.isFavorite('1'), isTrue);
      expect(provider.favoriteCount, 1);
      expect(repository.addCallCount, 1);
    });

    test('Hayvan favorilerden çıkarılır', () async {
      repository.ids = {'1'};

      await provider.initialize();

      final result = await provider.toggleFavorite('1');

      expect(result, isTrue);
      expect(provider.isFavorite('1'), isFalse);
      expect(provider.favoriteCount, 0);
      expect(repository.removeCallCount, 1);
    });

    test('Boş hayvan kimliği reddedilir', () async {
      await provider.initialize();

      final result = await provider.toggleFavorite('   ');

      expect(result, isFalse);
      expect(repository.addCallCount, 0);
    });

    test('Hayvan kimliğinin boşlukları temizlenir', () async {
      await provider.initialize();

      await provider.toggleFavorite('  1  ');

      expect(provider.isFavorite('1'), isTrue);
      expect(repository.ids, contains('1'));
    });

    test('Favori sayısı doğru güncellenir', () async {
      await provider.initialize();

      await provider.toggleFavorite('1');
      await provider.toggleFavorite('2');
      await provider.toggleFavorite('3');

      expect(provider.favoriteCount, 3);

      await provider.toggleFavorite('2');

      expect(provider.favoriteCount, 2);
    });

    test('Başarısız eklemede önceki durum korunur', () async {
      repository.failAdd = true;

      await provider.initialize();

      final result = await provider.toggleFavorite('1');

      expect(result, isFalse);
      expect(provider.favoriteCount, 0);
      expect(provider.isFavorite('1'), isFalse);
      expect(provider.actionError, isNotNull);
      expect(provider.isProcessing('1'), isFalse);
    });

    test('Başarısız çıkarmada favori korunur', () async {
      repository.ids = {'1'};
      repository.failRemove = true;

      await provider.initialize();

      final result = await provider.toggleFavorite('1');

      expect(result, isFalse);
      expect(provider.isFavorite('1'), isTrue);
      expect(provider.favoriteCount, 1);
      expect(provider.actionError, isNotNull);
    });

    test('İşlem hatası temizlenebilir', () async {
      repository.failAdd = true;

      await provider.initialize();
      await provider.toggleFavorite('1');

      provider.clearActionError();

      expect(provider.actionError, isNull);
    });

    test('Aynı hayvana tekrarlanan istek engellenir', () async {
      await provider.initialize();

      repository.pendingAdd = Completer<void>();

      final first = provider.toggleFavorite('1');

      expect(provider.isProcessing('1'), isTrue);

      final second = await provider.toggleFavorite('1');

      expect(second, isFalse);
      expect(repository.addCallCount, 1);

      repository.pendingAdd!.complete();

      await first;

      expect(provider.isProcessing('1'), isFalse);
      expect(provider.favoriteCount, 1);
    });

    test('Farklı hayvanlarda eş zamanlı işlem yapılabilir', () async {
      await provider.initialize();

      repository.pendingAdd = Completer<void>();

      final first = provider.toggleFavorite('1');
      final second = provider.toggleFavorite('2');

      expect(provider.isProcessing('1'), isTrue);
      expect(provider.isProcessing('2'), isTrue);
      expect(repository.addCallCount, 2);

      repository.pendingAdd!.complete();

      await Future.wait([first, second]);

      expect(provider.favoriteCount, 2);
      expect(provider.isProcessing('1'), isFalse);
      expect(provider.isProcessing('2'), isFalse);
    });
  });

  // Listeleme ve sayfalama

  group('Favori listesi', () {
    test('Favori listesi yüklenir', () async {
      repository.ids = {'1', '2'};

      await provider.initialize();
      await provider.loadFavorites();

      expect(provider.favoriteAnimals.length, 2);
      expect(provider.currentPage, 1);
      expect(provider.hasMore, isFalse);
    });

    test('Boş favori listesi desteklenir', () async {
      await provider.initialize();
      await provider.loadFavorites();

      expect(provider.favoriteAnimals, isEmpty);
      expect(provider.errorMessage, isNull);
      expect(provider.isLoading, isFalse);
    });

    test('Varsayılan sayfa boyutu 12 olur', () async {
      await provider.initialize();
      await provider.loadFavorites();

      expect(repository.lastPage, 1);
      expect(repository.lastPageSize, 12);
    });

    test('Gereksiz listeleme isteği gönderilmez', () async {
      await provider.initialize();

      await provider.loadFavorites();
      await provider.loadFavorites();

      expect(repository.listCallCount, 1);
    });

    test('Favori sayısı yüklenen sayfayla sınırlı değildir', () async {
      repository.ids = Set.from(List.generate(25, (index) => '$index'));

      await provider.initialize();
      await provider.loadFavorites();

      expect(provider.favoriteCount, 25);
      expect(provider.favoriteAnimals.length, 12);
      expect(provider.hasMore, isTrue);
    });

    test('Sonraki sayfa mevcut listeye eklenir', () async {
      repository.ids = Set.from(List.generate(20, (index) => '$index'));

      await provider.initialize();
      await provider.loadFavorites();
      await provider.loadMoreFavorites();

      expect(provider.favoriteAnimals.length, 20);
      expect(provider.currentPage, 2);
      expect(provider.hasMore, isFalse);
    });

    test('Son sayfadan sonra yeni istek gönderilmez', () async {
      repository.ids = {'1', '2'};

      await provider.initialize();
      await provider.loadFavorites();
      await provider.loadMoreFavorites();

      expect(repository.listCallCount, 1);
    });

    test('Sayfalama hatasında mevcut liste korunur', () async {
      repository.ids = Set.from(List.generate(20, (index) => '$index'));

      await provider.initialize();
      await provider.loadFavorites();

      repository.failList = true;

      await provider.loadMoreFavorites();

      expect(provider.favoriteAnimals.length, 12);
      expect(provider.loadMoreError, isNotNull);
      expect(provider.currentPage, 1);
      expect(provider.isLoadingMore, isFalse);
    });

    test('Liste yükleme hatası yönetilir', () async {
      repository.failList = true;

      await provider.initialize();
      await provider.loadFavorites();

      expect(provider.errorMessage, isNotNull);
      expect(provider.isLoading, isFalse);
    });

    test('Favori listesi yenilenir', () async {
      repository.ids = {'1'};

      await provider.initialize();
      await provider.loadFavorites();

      repository.ids = {'1', '2', '3'};

      await provider.refreshFavorites();

      expect(provider.favoriteCount, 3);
      expect(provider.favoriteAnimals.length, 3);
      expect(provider.isRefreshing, isFalse);
    });

    test('Yenileme hatasında mevcut liste korunur', () async {
      repository.ids = {'1'};

      await provider.initialize();
      await provider.loadFavorites();

      repository.failIds = true;

      await provider.refreshFavorites();

      expect(provider.favoriteAnimals.length, 1);
      expect(provider.favoriteCount, 1);
      expect(provider.errorMessage, isNotNull);
      expect(provider.isRefreshing, isFalse);
    });

    test('Favori eklenince açık liste güncellenir', () async {
      await provider.initialize();
      await provider.loadFavorites();

      await provider.toggleFavorite('1');

      expect(provider.favoriteAnimals.length, 1);
      expect(provider.favoriteAnimals.first.animal.id, '1');
    });

    test('Son favori çıkarıldığında liste boşalır', () async {
      repository.ids = {'1'};

      await provider.initialize();
      await provider.loadFavorites();

      await provider.toggleFavorite('1');

      expect(provider.favoriteAnimals, isEmpty);
      expect(provider.favoriteCount, 0);
    });

    test('Başarılı kayıt liste hatasından etkilenmez', () async {
      await provider.initialize();
      await provider.loadFavorites();

      repository.failList = true;

      final result = await provider.toggleFavorite('1');

      expect(result, isTrue);
      expect(provider.isFavorite('1'), isTrue);
      expect(provider.errorMessage, isNotNull);
    });
  });

  // Oturum değişiklikleri ve asenkron işlem güvenliği

  group('Favori oturum yönetimi', () {
    test('Oturum kapatıldığında bellek temizlenir', () async {
      repository.ids = {'1', '2'};

      await provider.initialize();
      await provider.loadFavorites();

      provider.reset();

      expect(provider.favoriteAnimalIds, isEmpty);
      expect(provider.favoriteAnimals, isEmpty);
      expect(provider.favoriteCount, 0);
      expect(provider.isInitialized, isFalse);
      expect(provider.currentPage, 0);
      expect(provider.errorMessage, isNull);
      expect(provider.actionError, isNull);
    });

    test('Oturum kapatılması veritabanı kaydını silmez', () async {
      repository.ids = {'1', '2'};

      await provider.initialize();

      provider.reset();

      expect(repository.ids.length, 2);
      expect(repository.removeCallCount, 0);
    });

    test('Yeni kullanıcı önceki favorileri görmez', () async {
      repository.ids = {'1', '2'};

      await provider.initialize();

      provider.reset();

      repository.ids = {'3'};

      await provider.initialize();

      expect(provider.favoriteCount, 1);
      expect(provider.isFavorite('1'), isFalse);
      expect(provider.isFavorite('3'), isTrue);
    });

    test('Eski oturumun sorgusu yeni oturumu değiştiremez', () async {
      final pending = Completer<Set<String>>();

      repository.pendingIds = pending;

      final oldRequest = provider.initialize();

      provider.reset();

      repository.pendingIds = null;
      repository.ids = {'2'};

      await provider.initialize();

      pending.complete({'1'});

      await oldRequest;

      expect(provider.favoriteAnimalIds, {'2'});
    });

    test('Çıkış sonrasında tamamlanan ekleme belleği değiştirmez', () async {
      await provider.initialize();

      repository.pendingAdd = Completer<void>();

      final operation = provider.toggleFavorite('1');

      provider.reset();

      repository.pendingAdd!.complete();

      final result = await operation;

      expect(result, isFalse);
      expect(provider.favoriteCount, 0);
      expect(provider.isInitialized, isFalse);
    });

    test('Eski liste isteği yeni listeyi değiştiremez', () async {
      await provider.initialize();

      final pending = Completer<List<AnimalCardData>>();

      repository.pendingList = pending;

      final oldRequest = provider.loadFavorites();

      repository.pendingList = null;
      repository.ids = {'2'};

      await provider.refreshFavorites();

      pending.complete([createAnimal('1')]);

      await oldRequest;

      expect(provider.favoriteAnimals.length, 1);
      expect(provider.favoriteAnimals.first.animal.id, '2');
    });

    test('Favori kimlikleri dışarıdan değiştirilemez', () async {
      await provider.initialize();

      expect(
        () => provider.favoriteAnimalIds.add('99'),
        throwsUnsupportedError,
      );
    });

    test('Favori listesi dışarıdan değiştirilemez', () async {
      await provider.initialize();

      expect(
        () => provider.favoriteAnimals.add(createAnimal('1')),
        throwsUnsupportedError,
      );
    });

    test('Yenileme sırasında ikinci başlatma engellenir', () async {
      repository.pendingIds = Completer<Set<String>>();

      final refresh = provider.refreshFavorites();

      final initialization = provider.initialize();

      expect(repository.idsCallCount, 1);

      repository.pendingIds!.complete({'1'});

      await Future.wait([refresh, initialization]);

      expect(provider.isRefreshing, isFalse);
      expect(provider.isInitialized, isTrue);
    });

    test('Dispose sonrasında bildirim gönderilmez', () async {
      final localRepository = FakeFavoriteRepository();
      final localProvider = FavoriteProvider(localRepository);

      int notifications = 0;

      localProvider.addListener(() {
        notifications++;
      });

      localRepository.pendingIds = Completer<Set<String>>();

      final operation = localProvider.initialize();

      final previousCount = notifications;

      localProvider.dispose();

      localRepository.pendingIds!.complete({'1'});

      await operation;

      expect(notifications, previousCount);
    });
  });

  group('P-7.6 - Oturum ve eş zamanlılık', () {
    test(
      'Aynı kullanıcı tekrar giriş yaptığında favorileri yüklenir',
      () async {
        await provider.initialize();

        await provider.toggleFavorite('animal-1');

        expect(provider.favoriteCount, 1);
        expect(repository.ids, contains('animal-1'));

        provider.reset();

        expect(provider.favoriteCount, 0);
        expect(provider.isInitialized, isFalse);
        expect(provider.favoriteAnimals, isEmpty);

        await provider.initialize();

        expect(provider.isInitialized, isTrue);
        expect(provider.favoriteCount, 1);
        expect(provider.isFavorite('animal-1'), isTrue);
        expect(repository.addCallCount, 1);
      },
    );

    test('Yenileme sırasında eklenen favori eski sonuçla kaybolmaz', () async {
      await provider.initialize();

      await provider.loadFavorites();

      final pending = Completer<Set<String>>();

      repository.pendingIds = pending;

      final refreshing = provider.refreshFavorites();

      expect(provider.isRefreshing, isTrue);

      final result = await provider.toggleFavorite('animal-1');

      expect(result, isTrue);
      expect(provider.isFavorite('animal-1'), isTrue);

      pending.complete(<String>{});

      await refreshing;

      expect(provider.isRefreshing, isFalse);
      expect(provider.isFavorite('animal-1'), isTrue);
      expect(provider.favoriteCount, 1);

      expect(
        provider.favoriteAnimals.map((item) => item.animal.id),
        contains('animal-1'),
      );
    });
  });
}
