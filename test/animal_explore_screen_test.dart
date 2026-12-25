// P-6.6 - Hayvan keşfet ekranı widget testleri

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/models/animal_page_result.dart';
import 'package:patiyuva_mobile/providers/animal_provider.dart';
import 'package:patiyuva_mobile/screens/animals/animal_explore_screen.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/animal_card.dart';
import 'package:patiyuva_mobile/widgets/animal_category_chip.dart';
import 'package:patiyuva_mobile/widgets/animal_filter_sheet.dart';
import 'package:patiyuva_mobile/widgets/empty_view.dart';
import 'package:patiyuva_mobile/widgets/error_view.dart';
import 'package:patiyuva_mobile/widgets/loading_view.dart';

import 'animal_provider_test.dart' show FakeAnimalRepository, createAnimal;

void main() {
  late FakeAnimalRepository repository;
  late AnimalProvider provider;

  String? openedAnimalId;

  int notificationCount = 0;

  setUp(() {
    repository = FakeAnimalRepository();

    provider = AnimalProvider(repository);

    openedAnimalId = null;
    notificationCount = 0;
  });

  tearDown(() {
    provider.dispose();
  });

  Future<void> pumpExplore(
    WidgetTester tester, {
    String initialQuery = '',
    AnimalCategory initialCategory = AnimalCategory.all,
    bool openFilters = false,
    int requestId = 0,
    double width = 400,
    double height = 900,
    double textScale = 1,
    bool settle = true,
  }) async {
    tester.view.devicePixelRatio = 1;

    tester.view.physicalSize = Size(width, height);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
          body: AnimalExploreScreen(
            animalProvider: provider,
            initialQuery: initialQuery,
            initialCategory: initialCategory,
            openFilters: openFilters,
            requestId: requestId,
            onAnimalTap: (id) {
              openedAnimalId = id;
            },
            onNotifications: () {
              notificationCount++;
            },
          ),
        ),
      ),
    );

    if (settle) {
      await tester.pumpAndSettle();
    }
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).last;

    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();

    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField).first, query);

    await tester.pump(const Duration(milliseconds: 401));

    await tester.pumpAndSettle();
  }

  AnimalCategoryChip categoryChip(
    WidgetTester tester,
    AnimalCategory category,
  ) {
    return tester.widget<AnimalCategoryChip>(
      find.byWidgetPredicate(
        (widget) => widget is AnimalCategoryChip && widget.category == category,
      ),
    );
  }

  // Temel ekran bileşenleri

  group('Keşfet ekranı görünümü', () {
    testWidgets('Keşfet ekranı oluşturulur', (tester) async {
      await pumpExplore(tester);

      expect(find.byType(AnimalExploreScreen), findsOneWidget);
    });

    testWidgets('Keşfet başlığı görüntülenir', (tester) async {
      await pumpExplore(tester);

      expect(find.text('Keşfet'), findsOneWidget);
    });

    testWidgets('Dostlarımız başlığı görüntülenir', (tester) async {
      await pumpExplore(tester);

      expect(find.text('Dostlarımız'), findsOneWidget);
    });

    testWidgets('Arama alanı görüntülenir', (tester) async {
      await pumpExplore(tester);

      expect(find.byType(TextField), findsOneWidget);

      expect(find.text('Hayvan ara...'), findsOneWidget);
    });

    testWidgets('Arama simgesi görüntülenir', (tester) async {
      await pumpExplore(tester);

      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
    });

    testWidgets('Filtre butonu görüntülenir', (tester) async {
      await pumpExplore(tester);

      expect(find.byTooltip('Filtrele'), findsOneWidget);

      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
    });

    testWidgets('Bildirim butonu görüntülenir', (tester) async {
      await pumpExplore(tester);

      expect(find.byTooltip('Bildirimler'), findsOneWidget);
    });

    testWidgets('Bildirim butonu callback çalıştırır', (tester) async {
      await pumpExplore(tester);

      await tester.tap(find.byTooltip('Bildirimler'));
      await tester.pumpAndSettle();

      expect(notificationCount, 1);
    });

    testWidgets('Dört kategori görüntülenir', (tester) async {
      await pumpExplore(tester);

      expect(find.byType(AnimalCategoryChip), findsNWidgets(4));
    });

    testWidgets('Kategori başlıkları doğru görüntülenir', (tester) async {
      await pumpExplore(tester);

      expect(find.text('Tümü'), findsOneWidget);
      expect(find.text('Kedi'), findsOneWidget);
      expect(find.text('Köpek'), findsOneWidget);
      expect(find.text('Diğer'), findsOneWidget);
    });

    testWidgets('İkinci bir navigasyon çubuğu oluşturulmaz', (tester) async {
      await pumpExplore(tester);

      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('Aşağı çekerek yenileme desteklenir', (tester) async {
      await pumpExplore(tester);

      expect(find.byType(RefreshIndicator), findsOneWidget);
    });

    testWidgets('Filtre paneli başlangıçta kapalıdır', (tester) async {
      await pumpExplore(tester);

      expect(find.byType(AnimalFilterSheet), findsNothing);
    });
  });

  // İlk veri yükleme işlemleri

  group('Keşfet veri yükleme işlemleri', () {
    testWidgets('Hayvan türleri bir kez yüklenir', (tester) async {
      await pumpExplore(tester);

      expect(repository.typeCallCount, 1);
    });

    testWidgets('İlk hayvan sorgusu bir kez gönderilir', (tester) async {
      await pumpExplore(tester);

      expect(repository.animalCallCount, 1);
    });

    testWidgets('İlk sayfa birinci sayfadır', (tester) async {
      await pumpExplore(tester);

      expect(repository.lastPage, 1);
      expect(provider.currentPage, 1);
    });

    testWidgets('Sayfa başına 12 kayıt yüklenir', (tester) async {
      await pumpExplore(tester);

      expect(provider.pageSize, 12);

      expect(provider.animals.length, 12);
    });

    testWidgets('Toplam sonuç sayısı doğru gösterilir', (tester) async {
      repository.totalCount = 25;

      await pumpExplore(tester);

      expect(find.text('25 sonuç'), findsOneWidget);

      expect(find.text('12 sonuç'), findsNothing);
    });

    testWidgets('Hayvan kartları oluşturulur', (tester) async {
      await pumpExplore(tester);

      expect(find.byType(AnimalCard), findsWidgets);
    });

    testWidgets('İlk hayvanın adı görüntülenir', (tester) async {
      await pumpExplore(tester);

      expect(find.text('Hayvan 0'), findsOneWidget);
    });

    testWidgets('Tek kayıt doğru görüntülenir', (tester) async {
      repository.totalCount = 1;

      await pumpExplore(tester);

      expect(find.text('1 sonuç'), findsOneWidget);

      expect(find.byType(AnimalCard), findsOneWidget);
    });

    testWidgets('Tek sayfalık sonuçlarda daha fazla kayıt yoktur', (
      tester,
    ) async {
      repository.totalCount = 6;

      await pumpExplore(tester);

      expect(provider.hasMore, isFalse);
    });

    testWidgets('Çok sayfalı sonuçlarda devam bilgisi bulunur', (tester) async {
      repository.totalCount = 30;

      await pumpExplore(tester);

      expect(provider.hasMore, isTrue);
    });

    testWidgets('Yükleme sırasında LoadingView görüntülenir', (tester) async {
      final completer = Completer<AnimalPageResult>();

      repository.customPageHandler = (_) {
        return completer.future;
      };

      await pumpExplore(tester, settle: false);

      await tester.pump();

      expect(find.byType(LoadingView), findsOneWidget);

      completer.complete(
        AnimalPageResult(
          items: [createAnimal('1')],
          totalCount: 1,
          page: 1,
          pageSize: 12,
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(LoadingView), findsNothing);

      expect(find.text('Hayvan 1'), findsOneWidget);
    });

    testWidgets('Hayvan kartı doğru kimliği aktarır', (tester) async {
      repository.totalCount = 2;

      await pumpExplore(tester);

      await tester.tap(find.byKey(const ValueKey('0')));

      await tester.pumpAndSettle();

      expect(openedAnimalId, '0');
    });

    testWidgets('İkinci hayvan kartı kendi kimliğini aktarır', (tester) async {
      repository.totalCount = 2;

      await pumpExplore(tester);

      await tester.tap(find.byKey(const ValueKey('1')));

      await tester.pumpAndSettle();

      expect(openedAnimalId, '1');
    });
  });

  // Arama işlemleri

  group('Keşfet arama işlemleri', () {
    testWidgets('Başlangıçta arama metni boştur', (tester) async {
      await pumpExplore(tester);

      expect(provider.searchQuery, isEmpty);
    });

    testWidgets('Boş aramada temizleme simgesi bulunmaz', (tester) async {
      await pumpExplore(tester);

      expect(find.byTooltip('Aramayı temizle'), findsNothing);
    });

    testWidgets('Arama metni providera aktarılır', (tester) async {
      await pumpExplore(tester);

      await search(tester, 'Pamuk');

      expect(provider.searchQuery, 'Pamuk');
      expect(repository.lastSearchQuery, 'Pamuk');
    });

    testWidgets('Arama metninin çevresindeki boşluklar temizlenir', (
      tester,
    ) async {
      await pumpExplore(tester);

      await search(tester, '  Pamuk  ');

      expect(repository.lastSearchQuery, 'Pamuk');
    });

    testWidgets('Arama yapıldığında temizleme simgesi gösterilir', (
      tester,
    ) async {
      await pumpExplore(tester);

      await search(tester, 'Pamuk');

      expect(find.byTooltip('Aramayı temizle'), findsOneWidget);
    });

    testWidgets('400 milisaniye öncesinde sorgu gönderilmez', (tester) async {
      await pumpExplore(tester);

      final initialCount = repository.animalCallCount;

      await tester.enterText(find.byType(TextField), 'Pamuk');

      await tester.pump(const Duration(milliseconds: 399));

      expect(repository.animalCallCount, initialCount);

      await tester.pump(const Duration(milliseconds: 1));

      await tester.pumpAndSettle();

      expect(repository.animalCallCount, initialCount + 1);
    });

    testWidgets('Hızlı yazımda yalnızca son sorgu gönderilir', (tester) async {
      await pumpExplore(tester);

      final initialCount = repository.animalCallCount;

      final field = find.byType(TextField);

      await tester.enterText(field, 'P');

      await tester.pump(const Duration(milliseconds: 100));

      await tester.enterText(field, 'Pa');

      await tester.pump(const Duration(milliseconds: 100));

      await tester.enterText(field, 'Pamuk');

      await tester.pump(const Duration(milliseconds: 401));

      await tester.pumpAndSettle();

      expect(repository.lastSearchQuery, 'Pamuk');

      expect(repository.animalCallCount, initialCount + 1);
    });

    testWidgets('Klavye arama işlemi beklemeden sorgu gönderir', (
      tester,
    ) async {
      await pumpExplore(tester);

      final initialCount = repository.animalCallCount;

      await tester.enterText(find.byType(TextField), 'Boncuk');

      await tester.testTextInput.receiveAction(TextInputAction.search);

      await tester.pump();

      expect(repository.lastSearchQuery, 'Boncuk');

      await tester.pump(const Duration(milliseconds: 500));

      await tester.pumpAndSettle();

      expect(repository.animalCallCount, initialCount + 1);
    });

    testWidgets('Arama temizleme butonu sorguyu sıfırlar', (tester) async {
      await pumpExplore(tester);

      await search(tester, 'Pamuk');

      await tester.tap(find.byTooltip('Aramayı temizle'));

      await tester.pumpAndSettle();

      expect(provider.searchQuery, isEmpty);
      expect(repository.lastSearchQuery, isEmpty);
    });

    testWidgets('Arama temizlendiğinde kategori korunur', (tester) async {
      await pumpExplore(tester);

      await tapText(tester, 'Kedi');

      await search(tester, 'Pamuk');

      await tester.tap(find.byTooltip('Aramayı temizle'));

      await tester.pumpAndSettle();

      expect(provider.searchQuery, isEmpty);

      expect(provider.exploreCategory, AnimalCategory.cat);

      expect(repository.lastTypeIds, [1]);
    });
  });

  // Kategori yönetimi

  group('Keşfet kategori işlemleri', () {
    testWidgets('Başlangıçta Tümü seçilidir', (tester) async {
      await pumpExplore(tester);

      expect(categoryChip(tester, AnimalCategory.all).isSelected, isTrue);
    });

    testWidgets('Kedi kategorisi seçilebilir', (tester) async {
      await pumpExplore(tester);

      await tapText(tester, 'Kedi');

      expect(provider.exploreCategory, AnimalCategory.cat);

      expect(repository.lastTypeIds, [1]);
    });

    testWidgets('Köpek kategorisi seçilebilir', (tester) async {
      await pumpExplore(tester);

      await tapText(tester, 'Köpek');

      expect(provider.exploreCategory, AnimalCategory.dog);

      expect(repository.lastTypeIds, [2]);
    });

    testWidgets('Diğer kategorisi doğru türleri kapsar', (tester) async {
      await pumpExplore(tester);

      await tapText(tester, 'Diğer');

      expect(provider.exploreCategory, AnimalCategory.other);

      expect(repository.lastTypeIds, [3, 4, 5]);
    });

    testWidgets('Tümü seçimi tür filtresini kaldırır', (tester) async {
      await pumpExplore(tester);

      await tapText(tester, 'Kedi');
      await tapText(tester, 'Tümü');

      expect(provider.selectedTypeIds, isNull);
      expect(repository.lastTypeIds, isNull);
    });

    testWidgets('Kategori değişimi arama metnini korur', (tester) async {
      await pumpExplore(tester);

      await search(tester, 'Pamuk');

      await tapText(tester, 'Köpek');

      expect(provider.searchQuery, 'Pamuk');

      expect(repository.lastSearchQuery, 'Pamuk');
      expect(repository.lastTypeIds, [2]);
    });

    testWidgets('Keşfet kategorisi ana sayfa kategorisini değiştirmez', (
      tester,
    ) async {
      await pumpExplore(tester);

      await tapText(tester, 'Kedi');

      expect(provider.selectedCategory, AnimalCategory.all);

      expect(provider.exploreCategory, AnimalCategory.cat);
    });

    testWidgets('Seçili kategori görsel durumu güncellenir', (tester) async {
      await pumpExplore(tester);

      await tapText(tester, 'Köpek');

      expect(categoryChip(tester, AnimalCategory.dog).isSelected, isTrue);

      expect(categoryChip(tester, AnimalCategory.cat).isSelected, isFalse);

      expect(categoryChip(tester, AnimalCategory.all).isSelected, isFalse);
    });

    testWidgets('Aynı kategori gereksiz sorgu oluşturmaz', (tester) async {
      await pumpExplore(tester);

      await tapText(tester, 'Kedi');

      final count = repository.animalCallCount;

      await tapText(tester, 'Kedi');

      expect(repository.animalCallCount, count);
    });

    testWidgets('Kategori değiştiğinde ilk sayfa yüklenir', (tester) async {
      await pumpExplore(tester);

      await provider.loadMoreAnimals();

      await tester.pumpAndSettle();

      expect(provider.currentPage, 2);

      await tapText(tester, 'Kedi');

      expect(provider.currentPage, 1);
      expect(repository.lastPage, 1);
    });
  });

  // Boş sonuç ve hata yönetimi

  group('Keşfet boş sonuç ve hata durumları', () {
    testWidgets('Kayıt olmadığında EmptyView gösterilir', (tester) async {
      repository.totalCount = 0;

      await pumpExplore(tester);

      expect(find.byType(EmptyView), findsOneWidget);

      expect(find.text('0 sonuç'), findsOneWidget);
    });

    testWidgets('Filtresiz boş liste mesajı görüntülenir', (tester) async {
      repository.totalCount = 0;

      await pumpExplore(tester);

      expect(
        find.text('Henüz sahiplendirilmeyi bekleyen bir dost bulunmuyor.'),
        findsOneWidget,
      );
    });

    testWidgets('Filtreli boş liste mesajı görüntülenir', (tester) async {
      repository.totalCount = 0;

      await pumpExplore(tester);

      await tapText(tester, 'Kedi');

      expect(
        find.text('Aradığın kriterlere uygun bir dost bulunamadı.'),
        findsOneWidget,
      );
    });

    testWidgets('Arama sonucunda temizleme butonu görüntülenir', (
      tester,
    ) async {
      repository.totalCount = 0;

      await pumpExplore(tester);

      await search(tester, 'Pamuk');

      expect(find.text('Arama ve filtreleri temizle'), findsOneWidget);
    });

    testWidgets('Boş sonuç üzerinden arama sıfırlanabilir', (tester) async {
      repository.totalCount = 0;

      await pumpExplore(tester);

      await search(tester, 'Pamuk');

      await tapText(tester, 'Arama ve filtreleri temizle');

      expect(provider.searchQuery, isEmpty);
      expect(provider.hasActiveFilters, isFalse);
    });

    testWidgets('Hayvan sorgusu başarısızsa hata gösterilir', (tester) async {
      repository.failAnimals = true;

      await pumpExplore(tester);

      expect(find.byType(ErrorView), findsOneWidget);

      expect(find.byType(AnimalCard), findsNothing);
    });

    testWidgets('Hayvan türleri yüklenemezse hata gösterilir', (tester) async {
      repository.failTypes = true;

      await pumpExplore(tester);

      expect(find.byType(ErrorView), findsOneWidget);

      expect(repository.animalCallCount, 0);
    });

    testWidgets('Hayvan sorgusu hatasından sonra tekrar denenebilir', (
      tester,
    ) async {
      repository.failAnimals = true;

      await pumpExplore(tester);

      repository.failAnimals = false;

      final errorView = tester.widget<ErrorView>(find.byType(ErrorView));

      errorView.onRetry!();

      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsNothing);

      expect(find.byType(AnimalCard), findsWidgets);
    });

    testWidgets('Tür yükleme hatasından sonra tekrar denenebilir', (
      tester,
    ) async {
      repository.failTypes = true;

      await pumpExplore(tester);

      repository.failTypes = false;

      final errorView = tester.widget<ErrorView>(find.byType(ErrorView));

      errorView.onRetry!();

      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsNothing);

      expect(find.byType(AnimalCard), findsWidgets);
    });

    testWidgets('Tekrar denemede seçili kategori korunur', (tester) async {
      await pumpExplore(tester);

      repository.failAnimals = true;

      await tapText(tester, 'Kedi');

      expect(find.byType(ErrorView), findsOneWidget);

      repository.failAnimals = false;

      final errorView = tester.widget<ErrorView>(find.byType(ErrorView));

      errorView.onRetry!();

      await tester.pumpAndSettle();

      expect(repository.lastTypeIds, [1]);

      expect(provider.exploreCategory, AnimalCategory.cat);
    });
  });
  // Filtre paneli ve keşfet ekranı entegrasyonu

  group('Keşfet filtre entegrasyonu', () {
    testWidgets('Filtre butonu paneli açar', (tester) async {
      await pumpExplore(tester);

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      expect(find.byType(AnimalFilterSheet), findsOneWidget);
    });

    testWidgets('Panel açılması yeni hayvan sorgusu göndermez', (tester) async {
      await pumpExplore(tester);

      final count = repository.animalCallCount;

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      expect(repository.animalCallCount, count);
    });

    testWidgets('Uygulanmayan seçimler veri sorgusu oluşturmaz', (
      tester,
    ) async {
      await pumpExplore(tester);

      final count = repository.animalCallCount;

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      await tapText(tester, 'Dişi');

      expect(repository.animalCallCount, count);
      expect(provider.gender, isNull);
    });

    testWidgets('Dişi filtresi repository katmanına aktarılır', (tester) async {
      await pumpExplore(tester);

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      await tapText(tester, 'Dişi');
      await tapText(tester, 'Uygula');

      expect(provider.gender, 'female');
      expect(repository.lastGender, 'female');

      expect(provider.activeFilterCount, 1);
    });

    testWidgets('Erkek filtresi repository katmanına aktarılır', (
      tester,
    ) async {
      await pumpExplore(tester);

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      await tapText(tester, 'Erkek');
      await tapText(tester, 'Uygula');

      expect(provider.gender, 'male');
      expect(repository.lastGender, 'male');
    });

    testWidgets('Yaş aralığı sorguya doğru aktarılır', (tester) async {
      await pumpExplore(tester);

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      final ageFields = find.descendant(
        of: find.byType(AnimalFilterSheet),
        matching: find.byType(TextField),
      );

      await tester.enterText(ageFields.at(0), '1');
      await tester.enterText(ageFields.at(1), '4');

      await tapText(tester, 'Uygula');

      expect(repository.lastMinAge, 1);
      expect(repository.lastMaxAge, 4);

      expect(provider.activeFilterCount, 1);
    });

    testWidgets('Geçersiz yaş aralığı sorgu oluşturmaz', (tester) async {
      await pumpExplore(tester);

      final count = repository.animalCallCount;

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      final ageFields = find.descendant(
        of: find.byType(AnimalFilterSheet),
        matching: find.byType(TextField),
      );

      await tester.enterText(ageFields.at(0), '8');
      await tester.enterText(ageFields.at(1), '2');

      await tapText(tester, 'Uygula');

      expect(repository.animalCallCount, count);

      expect(find.byType(AnimalFilterSheet), findsOneWidget);

      expect(provider.minAge, isNull);
      expect(provider.maxAge, isNull);
    });

    testWidgets('Birleşik filtrelerde üç aktif filtre gösterilir', (
      tester,
    ) async {
      await pumpExplore(tester);

      await tapText(tester, 'Kedi');

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      final ageFields = find.descendant(
        of: find.byType(AnimalFilterSheet),
        matching: find.byType(TextField),
      );

      await tester.enterText(ageFields.at(0), '1');
      await tester.enterText(ageFields.at(1), '4');

      await tapText(tester, 'Dişi');
      await tapText(tester, 'Uygula');

      expect(provider.activeFilterCount, 3);

      expect(find.text('3'), findsOneWidget);

      expect(repository.lastTypeIds, [1]);
      expect(repository.lastMinAge, 1);
      expect(repository.lastMaxAge, 4);
      expect(repository.lastGender, 'female');
    });

    testWidgets('Filtre uygulanırken arama metni korunur', (tester) async {
      await pumpExplore(tester);

      await search(tester, 'Pamuk');

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      await tapText(tester, 'Erkek');
      await tapText(tester, 'Uygula');

      expect(provider.searchQuery, 'Pamuk');
      expect(repository.lastSearchQuery, 'Pamuk');
      expect(repository.lastGender, 'male');
    });

    testWidgets('Kategori değişimi yaş ve cinsiyeti korur', (tester) async {
      await pumpExplore(tester);

      await provider.applyFilters(minAge: 1, maxAge: 5, gender: 'female');

      await tester.pumpAndSettle();

      await tapText(tester, 'Köpek');

      expect(repository.lastTypeIds, [2]);
      expect(repository.lastMinAge, 1);
      expect(repository.lastMaxAge, 5);
      expect(repository.lastGender, 'female');
    });

    testWidgets('Panel kapatıldığında eski filtreler korunur', (tester) async {
      await pumpExplore(tester);

      await provider.applyFilters(minAge: 2, gender: 'female');

      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      await tapText(tester, 'Temizle');

      final closeButton = find.byTooltip('Filtre panelini kapat');

      await tester.ensureVisible(closeButton);
      await tester.pumpAndSettle();

      await tester.tap(closeButton);
      await tester.pumpAndSettle();

      expect(provider.minAge, 2);
      expect(provider.gender, 'female');

      expect(provider.activeFilterCount, 2);
    });

    testWidgets('Temizle ve Uygula filtreleri kaldırır', (tester) async {
      await pumpExplore(tester);

      await provider.applyFilters(
        animalTypeIds: [1],
        category: AnimalCategory.cat,
        minAge: 2,
        maxAge: 6,
        gender: 'female',
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      await tapText(tester, 'Temizle');
      await tapText(tester, 'Uygula');

      expect(provider.activeFilterCount, 0);

      expect(provider.selectedTypeIds, isNull);
      expect(provider.minAge, isNull);
      expect(provider.maxAge, isNull);
      expect(provider.gender, isNull);

      expect(provider.exploreCategory, AnimalCategory.all);
    });

    testWidgets('Değişmeyen filtreler tekrar sorgulanmaz', (tester) async {
      await pumpExplore(tester);

      await tapText(tester, 'Kedi');

      final count = repository.animalCallCount;

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      await tapText(tester, 'Uygula');

      expect(repository.animalCallCount, count);
    });
  });

  // Ana sayfadan keşfet ekranına aktarım

  group('Ana sayfa keşfet bağlantısı', () {
    testWidgets('Başlangıç arama metni aktarılır', (tester) async {
      await pumpExplore(tester, initialQuery: 'Pamuk', requestId: 1);

      expect(provider.searchQuery, 'Pamuk');

      expect(repository.lastSearchQuery, 'Pamuk');

      expect(find.text('Pamuk'), findsOneWidget);
    });

    testWidgets('Kedi kategorisi aktarılır', (tester) async {
      await pumpExplore(
        tester,
        initialCategory: AnimalCategory.cat,
        requestId: 1,
      );

      expect(provider.exploreCategory, AnimalCategory.cat);

      expect(repository.lastTypeIds, [1]);
    });

    testWidgets('Köpek kategorisi aktarılır', (tester) async {
      await pumpExplore(
        tester,
        initialCategory: AnimalCategory.dog,
        requestId: 1,
      );

      expect(provider.exploreCategory, AnimalCategory.dog);

      expect(repository.lastTypeIds, [2]);
    });

    testWidgets('Diğer kategorisi aktarılır', (tester) async {
      await pumpExplore(
        tester,
        initialCategory: AnimalCategory.other,
        requestId: 1,
      );

      expect(repository.lastTypeIds, [3, 4, 5]);
    });

    testWidgets('Arama ve kategori birlikte aktarılır', (tester) async {
      await pumpExplore(
        tester,
        initialQuery: 'Pamuk',
        initialCategory: AnimalCategory.dog,
        requestId: 1,
      );

      expect(repository.lastSearchQuery, 'Pamuk');
      expect(repository.lastTypeIds, [2]);

      expect(provider.activeFilterCount, 1);
    });

    testWidgets('Ana sayfadan filtre paneli doğrudan açılır', (tester) async {
      await pumpExplore(tester, openFilters: true, requestId: 1);

      expect(find.byType(AnimalFilterSheet), findsOneWidget);
    });

    testWidgets('Filtre paneli istek olmadan açılmaz', (tester) async {
      await pumpExplore(
        tester,
        initialCategory: AnimalCategory.cat,
        requestId: 1,
      );

      expect(find.byType(AnimalFilterSheet), findsNothing);
    });

    testWidgets('Aktarılan arama gereksiz sorgu oluşturmaz', (tester) async {
      await pumpExplore(
        tester,
        initialQuery: 'Boncuk',
        initialCategory: AnimalCategory.cat,
        requestId: 1,
      );

      await tester.pump(const Duration(milliseconds: 500));

      await tester.pumpAndSettle();

      expect(repository.animalCallCount, 1);
    });

    testWidgets('Tümünü gör önceki filtreleri sıfırlar', (tester) async {
      await provider.applyFilters(minAge: 2, maxAge: 5, gender: 'female');

      await pumpExplore(
        tester,
        initialCategory: AnimalCategory.dog,
        requestId: 1,
      );

      expect(provider.minAge, isNull);
      expect(provider.maxAge, isNull);
      expect(provider.gender, isNull);

      expect(provider.selectedTypeIds, [2]);
    });

    testWidgets('Doğrudan sekme açılışı filtreleri korur', (tester) async {
      await provider.applyFilters(minAge: 1, maxAge: 4, gender: 'male');

      await pumpExplore(tester);

      expect(provider.minAge, 1);
      expect(provider.maxAge, 4);
      expect(provider.gender, 'male');
    });
  });

  // Sayfalama ve yenileme

  group('Keşfet sayfalama ve yenileme', () {
    testWidgets('İkinci sayfa mevcut kayıtların sonuna eklenir', (
      tester,
    ) async {
      repository.totalCount = 30;

      await pumpExplore(tester);

      expect(provider.animals.length, 12);

      await provider.loadMoreAnimals();

      await tester.pumpAndSettle();

      expect(provider.animals.length, 24);

      expect(provider.animals.first.animal.id, '0');
      expect(provider.animals.last.animal.id, '23');

      expect(provider.currentPage, 2);
    });

    testWidgets('Son sayfadaki kayıtlar doğru eklenir', (tester) async {
      repository.totalCount = 25;

      await pumpExplore(tester);

      await provider.loadMoreAnimals();
      await provider.loadMoreAnimals();

      await tester.pumpAndSettle();

      expect(provider.animals.length, 25);
      expect(provider.currentPage, 3);

      expect(provider.hasMore, isFalse);
    });

    testWidgets('Son sayfadan sonra yeni sorgu gönderilmez', (tester) async {
      repository.totalCount = 13;

      await pumpExplore(tester);

      await provider.loadMoreAnimals();

      await tester.pumpAndSettle();

      final count = repository.animalCallCount;

      await provider.loadMoreAnimals();

      expect(repository.animalCallCount, count);
    });

    testWidgets('Liste sonuna yaklaşınca yeni sayfa yüklenir', (tester) async {
      repository.totalCount = 30;

      await pumpExplore(tester);

      final scrollView = tester.widget<CustomScrollView>(
        find.byType(CustomScrollView),
      );

      final controller = scrollView.controller!;

      controller.jumpTo(controller.position.maxScrollExtent);

      await tester.pumpAndSettle();

      expect(provider.currentPage, greaterThan(1));

      expect(provider.animals.length, greaterThan(12));
    });

    testWidgets('Sayfalama hatasında mevcut kayıtlar korunur', (tester) async {
      repository.totalCount = 30;

      await pumpExplore(tester);

      repository.failAnimals = true;

      await provider.loadMoreAnimals();

      await tester.pumpAndSettle();

      expect(provider.animals.length, 12);
      expect(provider.currentPage, 1);

      expect(provider.loadMoreError, isNotNull);
    });

    testWidgets('Başarısız sayfalama yeniden denenebilir', (tester) async {
      repository.totalCount = 30;

      await pumpExplore(tester);

      repository.failAnimals = true;

      await provider.loadMoreAnimals();

      await tester.pumpAndSettle();

      repository.failAnimals = false;

      await provider.loadMoreAnimals();

      await tester.pumpAndSettle();

      expect(provider.loadMoreError, isNull);

      expect(provider.animals.length, 24);
      expect(provider.currentPage, 2);
    });

    testWidgets('Arama değişince sayfalama sıfırlanır', (tester) async {
      await pumpExplore(tester);

      await provider.loadMoreAnimals();

      await tester.pumpAndSettle();

      expect(provider.currentPage, 2);

      await search(tester, 'Pamuk');

      expect(provider.currentPage, 1);

      expect(repository.lastPage, 1);
      expect(repository.lastSearchQuery, 'Pamuk');
    });

    testWidgets('Filtre değişince sayfalama sıfırlanır', (tester) async {
      await pumpExplore(tester);

      await provider.loadMoreAnimals();

      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      await tapText(tester, 'Dişi');
      await tapText(tester, 'Uygula');

      expect(provider.currentPage, 1);
      expect(repository.lastPage, 1);

      expect(repository.lastGender, 'female');
    });

    testWidgets('Yenileme işlemi yeni sorgu gönderir', (tester) async {
      await pumpExplore(tester);

      final count = repository.animalCallCount;

      final refresh = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );

      await refresh.onRefresh();

      await tester.pumpAndSettle();

      expect(repository.animalCallCount, count + 1);
    });

    testWidgets('Yenileme aktif filtreleri korur', (tester) async {
      await pumpExplore(tester);

      await tapText(tester, 'Kedi');

      await search(tester, 'Pamuk');

      final refresh = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );

      await refresh.onRefresh();

      await tester.pumpAndSettle();

      expect(repository.lastTypeIds, [1]);

      expect(repository.lastSearchQuery, 'Pamuk');
    });

    testWidgets('Yenileme işlemi ilk sayfaya döner', (tester) async {
      await pumpExplore(tester);

      await provider.loadMoreAnimals();

      await tester.pumpAndSettle();

      final refresh = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );

      await refresh.onRefresh();

      await tester.pumpAndSettle();

      expect(provider.currentPage, 1);
      expect(repository.lastPage, 1);
    });
  });

  // Ekran uyumluluğu ve erişilebilirlik

  group('Keşfet ekranı uyumluluğu', () {
    testWidgets('Dar telefon ekranında taşma oluşmaz', (tester) async {
      await pumpExplore(tester, width: 320, height: 700);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet ekranında taşma oluşmaz', (tester) async {
      await pumpExplore(tester, width: 800, height: 1200);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Büyütülmüş yazı boyutunda taşma oluşmaz', (tester) async {
      await pumpExplore(tester, width: 400, height: 1000, textScale: 1.5);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Boş sonuç küçük ekranda görüntülenebilir', (tester) async {
      repository.totalCount = 0;

      await pumpExplore(tester, width: 320, height: 600);

      expect(find.byType(EmptyView), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Arama temizleme butonu erişilebilir', (tester) async {
      await pumpExplore(tester);

      await search(tester, 'Pamuk');

      expect(find.byTooltip('Aramayı temizle'), findsOneWidget);
    });

    testWidgets('Filtre panelini kapatma açıklaması bulunur', (tester) async {
      await pumpExplore(tester);

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Filtre panelini kapat'), findsOneWidget);
    });

    testWidgets('Aktif filtre sayacı erişilebilir açıklama içerir', (
      tester,
    ) async {
      await pumpExplore(tester);

      await tapText(tester, 'Kedi');

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == '1 aktif filtre',
        ),
        findsOneWidget,
      );
    });
  });
}
