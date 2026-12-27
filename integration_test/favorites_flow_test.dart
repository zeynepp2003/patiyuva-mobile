// P-7.6 - Favoriler entegrasyon testleri

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:patiyuva_mobile/models/animal_card_data.dart';
import 'package:patiyuva_mobile/providers/animal_provider.dart';
import 'package:patiyuva_mobile/providers/auth_provider.dart';
import 'package:patiyuva_mobile/providers/favorite_provider.dart';
import 'package:patiyuva_mobile/screens/home/user_main_screen.dart';
import 'package:patiyuva_mobile/screens/home/user_home_screen.dart';
import 'package:patiyuva_mobile/screens/animals/animal_explore_screen.dart';
import 'package:patiyuva_mobile/screens/animals/animal_detail_screen.dart';
import 'package:patiyuva_mobile/screens/favorites/favorites_screen.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/animal_card.dart';
import 'package:patiyuva_mobile/widgets/animal_category_chip.dart';
import 'package:patiyuva_mobile/widgets/animal_photo_gallery.dart';

import '../test/auth_provider_test.dart'
    show FakeAuthRepository, FakeProfileRepository;

import '../test/favorite_provider_test.dart' show FakeFavoriteRepository;

import 'animal_explore_flow_test.dart' show ExploreFlowRepository;

// Favori listesi ile keşfet ekranı aynı test verilerini kullanır.

class FavoritesFlowRepository extends FakeFavoriteRepository {
  final List<AnimalCardData> animals;

  FavoritesFlowRepository(this.animals);

