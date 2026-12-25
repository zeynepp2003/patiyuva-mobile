// P-6.12 - Kullanıcı hayvan keşfetme entegrasyon testi

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:patiyuva_mobile/models/animal_card_data.dart';
import 'package:patiyuva_mobile/models/animal_page_result.dart';
import 'package:patiyuva_mobile/providers/animal_provider.dart';
import 'package:patiyuva_mobile/providers/auth_provider.dart';
import 'package:patiyuva_mobile/screens/home/user_main_screen.dart';
import 'package:patiyuva_mobile/screens/home/user_home_screen.dart';
import 'package:patiyuva_mobile/screens/animals/animal_explore_screen.dart';
import 'package:patiyuva_mobile/screens/animals/animal_detail_screen.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/animal_card.dart';
import 'package:patiyuva_mobile/widgets/animal_category_chip.dart';

import '../test/auth_provider_test.dart'
    show FakeAuthRepository, FakeProfileRepository;

import '../test/animal_detail_provider_test.dart'
    show FakeAnimalDetailRepository, createDetailAnimal;

// Ana sayfa, keşfet ve detay için ortak test verileri

class ExploreFlowRepository extends FakeAnimalDetailRepository {
  final List<AnimalCardData> items = [
    AnimalCardData(
      animal: createDetailAnimal(),
      typeName: 'Kedi',
      shelterCity: 'Gaziantep',
    ),
    AnimalCardData(
      animal: createDetailAnimal(
        id: 'animal-2',
        name: 'Karabaş',
        animalTypeId: 2,
        breedId: null,
      ),
      typeName: 'Köpek',
      shelterCity: 'Gaziantep',
    ),
  ];

  @override
  Future<List<AnimalCardData>> getRecentAnimals({
    Iterable<int>? animalTypeIds,
  }) async {
    return items.where((item) {
      return animalTypeIds == null ||
          animalTypeIds.contains(item.animal.animalTypeId);
    }).toList();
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
    final filtered = items.where((item) {
      final animal = item.animal;

      if (animal.status != 'available') {
        return false;
      }

      if (animalTypeIds != null &&
          !animalTypeIds.contains(animal.animalTypeId)) {
        return false;
      }

      if (gender != null && animal.gender != gender) {
        return false;
      }

      return animal.name.toLowerCase().contains(
        searchQuery.trim().toLowerCase(),
      );
    }).toList();

    return AnimalPageResult(
      items: filtered.skip((page - 1) * pageSize).take(pageSize),
      totalCount: filtered.length,
      page: page,
      pageSize: pageSize,
    );
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Kullanıcı hayvanları keşfeder, arar ve detaydan geri döner', (
    tester,
  ) async {
    final authRepository = FakeAuthRepository();
    final profileRepository = FakeProfileRepository();
    final animalRepository = ExploreFlowRepository();

    authRepository.createSession();

    final authProvider = AuthProvider(authRepository, profileRepository);

    final animalProvider = AnimalProvider(animalRepository);

    addTearDown(() async {
      animalProvider.dispose();
      authProvider.dispose();
      await authRepository.dispose();
    });

    await authProvider.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: UserMainScreen(
          authProvider: authProvider,
          animalProvider: animalProvider,
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Ana sayfa

    expect(find.byType(UserHomeScreen), findsOneWidget);

    expect(animalProvider.recentAnimals, hasLength(2));

    // Keşfet ekranına geçiş

    await tester.tap(find.text('Keşfet').last);
    await tester.pumpAndSettle();

    expect(find.byType(AnimalExploreScreen), findsOneWidget);

    expect(animalProvider.animals, hasLength(2));

    // Kedi kategorisinin seçilmesi

    final catCategory = find.byWidgetPredicate(
      (widget) =>
          widget is AnimalCategoryChip && widget.category == AnimalCategory.cat,
    );

    await tester.ensureVisible(catCategory.first);
    await tester.pumpAndSettle();

    await tester.tap(catCategory.first);
    await tester.pumpAndSettle();

    expect(animalProvider.exploreCategory, AnimalCategory.cat);

    expect(animalProvider.animals, hasLength(1));

    expect(animalProvider.animals.first.animal.name, 'Pamuk');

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

    // Hayvan detay ekranına geçiş

    final animalCard = find.descendant(
      of: find.byType(AnimalExploreScreen),
      matching: find.byType(AnimalCard),
    );

    await tester.ensureVisible(animalCard.first);
    await tester.pumpAndSettle();

    await tester.tap(animalCard.first);
    await tester.pumpAndSettle();

    expect(find.byType(AnimalDetailScreen), findsOneWidget);

    expect(find.text('Pamuk'), findsOneWidget);

    expect(animalRepository.lastAnimalId, 'animal-1');

    // Detay ekranından geri dönüş

    await tester.tap(find.byTooltip('Geri dön').first);
    await tester.pumpAndSettle();

    expect(find.byType(AnimalExploreScreen), findsOneWidget);

    // Arama ve kategori durumunun korunması

    expect(animalProvider.searchQuery, 'Pamuk');

    expect(animalProvider.exploreCategory, AnimalCategory.cat);

    expect(animalProvider.animals, hasLength(1));

    expect(animalProvider.animals.first.animal.name, 'Pamuk');
  });
}
