// P-7.5 - Favorilerim ekranı widget testleri

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/models/animal_card_data.dart';
import 'package:patiyuva_mobile/providers/favorite_provider.dart';
import 'package:patiyuva_mobile/repositories/animal_photo_repository.dart';
import 'package:patiyuva_mobile/screens/favorites/favorites_screen.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/animal_card.dart';
import 'package:patiyuva_mobile/widgets/error_view.dart';
import 'package:patiyuva_mobile/widgets/loading_view.dart';
import 'package:patiyuva_mobile/widgets/primary_button.dart';

import 'animal_detail_provider_test.dart' show createDetailAnimal;
import 'favorite_provider_test.dart' show FakeFavoriteRepository;

// Kontrollü fotoğraf adresleri

class _FakePhotoRepository extends Fake implements AnimalPhotoRepository {
  int callCount = 0;

  Set<String> requestedPaths = {};

  @override
  Future<Map<String, String>> getPhotoUrls(Iterable<String> photoPaths) async {
    callCount++;

    requestedPaths = photoPaths.toSet();

    return {
      for (final path in requestedPaths) path: 'https://example.invalid/$path',
    };
  }
}

void main() {
  late FakeFavoriteRepository repository;
  late FavoriteProvider provider;

  late _FakePhotoRepository photoRepository;

  String? openedAnimalId;
  int exploreCount = 0;

  setUp(() {
    repository = FakeFavoriteRepository();

    provider = FavoriteProvider(repository);

    photoRepository = _FakePhotoRepository();

    openedAnimalId = null;
    exploreCount = 0;
  });

  tearDown(() {
    provider.dispose();
  });

  // Test ekranını hazırlar.

  Future<void> pumpFavorites(
    WidgetTester tester, {
    double width = 400,
    double height = 900,
    double textScale = 1,
    bool settle = true,
  }) async {
    tester.view.devicePixelRatio = 1;

    tester.view.physicalSize = Size(width, height);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await provider.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          );
        },
        home: Scaffold(
          body: FavoritesScreen(
            favoriteProvider: provider,
            animalPhotoRepository: photoRepository,
            onAnimalTap: (id) {
              openedAnimalId = id;
            },
            onExplore: () {
              exploreCount++;
            },
          ),
        ),
      ),
    );

    await tester.pump();

    if (settle) {
      await tester.pumpAndSettle();
    }
  }

  // Kart içerisindeki dolu favori kalbini bulur.

  Finder favoriteHeart() {
    return find.descendant(
      of: find.byType(AnimalCard),
      matching: find.byIcon(Icons.favorite_rounded),
    );
  }

  Future<void> tapFavorite(WidgetTester tester) async {
    final heart = favoriteHeart().first;

    await tester.ensureVisible(heart);
    await tester.pumpAndSettle();

    await tester.tapAt(tester.getCenter(heart));
    await tester.pumpAndSettle();
  }

  group('Favorilerim ekranı görünümü', () {
    testWidgets('Favorilerim başlığı görüntülenir', (tester) async {
      await pumpFavorites(tester);

      expect(find.text('Favorilerim'), findsOneWidget);
    });

    testWidgets('Favori sayısı doğru görüntülenir', (tester) async {
      repository.ids = {'1', '2', '3'};

      await pumpFavorites(tester);

      expect(find.text('3'), findsOneWidget);
      expect(provider.favoriteCount, 3);
    });

    testWidgets('İlk yüklemede yükleme görünümü gösterilir', (tester) async {
      final pending = Completer<List<AnimalCardData>>();

      repository.pendingList = pending;

      await pumpFavorites(tester, settle: false);

      expect(find.byType(LoadingView), findsOneWidget);

      expect(find.text('Favorilerin yükleniyor...'), findsOneWidget);

      expect(
        find.text('Henüz favorilerine eklediğin bir hayvan yok.'),
        findsNothing,
      );

      pending.complete([]);

      await tester.pumpAndSettle();
    });

    testWidgets('Boş favori listesi mesajı görüntülenir', (tester) async {
      await pumpFavorites(tester);

      expect(
        find.text('Henüz favorilerine eklediğin bir hayvan yok.'),
        findsOneWidget,
      );

      expect(find.byType(AnimalCard), findsNothing);
    });

    testWidgets('Boş durumda keşfet butonu görüntülenir', (tester) async {
      await pumpFavorites(tester);

      expect(find.text('Hayvanları Keşfet'), findsOneWidget);

      expect(find.byType(PrimaryButton), findsOneWidget);
    });

    testWidgets('Keşfet butonu ilgili callbacki çalıştırır', (tester) async {
      await pumpFavorites(tester);

      await tester.tap(find.text('Hayvanları Keşfet'));

      await tester.pumpAndSettle();

      expect(exploreCount, 1);
    });
  });

  group('Favori hayvan kartları', () {
    testWidgets('Favori hayvan kartları görüntülenir', (tester) async {
      repository.ids = {'1', '2'};

      await pumpFavorites(tester);

      expect(find.byType(AnimalCard), findsNWidgets(2));

      expect(find.text('Hayvan 1'), findsOneWidget);
      expect(find.text('Hayvan 2'), findsOneWidget);
    });

    testWidgets('Favori kartlarında dolu kalp gösterilir', (tester) async {
      repository.ids = {'1', '2'};

      await pumpFavorites(tester);

      expect(favoriteHeart(), findsNWidgets(2));
    });

    testWidgets('Fotoğrafsız hayvanda pati simgesi gösterilir', (tester) async {
      repository.ids = {'1'};

      await pumpFavorites(tester);

      expect(find.byIcon(Icons.pets_rounded), findsOneWidget);

      expect(photoRepository.callCount, 0);
    });

    testWidgets('Ana fotoğraf adresi karta aktarılır', (tester) async {
      repository.ids = {'animal-1'};

      final item = AnimalCardData(
        animal: createDetailAnimal(),
        typeName: 'Kedi',
        shelterCity: 'Gaziantep',
        primaryPhotoPath: 'shelter-1/animal-1/photo.jpg',
      );

      repository.pendingList = Completer<List<AnimalCardData>>()
        ..complete([item]);

      await pumpFavorites(tester);

      expect(photoRepository.callCount, 1);

      expect(
        photoRepository.requestedPaths,
        contains('shelter-1/animal-1/photo.jpg'),
      );

      final card = tester.widget<AnimalCard>(find.byType(AnimalCard));

      expect(
        card.imageUrl,
        'https://example.invalid/shelter-1/animal-1/photo.jpg',
      );

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('Karta dokunulduğunda doğru hayvan kimliği iletilir', (
      tester,
    ) async {
      repository.ids = {'animal-1'};

      await pumpFavorites(tester);

      await tester.tap(find.byType(AnimalCard));

      await tester.pumpAndSettle();

      expect(openedAnimalId, 'animal-1');
      expect(repository.removeCallCount, 0);
    });

    testWidgets('Sahiplendirilmiş hayvan etiketi gösterilir', (tester) async {
      repository.ids = {'animal-1'};

      final item = AnimalCardData(
        animal: createDetailAnimal(status: 'adopted'),
        typeName: 'Kedi',
        shelterCity: 'Gaziantep',
      );

      repository.pendingList = Completer<List<AnimalCardData>>()
        ..complete([item]);

      await pumpFavorites(tester);

      expect(find.text('Sahiplendirildi'), findsOneWidget);

      expect(favoriteHeart(), findsOneWidget);
    });
  });

  group('Favorilerden çıkarma', () {
    testWidgets('Favorilerden çıkarılan hayvan listeden kaldırılır', (
      tester,
    ) async {
      repository.ids = {'1', '2'};

      await pumpFavorites(tester);

      await tapFavorite(tester);

      expect(repository.removeCallCount, 1);
      expect(provider.favoriteCount, 1);

      expect(find.byType(AnimalCard), findsOneWidget);

      expect(openedAnimalId, isNull);
    });

    testWidgets('Son favori kaldırıldığında boş durum gösterilir', (
      tester,
    ) async {
      repository.ids = {'1'};

      await pumpFavorites(tester);

      await tapFavorite(tester);

      expect(provider.favoriteCount, 0);

      expect(find.byType(AnimalCard), findsNothing);

      expect(
        find.text('Henüz favorilerine eklediğin bir hayvan yok.'),
        findsOneWidget,
      );
    });

    testWidgets('Başarısız çıkarma işleminde kart korunur', (tester) async {
      repository.ids = {'1'};
      repository.failRemove = true;

      await pumpFavorites(tester);

      await tapFavorite(tester);

      expect(repository.removeCallCount, 1);
      expect(provider.favoriteCount, 1);

      expect(find.byType(AnimalCard), findsOneWidget);

      expect(favoriteHeart(), findsOneWidget);
    });
  });

  group('Hata ve yenileme durumları', () {
    testWidgets('Liste yüklenemediğinde hata görünümü gösterilir', (
      tester,
    ) async {
      repository.failList = true;

      await pumpFavorites(tester);

      expect(find.byType(ErrorView), findsOneWidget);

      expect(
        find.text('Favorilerin yüklenemedi. Lütfen tekrar dene.'),
        findsOneWidget,
      );

      expect(find.text('Tekrar Dene'), findsOneWidget);
    });

    testWidgets('Tekrar deneme ile liste yüklenebilir', (tester) async {
      repository.ids = {'1'};
      repository.failList = true;

      await pumpFavorites(tester);

      repository.failList = false;

      await tester.tap(find.text('Tekrar Dene'));

      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsNothing);

      expect(find.byType(AnimalCard), findsOneWidget);

      expect(repository.listCallCount, 2);
    });

    testWidgets('Aşağı çekerek yenileme listeyi günceller', (tester) async {
      repository.ids = {'1'};

      await pumpFavorites(tester);

      repository.ids.add('2');

      await tester.drag(find.byType(ListView), const Offset(0, 500));

      await tester.pumpAndSettle();

      expect(provider.favoriteCount, 2);

      expect(find.byType(AnimalCard), findsNWidgets(2));
    });
  });

  group('Farklı ekran boyutları', () {
    testWidgets('Dar ekranda taşma oluşmaz', (tester) async {
      repository.ids = {'1', '2', '3'};

      await pumpFavorites(tester, width: 320, height: 700);

      expect(tester.takeException(), isNull);

      expect(find.byType(AnimalCard), findsWidgets);
    });

    testWidgets('Büyütülmüş yazı boyutunda taşma oluşmaz', (tester) async {
      repository.ids = {'1', '2'};

      await pumpFavorites(tester, width: 400, height: 900, textScale: 1.5);

      expect(tester.takeException(), isNull);

      expect(find.byType(AnimalCard), findsWidgets);
    });
  });

  group('Favoriler sayfalama ve yenileme', () {
    testWidgets('İlk sayfada 12 favori yüklenir', (tester) async {
      repository.ids = List.generate(15, (index) => 'animal-$index').toSet();

      await pumpFavorites(tester);

      expect(repository.lastPage, 1);
      expect(repository.lastPageSize, 12);

      expect(provider.favoriteAnimals.length, 12);
      expect(provider.favoriteCount, 15);
      expect(provider.hasMore, isTrue);
    });

    testWidgets('Listenin sonuna gelindiğinde ikinci sayfa yüklenir', (
      tester,
    ) async {
      repository.ids = List.generate(15, (index) => 'animal-$index').toSet();

      await pumpFavorites(tester);

      expect(provider.favoriteAnimals.length, 12);

      final list = tester.widget<ListView>(find.byType(ListView));

      final controller = list.controller!;

      controller.jumpTo(controller.position.maxScrollExtent);

      await tester.pumpAndSettle();

      expect(repository.lastPage, 2);
      expect(provider.favoriteAnimals.length, 15);
      expect(provider.hasMore, isFalse);

      final ids = provider.favoriteAnimals
          .map((item) => item.animal.id)
          .toSet();

      expect(ids.length, 15);
    });

    testWidgets('Sayfalama hatasında mevcut favoriler korunur', (tester) async {
      repository.ids = List.generate(15, (index) => 'animal-$index').toSet();

      await pumpFavorites(tester);

      repository.failList = true;

      final list = tester.widget<ListView>(find.byType(ListView));

      final controller = list.controller!;

      controller.jumpTo(controller.position.maxScrollExtent);

      await tester.pumpAndSettle();

      expect(provider.favoriteAnimals.length, 12);
      expect(provider.loadMoreError, isNotNull);

      await tester.scrollUntilVisible(
        find.text('Tekrar Dene'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Tekrar Dene'), findsOneWidget);

      repository.failList = false;

      await tester.tap(find.text('Tekrar Dene'));

      await tester.pumpAndSettle();

      expect(provider.favoriteAnimals.length, 15);
      expect(provider.loadMoreError, isNull);
    });

    testWidgets('Boş favori listesi aşağı çekilerek yenilenir', (tester) async {
      await pumpFavorites(tester);

      expect(provider.favoriteCount, 0);

      repository.ids.add('animal-1');

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 500),
      );

      await tester.pumpAndSettle();

      expect(provider.favoriteCount, 1);
      expect(find.byType(AnimalCard), findsOneWidget);

      expect(
        find.text('Henüz favorilerine eklediğin bir hayvan yok.'),
        findsNothing,
      );
    });
  });
}
