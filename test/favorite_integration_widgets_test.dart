// P-7.4 - Favori butonları ve ekran entegrasyonu testleri

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/models/animal_card_data.dart';
import 'package:patiyuva_mobile/models/animal_page_result.dart';
import 'package:patiyuva_mobile/providers/animal_provider.dart';
import 'package:patiyuva_mobile/providers/auth_provider.dart';
import 'package:patiyuva_mobile/providers/favorite_provider.dart';
import 'package:patiyuva_mobile/screens/animals/animal_detail_screen.dart';
import 'package:patiyuva_mobile/screens/home/user_main_screen.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/animal_card.dart';
import 'package:patiyuva_mobile/widgets/animal_photo_gallery.dart';

import 'animal_detail_provider_test.dart' show FakeAnimalDetailRepository;
import 'animal_provider_test.dart' show createAnimal;
import 'auth_provider_test.dart' show FakeAuthRepository, FakeProfileRepository;
import 'favorite_provider_test.dart' show FakeFavoriteRepository;

// Liste ve detay ekranları aynı hayvanı kullanır.

class _TestAnimalRepository extends FakeAnimalDetailRepository {
  @override
  Future<List<AnimalCardData>> getRecentAnimals({
    Iterable<int>? animalTypeIds,
  }) async {
    return [createAnimal('animal-1')];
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
    return AnimalPageResult(
      items: [createAnimal('animal-1')],
      totalCount: 1,
      page: page,
      pageSize: pageSize,
    );
  }
}