  @override
  Future<List<AnimalCardData>> getFavoriteAnimals({
    int page = 1,
    int pageSize = 12,
  }) async {
    listCallCount++;

    lastPage = page;
    lastPageSize = pageSize;

    final items = animals.where((item) => ids.contains(item.animal.id));

    return items.skip((page - 1) * pageSize).take(pageSize).toList();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late FakeAuthRepository authRepository;
  late ExploreFlowRepository animalRepository;
  late FavoritesFlowRepository favoriteRepository;

  late AuthProvider authProvider;
  late AnimalProvider animalProvider;
  late FavoriteProvider favoriteProvider;

  setUp(() async {
    authRepository = FakeAuthRepository();

    authRepository.createSession();

    animalRepository = ExploreFlowRepository()..photos = [];

    favoriteRepository = FavoritesFlowRepository(animalRepository.items);

    authProvider = AuthProvider(authRepository, FakeProfileRepository());

    animalProvider = AnimalProvider(animalRepository);

    favoriteProvider = FavoriteProvider(favoriteRepository);

    await authProvider.initialize();
    await favoriteProvider.initialize();
  });

  tearDown(() async {
    favoriteProvider.dispose();
    animalProvider.dispose();
    authProvider.dispose();

    await authRepository.dispose();
  });

  // Gerçek kullanıcı ana ekranını başlatır.

  Future<void> startApplication(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: UserMainScreen(
          authProvider: authProvider,
          animalProvider: animalProvider,
          favoriteProvider: favoriteProvider,
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  // Kullanıcının seçtiği hayvan kartını bulur.

  Finder animalCard(String id) {
    return find.byWidgetPredicate(
      (widget) => widget is AnimalCard && widget.data.animal.id == id,
    );
  }

  Finder cardHeart(String id, bool selected) {
    return find.descendant(
      of: animalCard(id),
      matching: find.byIcon(
        selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      ),
    );
  }

  Finder detailHeart(bool selected) {
    return find.descendant(
      of: find.byType(AnimalPhotoGallery),
      matching: find.byIcon(
        selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      ),
    );
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    expect(finder, findsWidgets);

    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();

    await tester.tapAt(tester.getCenter(finder.first));
    await tester.pumpAndSettle();
  }

  Future<void> selectTab(WidgetTester tester, String title) async {
    await tester.tap(find.text(title).last);
    await tester.pumpAndSettle();
  }

  // P-7.6.1 - Ana sayfa ve favoriler akışı

  testWidgets(
    'Kullanıcı favori ekler, detaydan çıkarır ve ekranlar güncellenir',
    (tester) async {
      await startApplication(tester);

      const id = 'animal-1';

      // Ana sayfa

      expect(find.byType(UserHomeScreen), findsOneWidget);

      expect(animalProvider.recentAnimals, hasLength(2));
      expect(favoriteProvider.favoriteCount, 0);

      await tester.scrollUntilVisible(
        animalCard(id),
        200,
        scrollable: find
            .descendant(
              of: find.byType(UserHomeScreen),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Scrollable &&
                    widget.axisDirection == AxisDirection.down,
              ),
            )
            .first,
        maxScrolls: 20,
      );

      await tester.pumpAndSettle();

      expect(animalCard(id), findsOneWidget);
      expect(cardHeart(id, false), findsOneWidget);

      // Favorilere ekleme

      await tapVisible(tester, cardHeart(id, false));

      expect(favoriteRepository.addCallCount, 1);
      expect(favoriteRepository.ids, contains(id));

      expect(favoriteProvider.isFavorite(id), isTrue);
      expect(favoriteProvider.favoriteCount, 1);

      expect(cardHeart(id, true), findsOneWidget);

      expect(find.byType(AnimalDetailScreen), findsNothing);

      // Favorilerim sekmesi

      await selectTab(tester, 'Favoriler');

      expect(find.byType(FavoritesScreen), findsOneWidget);
      expect(find.text('Favorilerim'), findsOneWidget);

      expect(find.text('Pamuk'), findsOneWidget);
      expect(animalCard(id), findsOneWidget);

      expect(favoriteProvider.favoriteAnimals, hasLength(1));

      expect(
        find.descendant(
          of: find.byType(FavoritesScreen),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );

      expect(cardHeart(id, true), findsOneWidget);

      // Hayvan detay ekranı

      await tapVisible(tester, animalCard(id));

      expect(find.byType(AnimalDetailScreen), findsOneWidget);

      expect(animalRepository.lastAnimalId, id);

      expect(detailHeart(true), findsOneWidget);

      // Detaydan favorilerden çıkarma

      await tapVisible(tester, detailHeart(true));

      expect(favoriteRepository.removeCallCount, 1);

      expect(favoriteProvider.isFavorite(id), isFalse);
      expect(favoriteProvider.favoriteCount, 0);

      expect(detailHeart(false), findsOneWidget);

      // Favorilerim ekranına geri dönüş

      Navigator.of(tester.element(find.byType(AnimalDetailScreen))).pop();

      await tester.pumpAndSettle();

      expect(find.byType(FavoritesScreen), findsOneWidget);

      expect(animalCard(id), findsNothing);

      expect(
        find.text('Henüz favorilerine eklediğin bir hayvan yok.'),
        findsOneWidget,
      );

      // Ana sayfadaki kalp durumu

      await selectTab(tester, 'Ana Sayfa');

      expect(find.byType(UserHomeScreen), findsOneWidget);

      expect(cardHeart(id, false), findsOneWidget);

      expect(favoriteRepository.ids, isEmpty);

      expect(tester.takeException(), isNull);
    },
  );

  // P-7.6.2 - Keşfet ve filtreleme akışı

  testWidgets('Arama ve kategori filtreleme favori durumunu korur', (
    tester,
  ) async {
    await startApplication(tester);

    const id = 'animal-1';

    await selectTab(tester, 'Keşfet');

    expect(find.byType(AnimalExploreScreen), findsOneWidget);

    expect(animalProvider.animals, hasLength(2));

    // Hayvan adına göre arama

    final searchField = find.descendant(
      of: find.byType(AnimalExploreScreen),
      matching: find.byType(TextField),
    );

    await tester.enterText(searchField.first, 'Pamuk');

    await tester.pump(const Duration(milliseconds: 500));

    await tester.pumpAndSettle();

    expect(animalProvider.searchQuery, 'Pamuk');
    expect(animalProvider.animals, hasLength(1));

    FocusManager.instance.primaryFocus?.unfocus();

    await tester.pumpAndSettle();

    // Kedi kategorisi

    final catCategory = find.byWidgetPredicate(
      (widget) =>
          widget is AnimalCategoryChip && widget.category == AnimalCategory.cat,
    );

    await tapVisible(tester, catCategory);

    expect(animalProvider.exploreCategory, AnimalCategory.cat);

    expect(animalProvider.animals, hasLength(1));

    expect(animalProvider.animals.first.animal.name, 'Pamuk');

    // Favorilere ekleme

    await tapVisible(tester, cardHeart(id, false));

    expect(favoriteProvider.isFavorite(id), isTrue);
    expect(favoriteRepository.addCallCount, 1);

    expect(cardHeart(id, true), findsOneWidget);

    // Arama metnini temizleme

    await tapVisible(tester, find.byTooltip('Aramayı temizle'));

    await tester.pump(const Duration(milliseconds: 500));

    await tester.pumpAndSettle();

    FocusManager.instance.primaryFocus?.unfocus();

    await tester.pumpAndSettle();

    // Tüm kategorilere dönüş

    final allCategory = find.byWidgetPredicate(
      (widget) =>
          widget is AnimalCategoryChip && widget.category == AnimalCategory.all,
    );

    await tapVisible(tester, allCategory);

    expect(animalProvider.searchQuery, isEmpty);

    expect(animalProvider.exploreCategory, AnimalCategory.all);

    expect(animalProvider.animals, hasLength(2));

    expect(cardHeart(id, true), findsOneWidget);

    // Favorilerim sekmesinde kontrol

    await selectTab(tester, 'Favoriler');

    expect(find.byType(FavoritesScreen), findsOneWidget);

    expect(find.text('Pamuk'), findsOneWidget);

    expect(cardHeart(id, true), findsOneWidget);

    expect(favoriteProvider.favoriteCount, 1);

    // Favorilerden çıkarma

    await tapVisible(tester, cardHeart(id, true));

    expect(favoriteProvider.favoriteCount, 0);

    expect(favoriteRepository.removeCallCount, 1);

    expect(animalCard(id), findsNothing);

    // Keşfet ekranının güncellenmesi

    await selectTab(tester, 'Keşfet');

    expect(find.byType(AnimalExploreScreen), findsOneWidget);

    expect(cardHeart(id, false), findsOneWidget);

    expect(favoriteRepository.ids, isEmpty);

    expect(tester.takeException(), isNull);
  });
}