void main() {
  late FakeAuthRepository authRepository;
  late FakeFavoriteRepository favoriteRepository;

  late AuthProvider authProvider;
  late AnimalProvider animalProvider;
  late FavoriteProvider favoriteProvider;

  setUp(() async {
    authRepository = FakeAuthRepository();
    authRepository.createSession();

    authProvider = AuthProvider(authRepository, FakeProfileRepository());

    await authProvider.initialize();

    final animalRepository = _TestAnimalRepository()..photos = [];

    animalProvider = AnimalProvider(animalRepository);

    favoriteRepository = FakeFavoriteRepository();
    favoriteProvider = FavoriteProvider(favoriteRepository);
  });

  tearDown(() async {
    favoriteProvider.dispose();
    animalProvider.dispose();
    authProvider.dispose();

    await authRepository.dispose();
  });

  Future<void> pumpMain(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 1600);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await favoriteProvider.initialize();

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

  Finder cardHeart(bool selected) {
    return find.descendant(
      of: find.byType(AnimalCard),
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

  Future<void> tapFinder(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();

    await tester.tapAt(tester.getCenter(finder.first));
    await tester.pumpAndSettle();
  }

  group('Ana sayfa favori işlemleri', () {
    testWidgets('Başlangıçta boş kalp gösterilir', (tester) async {
      await pumpMain(tester);

      expect(cardHeart(false), findsOneWidget);
      expect(cardHeart(true), findsNothing);
    });

    testWidgets('Önceden eklenen favori dolu gösterilir', (tester) async {
      favoriteRepository.ids.add('animal-1');

      await pumpMain(tester);

      expect(cardHeart(true), findsOneWidget);
      expect(cardHeart(false), findsNothing);
    });

    testWidgets('Kalbe dokunulduğunda favorilere eklenir', (tester) async {
      await pumpMain(tester);

      await tapFinder(tester, cardHeart(false));

      expect(favoriteRepository.addCallCount, 1);
      expect(favoriteProvider.isFavorite('animal-1'), isTrue);
      expect(cardHeart(true), findsOneWidget);
      expect(find.byType(AnimalDetailScreen), findsNothing);
    });

    testWidgets('Dolu kalbe dokunulduğunda favorilerden çıkarılır', (
      tester,
    ) async {
      favoriteRepository.ids.add('animal-1');

      await pumpMain(tester);

      await tapFinder(tester, cardHeart(true));

      expect(favoriteRepository.removeCallCount, 1);
      expect(favoriteProvider.isFavorite('animal-1'), isFalse);
      expect(cardHeart(false), findsOneWidget);
    });

    testWidgets('Favori ekleme hatasında boş kalp korunur', (tester) async {
      favoriteRepository.failAdd = true;

      await pumpMain(tester);

      await tapFinder(tester, cardHeart(false));

      expect(favoriteProvider.isFavorite('animal-1'), isFalse);
      expect(cardHeart(false), findsOneWidget);
      expect(favoriteRepository.addCallCount, 1);
    });

    testWidgets('Favori çıkarma hatasında dolu kalp korunur', (tester) async {
      favoriteRepository.ids.add('animal-1');
      favoriteRepository.failRemove = true;

      await pumpMain(tester);

      await tapFinder(tester, cardHeart(true));

      expect(favoriteProvider.isFavorite('animal-1'), isTrue);
      expect(cardHeart(true), findsOneWidget);
      expect(favoriteRepository.removeCallCount, 1);
    });

    testWidgets('Devam eden işlem tekrar gönderilemez', (tester) async {
      final pending = Completer<void>();

      favoriteRepository.pendingAdd = pending;

      await pumpMain(tester);

      final heart = cardHeart(false);

      await tester.ensureVisible(heart);
      await tester.pumpAndSettle();

      final position = tester.getCenter(heart);

      await tester.tapAt(position);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(favoriteProvider.isProcessing('animal-1'), isTrue);

      await tester.tapAt(position);
      await tester.pump();

      expect(favoriteRepository.addCallCount, 1);

      pending.complete();

      await tester.pumpAndSettle();

      expect(favoriteProvider.isProcessing('animal-1'), isFalse);
      expect(cardHeart(true), findsOneWidget);
    });
  });

  group('Ekranlar arası favori tutarlılığı', () {
    testWidgets('Ana sayfada eklenen favori Keşfet ekranına yansır', (
      tester,
    ) async {
      await pumpMain(tester);

      await tapFinder(tester, cardHeart(false));

      await tester.tap(find.text('Keşfet').last);
      await tester.pumpAndSettle();

      expect(cardHeart(true), findsOneWidget);
      expect(favoriteRepository.addCallCount, 1);
    });

    testWidgets('Keşfet ekranındaki değişiklik ana sayfaya yansır', (
      tester,
    ) async {
      await pumpMain(tester);

      await tester.tap(find.text('Keşfet').last);
      await tester.pumpAndSettle();

      await tapFinder(tester, cardHeart(false));

      await tester.tap(find.text('Ana Sayfa').last);
      await tester.pumpAndSettle();

      expect(cardHeart(true), findsOneWidget);
      expect(favoriteProvider.isFavorite('animal-1'), isTrue);
    });

    testWidgets('Karttaki favori durumu detay ekranına aktarılır', (
      tester,
    ) async {
      favoriteRepository.ids.add('animal-1');

      await pumpMain(tester);

      await tapFinder(tester, find.byType(AnimalCard));

      expect(find.byType(AnimalDetailScreen), findsOneWidget);
      expect(detailHeart(true), findsOneWidget);
    });

    testWidgets('Detay ekranında eklenen favori ana sayfaya yansır', (
      tester,
    ) async {
      await pumpMain(tester);

      await tapFinder(tester, find.byType(AnimalCard));

      await tapFinder(tester, detailHeart(false));

      expect(detailHeart(true), findsOneWidget);

      Navigator.of(tester.element(find.byType(AnimalDetailScreen))).pop();

      await tester.pumpAndSettle();

      expect(cardHeart(true), findsOneWidget);
      expect(favoriteRepository.addCallCount, 1);
    });

    testWidgets('Detay ekranında çıkarılan favori ana sayfaya yansır', (
      tester,
    ) async {
      favoriteRepository.ids.add('animal-1');

      await pumpMain(tester);

      await tapFinder(tester, find.byType(AnimalCard));

      await tapFinder(tester, detailHeart(true));

      expect(detailHeart(false), findsOneWidget);

      Navigator.of(tester.element(find.byType(AnimalDetailScreen))).pop();

      await tester.pumpAndSettle();

      expect(cardHeart(false), findsOneWidget);
      expect(favoriteRepository.removeCallCount, 1);
    });
  });

  group('Favoriler sekmesi navigasyonu', () {
    testWidgets('Boş favorilerden Keşfet sekmesine geçilir', (tester) async {
      await pumpMain(tester);

      await tester.tap(find.text('Favoriler').last);
      await tester.pumpAndSettle();

      expect(find.text('Favorilerim'), findsOneWidget);

      expect(find.text('Hayvanları Keşfet'), findsOneWidget);

      await tester.tap(find.text('Hayvanları Keşfet'));
      await tester.pumpAndSettle();

      expect(find.text('Dostlarımız'), findsOneWidget);
      expect(find.text('Hayvan ara...'), findsOneWidget);
    });

    testWidgets('Sekme değişiminde favori listesi korunur', (tester) async {
      favoriteRepository.ids.add('animal-1');

      await pumpMain(tester);

      await tester.tap(find.text('Favoriler').last);
      await tester.pumpAndSettle();

      expect(find.byType(AnimalCard), findsOneWidget);

      final initialCalls = favoriteRepository.listCallCount;

      await tester.tap(find.text('Ana Sayfa').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Favoriler').last);
      await tester.pumpAndSettle();

      expect(find.byType(AnimalCard), findsOneWidget);
      expect(favoriteProvider.favoriteCount, 1);

      expect(favoriteRepository.listCallCount, initialCalls);
    });

    testWidgets('Favorilerden detaya geçilir ve favori kaldırılır', (
      tester,
    ) async {
      favoriteRepository.ids.add('animal-1');

      await pumpMain(tester);

      await tester.tap(find.text('Favoriler').last);
      await tester.pumpAndSettle();

      expect(find.text('Favorilerim'), findsOneWidget);

      await tapFinder(tester, find.byType(AnimalCard));

      expect(find.byType(AnimalDetailScreen), findsOneWidget);

      expect(detailHeart(true), findsOneWidget);

      await tapFinder(tester, detailHeart(true));

      expect(favoriteProvider.favoriteCount, 0);

      Navigator.of(tester.element(find.byType(AnimalDetailScreen))).pop();

      await tester.pumpAndSettle();

      expect(find.text('Favorilerim'), findsOneWidget);

      expect(
        find.text('Henüz favorilerine eklediğin bir hayvan yok.'),
        findsOneWidget,
      );

      expect(find.byType(AnimalCard), findsNothing);

      await tester.tap(find.text('Ana Sayfa').last);

      await tester.pumpAndSettle();

      expect(cardHeart(false), findsOneWidget);
      expect(favoriteRepository.removeCallCount, 1);
    });
  });

  group('P-7.6 - İşlem sırasında ekran değiştirme', () {
    testWidgets('Favori ekleme devam ederken Keşfet ekranına geçilebilir', (
      tester,
    ) async {
      final pending = Completer<void>();

      favoriteRepository.pendingAdd = pending;

      await pumpMain(tester);

      final heart = cardHeart(false).first;

      await tester.ensureVisible(heart);
      await tester.pumpAndSettle();

      await tester.tapAt(tester.getCenter(heart));
      await tester.pump();

      expect(favoriteProvider.isProcessing('animal-1'), isTrue);

      expect(favoriteRepository.addCallCount, 1);

      await tester.tap(find.text('Keşfet').last);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Dostlarımız'), findsOneWidget);

      expect(favoriteProvider.isProcessing('animal-1'), isTrue);

      pending.complete();

      await tester.pumpAndSettle();

      expect(favoriteProvider.isProcessing('animal-1'), isFalse);

      expect(favoriteProvider.isFavorite('animal-1'), isTrue);

      expect(cardHeart(true), findsOneWidget);

      expect(favoriteRepository.addCallCount, 1);

      expect(tester.takeException(), isNull);
    });
  });
}
