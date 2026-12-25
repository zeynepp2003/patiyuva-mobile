// P-6.5 - Kullanıcı ana sayfası ve navigasyon testleri

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/models/animal_card_data.dart';
import 'package:patiyuva_mobile/models/user_profile.dart';
import 'package:patiyuva_mobile/providers/animal_provider.dart';
import 'package:patiyuva_mobile/providers/auth_provider.dart';
import 'package:patiyuva_mobile/screens/home/user_home_screen.dart';
import 'package:patiyuva_mobile/screens/home/user_main_screen.dart';
import 'package:patiyuva_mobile/screens/profile/profile_screen.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/animal_card.dart';
import 'package:patiyuva_mobile/widgets/animal_category_chip.dart';
import 'package:patiyuva_mobile/widgets/compatibility_banner.dart';
import 'package:patiyuva_mobile/widgets/empty_view.dart';
import 'package:patiyuva_mobile/widgets/error_view.dart';
import 'package:patiyuva_mobile/widgets/loading_view.dart';
import 'package:patiyuva_mobile/widgets/user_bottom_navigation.dart';

import 'animal_provider_test.dart' show FakeAnimalRepository, createAnimal;

import 'auth_provider_test.dart' show FakeAuthRepository, FakeProfileRepository;

// Ana sayfaya özel kontrollü veri kaynağı

class HomeAnimalRepository extends FakeAnimalRepository {
  int recentItemCount = 6;

  Completer<List<AnimalCardData>>? pendingRequest;

  @override
  Future<List<AnimalCardData>> getRecentAnimals({
    Iterable<int>? animalTypeIds,
  }) async {
    recentCallCount++;

    lastTypeIds = animalTypeIds?.toList();

    if (failRecent) {
      throw Exception('Hayvanlar yüklenemedi.');
    }

    if (pendingRequest != null) {
      return pendingRequest!.future;
    }

    return List.generate(
      recentItemCount,
      (index) => createAnimal('recent-$index'),
    );
  }
}

void main() {
  late FakeAuthRepository authRepository;
  late FakeProfileRepository profileRepository;

  late HomeAnimalRepository animalRepository;

  late AuthProvider authProvider;
  late AnimalProvider animalProvider;

  setUp(() async {
    authRepository = FakeAuthRepository();

    profileRepository = FakeProfileRepository();

    animalRepository = HomeAnimalRepository();

    authRepository.createSession();

    authProvider = AuthProvider(authRepository, profileRepository);

    animalProvider = AnimalProvider(animalRepository);

    await authProvider.initialize();
  });

  tearDown(() async {
    animalProvider.dispose();

    authProvider.dispose();

    await authRepository.dispose();
  });

  // Test ekranının boyutlarını kontrol eder.

  void configureScreen(
    WidgetTester tester, {
    double width = 400,
    double height = 1900,
  }) {
    tester.view.devicePixelRatio = 1;

    tester.view.physicalSize = Size(width, height);

    addTearDown(tester.view.resetPhysicalSize);

    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> changeAvatarPath(String? path) async {
    final profile = profileRepository.profile;

    profileRepository.profile = UserProfile(
      id: profile.id,
      roleId: profile.roleId,
      fullName: profile.fullName,
      phone: profile.phone,
      city: profile.city,
      avatarUrl: path,
      createdAt: profile.createdAt,
    );

    await authProvider.initialize();
  }
  // Ana sayfa test ortamı

  Future<void> pumpHome(
    WidgetTester tester, {
    VoidCallback? onProfile,
    VoidCallback? onNotifications,
    VoidCallback? onStartTest,
    ExploreCallback? onExplore,
    ValueChanged<String>? onAnimalTap,
    double width = 400,
    double height = 1900,
    double textScale = 1,
    bool settle = true,
  }) async {
    configureScreen(tester, width: width, height: height);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(
              size: Size(width, height),
              textScaler: TextScaler.linear(textScale),
            ),
            child: UserHomeScreen(
              authProvider: authProvider,
              animalProvider: animalProvider,
              onProfile: onProfile ?? () {},
              onNotifications: onNotifications,
              onStartTest: onStartTest,
              onExplore: onExplore,
              onAnimalTap: onAnimalTap,
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    if (settle) {
      await tester.pumpAndSettle();
    }
  }

  // Alt navigasyon test ortamı

  Future<void> pumpMain(
    WidgetTester tester, {
    double width = 400,
    double height = 900,
  }) async {
    configureScreen(tester, width: width, height: height);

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
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text);

    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();

    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('Ana sayfa - Karşılama alanı', () {
    testWidgets('Kullanıcının ilk adı gösterilir', (tester) async {
      await pumpHome(tester);

      expect(find.text('Merhaba, Ayşe!'), findsOneWidget);
    });

    testWidgets('Karşılamada soyadı gösterilmez', (tester) async {
      await pumpHome(tester);

      expect(find.text('Merhaba, Ayşe Yılmaz!'), findsNothing);
    });

    testWidgets('Ad bilgisi boşsa genel karşılama gösterilir', (tester) async {
      profileRepository.profile = UserProfile(
        id: 'test-user-id',
        roleId: 1,
        fullName: '',
        phone: '05551234567',
        city: 'Gaziantep',
        createdAt: DateTime(2026, 1, 1),
      );

      await authProvider.initialize();

      await pumpHome(tester);

      expect(find.text('Merhaba!'), findsOneWidget);
    });

    testWidgets('Karşılama açıklaması gösterilir', (tester) async {
      await pumpHome(tester);

      expect(find.text('Bugün yeni bir dostla tanış.'), findsOneWidget);
    });

    testWidgets('Profil fotoğrafı yoksa pati gösterilir', (tester) async {
      await pumpHome(tester);

      expect(
        find.descendant(
          of: find.byTooltip('Profilim'),
          matching: find.byIcon(Icons.pets_rounded),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Profil fotoğrafına dokunulabilir', (tester) async {
      int count = 0;

      await pumpHome(tester, onProfile: () => count++);

      await tester.tap(find.byTooltip('Profilim'));
      await tester.pumpAndSettle();

      expect(count, 1);
    });

    testWidgets('Bildirim simgesi görüntülenir', (tester) async {
      await pumpHome(tester);

      expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    });

    testWidgets('Bildirim butonu callback çalıştırır', (tester) async {
      int count = 0;

      await pumpHome(tester, onNotifications: () => count++);

      await tester.tap(find.byTooltip('Bildirimler'));
      await tester.pumpAndSettle();

      expect(count, 1);
    });
  });

  group('Ana sayfa - Arama ve filtreleme', () {
    testWidgets('Arama alanı görüntülenir', (tester) async {
      await pumpHome(tester);

      expect(find.byType(TextField), findsOneWidget);

      expect(find.text('Hayvan ara...'), findsOneWidget);
    });

    testWidgets('Arama simgesi görüntülenir', (tester) async {
      await pumpHome(tester);

      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
    });

    testWidgets('Arama alanına metin girilebilir', (tester) async {
      await pumpHome(tester);

      await tester.enterText(find.byType(TextField), 'Pamuk');

      await tester.pump();

      expect(find.text('Pamuk'), findsOneWidget);
    });

    testWidgets('Boş aramada temizleme butonu görünmez', (tester) async {
      await pumpHome(tester);

      expect(find.byTooltip('Aramayı temizle'), findsNothing);
    });

    testWidgets('Metin girildiğinde temizleme butonu görünür', (tester) async {
      await pumpHome(tester);

      await tester.enterText(find.byType(TextField), 'Pamuk');

      await tester.pump();

      expect(find.byTooltip('Aramayı temizle'), findsOneWidget);
    });

    testWidgets('Arama metni temizlenebilir', (tester) async {
      await pumpHome(tester);

      await tester.enterText(find.byType(TextField), 'Pamuk');

      await tester.pump();

      await tester.tap(find.byTooltip('Aramayı temizle'));

      await tester.pumpAndSettle();

      expect(find.text('Pamuk'), findsNothing);

      expect(find.byTooltip('Aramayı temizle'), findsNothing);
    });

    testWidgets('Arama metni Keşfet ekranına aktarılır', (tester) async {
      String? receivedQuery;
      AnimalCategory? receivedCategory;
      bool? receivedFilters;

      await pumpHome(
        tester,
        onExplore: (query, category, filters) {
          receivedQuery = query;
          receivedCategory = category;
          receivedFilters = filters;
        },
      );

      await tester.enterText(find.byType(TextField), '  Pamuk  ');

      await tester.testTextInput.receiveAction(TextInputAction.search);

      await tester.pumpAndSettle();

      expect(receivedQuery, 'Pamuk');
      expect(receivedCategory, AnimalCategory.all);
      expect(receivedFilters, isFalse);
    });

    testWidgets('Arama seçilen kategoriyi korur', (tester) async {
      AnimalCategory? receivedCategory;

      await pumpHome(
        tester,
        onExplore: (query, category, filters) {
          receivedCategory = category;
        },
      );

      await tapText(tester, 'Köpek');

      await tester.enterText(find.byType(TextField), 'Karabaş');

      await tester.testTextInput.receiveAction(TextInputAction.search);

      await tester.pumpAndSettle();

      expect(receivedCategory, AnimalCategory.dog);
    });

    testWidgets('Filtre butonu görüntülenir', (tester) async {
      await pumpHome(tester);

      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
    });

    testWidgets('Filtre paneli açma isteği gönderilir', (tester) async {
      bool? openFilters;

      await pumpHome(
        tester,
        onExplore: (query, category, filters) {
          openFilters = filters;
        },
      );

      await tester.tap(find.byTooltip('Filtrele'));
      await tester.pumpAndSettle();

      expect(openFilters, isTrue);
    });

    testWidgets('Ana sayfada yazarken keşfet sorgusu yapılmaz', (tester) async {
      await pumpHome(tester);

      await tester.enterText(find.byType(TextField), 'Pamuk');

      await tester.pump(const Duration(milliseconds: 600));

      expect(animalRepository.animalCallCount, 0);

      expect(animalRepository.recentCallCount, 1);
    });
  });

  group('Ana sayfa - Hayvan kategorileri', () {
    testWidgets('Dört kategori oluşturulur', (tester) async {
      await pumpHome(tester);

      expect(find.byType(AnimalCategoryChip), findsNWidgets(4));

      expect(find.text('Tümü'), findsOneWidget);
      expect(find.text('Kedi'), findsOneWidget);
      expect(find.text('Köpek'), findsOneWidget);
      expect(find.text('Diğer'), findsOneWidget);
    });

    testWidgets('Başlangıçta Tümü seçilidir', (tester) async {
      await pumpHome(tester);

      expect(animalProvider.selectedCategory, AnimalCategory.all);
    });

    testWidgets('Kedi kategorisi seçilebilir', (tester) async {
      await pumpHome(tester);

      await tapText(tester, 'Kedi');

      expect(animalProvider.selectedCategory, AnimalCategory.cat);

      expect(animalRepository.lastTypeIds, [1]);
    });

    testWidgets('Köpek kategorisi seçilebilir', (tester) async {
      await pumpHome(tester);

      await tapText(tester, 'Köpek');

      expect(animalProvider.selectedCategory, AnimalCategory.dog);

      expect(animalRepository.lastTypeIds, [2]);
    });

    testWidgets('Diğer kategorisi seçilebilir', (tester) async {
      await pumpHome(tester);

      await tapText(tester, 'Diğer');

      expect(animalProvider.selectedCategory, AnimalCategory.other);

      expect(animalRepository.lastTypeIds, [3, 4, 5]);
    });

    testWidgets('Tümü seçildiğinde kategori filtresi temizlenir', (
      tester,
    ) async {
      await pumpHome(tester);

      await tapText(tester, 'Kedi');
      await tapText(tester, 'Tümü');

      expect(animalProvider.selectedCategory, AnimalCategory.all);

      expect(animalRepository.lastTypeIds, isNull);
    });

    testWidgets('Aynı kategori tekrar gereksiz sorgu oluşturmaz', (
      tester,
    ) async {
      await pumpHome(tester);

      await tapText(tester, 'Kedi');

      final previousCount = animalRepository.recentCallCount;

      await tapText(tester, 'Kedi');

      expect(animalRepository.recentCallCount, previousCount);
    });

    testWidgets('Kategori seçimi keşfet listesini yüklemez', (tester) async {
      await pumpHome(tester);

      await tapText(tester, 'Kedi');

      expect(animalRepository.animalCallCount, 0);
    });
  });

  group('Ana sayfa - Uyumluluk kartı', () {
    testWidgets('Uyumluluk kartı görüntülenir', (tester) async {
      await pumpHome(tester);

      expect(find.byType(CompatibilityBanner), findsOneWidget);
    });

    testWidgets('Uyumluluk başlığı görüntülenir', (tester) async {
      await pumpHome(tester);

      expect(find.text('Sana uygun dostu bul'), findsOneWidget);
    });

    testWidgets('Uyumluluk açıklaması görüntülenir', (tester) async {
      await pumpHome(tester);

      expect(
        find.text('Yaşam tarzına en uygun dostunu keşfet.'),
        findsOneWidget,
      );
    });

    testWidgets('Uyum testi butonu callback çalıştırır', (tester) async {
      int count = 0;

      await pumpHome(tester, onStartTest: () => count++);

      await tapText(tester, 'Uyum testine başla');

      expect(count, 1);
    });
  });

  group('Ana sayfa - Son eklenen hayvanlar', () {
    testWidgets('Son eklenenler başlığı görüntülenir', (tester) async {
      await pumpHome(tester);

      expect(find.text('Son eklenenler'), findsOneWidget);
    });

    testWidgets('Hayvanlar ilk açılışta bir kez yüklenir', (tester) async {
      await pumpHome(tester);

      expect(animalRepository.recentCallCount, 1);
    });

    testWidgets('Altı hayvan kartı gösterilir', (tester) async {
      await pumpHome(tester);

      expect(find.byType(AnimalCard), findsNWidgets(6));
    });

    testWidgets('Altıdan fazla hayvan gösterilmez', (tester) async {
      animalRepository.recentItemCount = 10;

      await pumpHome(tester);

      expect(find.byType(AnimalCard), findsNWidgets(6));

      expect(find.byKey(const ValueKey('recent-6')), findsNothing);
    });

    testWidgets('Tek hayvan doğru gösterilir', (tester) async {
      animalRepository.recentItemCount = 1;

      await pumpHome(tester);

      expect(find.byType(AnimalCard), findsOneWidget);

      expect(find.text('Hayvan recent-0'), findsOneWidget);
    });

    testWidgets('Hayvan kartı doğru kimliği aktarır', (tester) async {
      String? selectedId;

      await pumpHome(
        tester,
        onAnimalTap: (id) {
          selectedId = id;
        },
      );

      await tester.tap(find.byKey(const ValueKey('recent-0')));

      await tester.pumpAndSettle();

      expect(selectedId, 'recent-0');
    });

    testWidgets('Tümünü gör seçilen kategoriyi aktarır', (tester) async {
      AnimalCategory? selectedCategory;
      String? searchQuery;
      bool? showFilters;

      await pumpHome(
        tester,
        onExplore: (query, category, filters) {
          selectedCategory = category;
          searchQuery = query;
          showFilters = filters;
        },
      );

      await tapText(tester, 'Kedi');

      await tapText(tester, 'Tümünü gör');

      expect(selectedCategory, AnimalCategory.cat);
      expect(searchQuery, '');
      expect(showFilters, isFalse);
    });
  });

  group('Ana sayfa - Veri durumları', () {
    testWidgets('Yükleme sırasında LoadingView gösterilir', (tester) async {
      final completer = Completer<List<AnimalCardData>>();

      animalRepository.pendingRequest = completer;

      await pumpHome(tester, settle: false);

      expect(find.byType(LoadingView), findsOneWidget);

      expect(find.text('Merhaba, Ayşe!'), findsOneWidget);

      completer.complete([]);

      await tester.pumpAndSettle();

      expect(find.byType(LoadingView), findsNothing);
    });

    testWidgets('Boş listede EmptyView gösterilir', (tester) async {
      animalRepository.recentItemCount = 0;

      await pumpHome(tester);

      expect(find.byType(EmptyView), findsOneWidget);

      expect(find.byType(AnimalCard), findsNothing);

      expect(
        find.text('Henüz sahiplendirilmeyi bekleyen bir dost bulunmuyor.'),
        findsOneWidget,
      );
    });

    testWidgets('Boş kategori mesajı görüntülenir', (tester) async {
      animalRepository.recentItemCount = 0;

      await pumpHome(tester);

      await tapText(tester, 'Kedi');

      expect(
        find.text('Bu kategoride henüz bir dost bulunmuyor.'),
        findsOneWidget,
      );
    });

    testWidgets('Veri hatasında ErrorView gösterilir', (tester) async {
      animalRepository.failRecent = true;

      await pumpHome(tester);

      expect(find.byType(ErrorView), findsOneWidget);

      expect(find.text('Tekrar Dene'), findsOneWidget);
    });

    testWidgets('Hata durumunda karşılama alanı korunur', (tester) async {
      animalRepository.failRecent = true;

      await pumpHome(tester);

      expect(find.text('Merhaba, Ayşe!'), findsOneWidget);

      expect(find.byType(TextField), findsOneWidget);

      expect(find.byType(CompatibilityBanner), findsOneWidget);
    });

    testWidgets('Tekrar deneme sonrasında liste yüklenir', (tester) async {
      animalRepository.failRecent = true;

      await pumpHome(tester);

      animalRepository.failRecent = false;

      await tapText(tester, 'Tekrar Dene');

      expect(find.byType(ErrorView), findsNothing);

      expect(find.byType(AnimalCard), findsNWidgets(6));
    });

    testWidgets('Tekrar deneme kategori seçimini korur', (tester) async {
      await pumpHome(tester);

      animalRepository.failRecent = true;

      await tapText(tester, 'Köpek');

      expect(find.byType(ErrorView), findsOneWidget);

      animalRepository.failRecent = false;

      await tapText(tester, 'Tekrar Dene');

      expect(animalProvider.selectedCategory, AnimalCategory.dog);

      expect(animalRepository.lastTypeIds, [2]);
    });

    testWidgets('Yenileme işlemi tekrar veri yükler', (tester) async {
      await pumpHome(tester);

      final initialCount = animalRepository.recentCallCount;

      final indicator = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );

      await indicator.onRefresh();

      await tester.pumpAndSettle();

      expect(animalRepository.recentCallCount, initialCount + 1);
    });
  });

  group('Kullanıcı navigasyonu', () {
    testWidgets('Alt navigasyon görüntülenir', (tester) async {
      await pumpMain(tester);

      expect(find.byType(UserBottomNavigation), findsOneWidget);

      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('Beş navigasyon sekmesi bulunur', (tester) async {
      await pumpMain(tester);

      expect(find.byType(NavigationDestination), findsNWidgets(5));

      expect(find.text('Ana Sayfa'), findsOneWidget);
      expect(find.text('Keşfet'), findsOneWidget);
      expect(find.text('Favoriler'), findsOneWidget);
      expect(find.text('Başvurular'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
    });

    testWidgets('Başlangıçta ana sayfa seçilidir', (tester) async {
      await pumpMain(tester);

      final navigation = tester.widget<NavigationBar>(
        find.byType(NavigationBar),
      );

      expect(navigation.selectedIndex, 0);

      expect(find.byType(UserHomeScreen), findsOneWidget);
    });

    testWidgets('Keşfet sekmesine geçilebilir', (tester) async {
      await pumpMain(tester);

      await tapText(tester, 'Keşfet');

      final navigation = tester.widget<NavigationBar>(
        find.byType(NavigationBar),
      );

      expect(navigation.selectedIndex, 1);
    });

    testWidgets('Favoriler sekmesine geçilebilir', (tester) async {
      await pumpMain(tester);

      await tapText(tester, 'Favoriler');

      expect(find.text('Favorilerim'), findsOneWidget);
    });

    testWidgets('Başvurular sekmesine geçilebilir', (tester) async {
      await pumpMain(tester);

      await tapText(tester, 'Başvurular');

      expect(find.text('Başvurularım'), findsOneWidget);
    });

    testWidgets('Profil sekmesine geçilebilir', (tester) async {
      await pumpMain(tester);

      await tapText(tester, 'Profil');

      expect(find.byType(ProfileScreen), findsOneWidget);
    });

    testWidgets('Profil fotoğrafı profil ekranını açar', (tester) async {
      await pumpMain(tester);

      await tester.tap(find.byTooltip('Profilim'));

      await tester.pumpAndSettle();

      expect(find.byType(ProfileScreen), findsOneWidget);
    });

    testWidgets('Profilden ana sayfaya dönülebilir', (tester) async {
      await pumpMain(tester);

      await tapText(tester, 'Profil');

      await tester.tap(find.byIcon(Icons.arrow_back));

      await tester.pumpAndSettle();

      expect(find.byType(UserHomeScreen), findsOneWidget);
    });

    testWidgets('Profilden önceki sekmeye dönülebilir', (tester) async {
      await pumpMain(tester);

      await tapText(tester, 'Favoriler');

      await tapText(tester, 'Profil');

      await tester.tap(find.byIcon(Icons.arrow_back));

      await tester.pumpAndSettle();

      expect(find.text('Favorilerim'), findsOneWidget);
    });

    testWidgets('Sekme değişiminde kategori korunur', (tester) async {
      await pumpMain(tester);

      await tapText(tester, 'Kedi');

      await tapText(tester, 'Favoriler');

      await tapText(tester, 'Ana Sayfa');

      expect(animalProvider.selectedCategory, AnimalCategory.cat);
    });

    testWidgets('Sekme değişiminde arama metni korunur', (tester) async {
      await pumpMain(tester);

      await tester.enterText(find.byType(TextField), 'Pamuk');

      await tapText(tester, 'Favoriler');

      await tapText(tester, 'Ana Sayfa');

      expect(find.text('Pamuk'), findsOneWidget);
    });

    testWidgets('Ana sayfaya dönüldüğünde gereksiz sorgu yapılmaz', (
      tester,
    ) async {
      await pumpMain(tester);

      final count = animalRepository.recentCallCount;

      await tapText(tester, 'Favoriler');

      await tapText(tester, 'Ana Sayfa');

      expect(animalRepository.recentCallCount, count);
    });

    testWidgets('Kaydedilmemiş profil değişiklikleri uyarı verir', (
      tester,
    ) async {
      await pumpMain(tester);

      await tapText(tester, 'Profil');

      await tester.enterText(find.byType(TextFormField).at(3), 'Malatya');

      await tester.pump();

      await tapText(tester, 'Ana Sayfa');

      expect(find.text('Kaydedilmemiş Değişiklikler'), findsOneWidget);

      await tapText(tester, 'Düzenlemeye Devam Et');

      expect(find.byType(ProfileScreen), findsOneWidget);

      expect(find.text('Malatya'), findsOneWidget);
    });

    testWidgets('Değişiklikler silinince ana sayfaya dönülür', (tester) async {
      await pumpMain(tester);

      await tapText(tester, 'Profil');

      await tester.enterText(find.byType(TextFormField).at(3), 'Malatya');

      await tester.pump();

      await tapText(tester, 'Ana Sayfa');

      await tapText(tester, 'Değişiklikleri Sil');

      expect(find.byType(UserHomeScreen), findsOneWidget);

      expect(authProvider.currentProfile?.city, 'Gaziantep');

      expect(profileRepository.updateCallCount, 0);
    });
  });

  group('Ana sayfa - Ekran uyumluluğu', () {
    testWidgets('Dar ekranda taşma oluşmaz', (tester) async {
      await pumpHome(tester, width: 320, height: 900);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet genişliğinde taşma oluşmaz', (tester) async {
      await pumpHome(tester, width: 800, height: 1600);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Büyütülmüş yazılarda ekran çalışır', (tester) async {
      await pumpHome(tester, width: 400, height: 1200, textScale: 1.5);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Telefonda iki kart yan yana gösterilir', (tester) async {
      await pumpHome(tester, width: 400);

      final first = tester.getTopLeft(find.byKey(const ValueKey('recent-0')));

      final second = tester.getTopLeft(find.byKey(const ValueKey('recent-1')));

      expect(first.dy, second.dy);
      expect(first.dx, lessThan(second.dx));
    });

    testWidgets('Tablette üç kart yan yana gösterilir', (tester) async {
      await pumpHome(tester, width: 800);

      final first = tester.getTopLeft(find.byKey(const ValueKey('recent-0')));

      final third = tester.getTopLeft(find.byKey(const ValueKey('recent-2')));

      expect(first.dy, third.dy);
      expect(first.dx, lessThan(third.dx));
    });

    testWidgets('Dar ekranda kartlar tek sütuna geçer', (tester) async {
      await pumpHome(tester, width: 320);

      final first = tester.getTopLeft(find.byKey(const ValueKey('recent-0')));

      final second = tester.getTopLeft(find.byKey(const ValueKey('recent-1')));

      expect(first.dx, second.dx);
      expect(first.dy, lessThan(second.dy));
    });
  });
  group('Ana sayfa - Profil fotoğrafı yönetimi', () {
    testWidgets('Fotoğraf yoksa URL sorgusu yapılmaz', (tester) async {
      await pumpHome(tester);

      expect(profileRepository.avatarUrlCallCount, 0);
    });

    testWidgets('Boş fotoğraf yolu için sorgu yapılmaz', (tester) async {
      await changeAvatarPath('');

      await pumpHome(tester);

      expect(profileRepository.avatarUrlCallCount, 0);

      expect(
        find.descendant(
          of: find.byTooltip('Profilim'),
          matching: find.byIcon(Icons.pets_rounded),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Boşluk içeren fotoğraf yolu kullanılmaz', (tester) async {
      await changeAvatarPath('   ');

      await pumpHome(tester);

      expect(profileRepository.avatarUrlCallCount, 0);
    });

    testWidgets('Profil fotoğrafı için doğru dosya yolu sorgulanır', (
      tester,
    ) async {
      await changeAvatarPath('test-user-id/avatar.jpg');

      await pumpHome(tester);

      expect(profileRepository.avatarUrlCallCount, 1);

      expect(profileRepository.lastAvatarPath, 'test-user-id/avatar.jpg');
    });

    testWidgets('Profil fotoğrafı doğru URL ile oluşturulur', (tester) async {
      await changeAvatarPath('test-user-id/avatar.jpg');

      await pumpHome(tester);

      final finder = find.descendant(
        of: find.byTooltip('Profilim'),
        matching: find.byType(Image),
      );

      expect(finder, findsOneWidget);

      final image = tester.widget<Image>(finder);

      expect(image.image, isA<NetworkImage>());

      final networkImage = image.image as NetworkImage;

      expect(networkImage.url, 'https://example.com/test-user-id/avatar.jpg');

      expect(image.fit, BoxFit.cover);
      expect(image.width, 52);
      expect(image.height, 52);
    });

    testWidgets('Aynı profil tekrar yüklenince fotoğraf sorgulanmaz', (
      tester,
    ) async {
      await changeAvatarPath('test-user-id/avatar.jpg');

      await pumpHome(tester);

      final previousCount = profileRepository.avatarUrlCallCount;

      await authProvider.initialize();

      await tester.pumpAndSettle();

      expect(profileRepository.avatarUrlCallCount, previousCount);
    });

    testWidgets('Kategori değişikliği fotoğraf sorgusu oluşturmaz', (
      tester,
    ) async {
      await changeAvatarPath('test-user-id/avatar.jpg');

      await pumpHome(tester);

      final previousCount = profileRepository.avatarUrlCallCount;

      await tapText(tester, 'Kedi');

      await tapText(tester, 'Köpek');

      expect(profileRepository.avatarUrlCallCount, previousCount);
    });

    testWidgets('Arama işlemi fotoğraf sorgusu oluşturmaz', (tester) async {
      await changeAvatarPath('test-user-id/avatar.jpg');

      await pumpHome(tester);

      final previousCount = profileRepository.avatarUrlCallCount;

      await tester.enterText(find.byType(TextField), 'Pamuk');

      await tester.pump();

      expect(profileRepository.avatarUrlCallCount, previousCount);
    });

    testWidgets('Fotoğraf yolu değiştiğinde yeni URL alınır', (tester) async {
      await changeAvatarPath('test-user-id/old.jpg');

      await pumpHome(tester);

      expect(profileRepository.avatarUrlCallCount, 1);

      await changeAvatarPath('test-user-id/new.jpg');

      await tester.pumpAndSettle();

      expect(profileRepository.avatarUrlCallCount, 2);

      expect(profileRepository.lastAvatarPath, 'test-user-id/new.jpg');

      final finder = find.descendant(
        of: find.byTooltip('Profilim'),
        matching: find.byType(Image),
      );

      final image = tester.widget<Image>(finder);

      final networkImage = image.image as NetworkImage;

      expect(networkImage.url, 'https://example.com/test-user-id/new.jpg');
    });

    testWidgets('Fotoğraf kaldırıldığında pati simgesi gösterilir', (
      tester,
    ) async {
      await changeAvatarPath('test-user-id/avatar.jpg');

      await pumpHome(tester);

      await changeAvatarPath(null);

      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byTooltip('Profilim'),
          matching: find.byIcon(Icons.pets_rounded),
        ),
        findsOneWidget,
      );

      expect(
        find.descendant(
          of: find.byTooltip('Profilim'),
          matching: find.byType(Image),
        ),
        findsNothing,
      );
    });

    testWidgets('URL alınamazsa pati simgesi gösterilir', (tester) async {
      profileRepository.failAvatarUrl = true;

      await changeAvatarPath('test-user-id/avatar.jpg');

      await pumpHome(tester);

      expect(profileRepository.avatarUrlCallCount, 1);

      expect(
        find.descendant(
          of: find.byTooltip('Profilim'),
          matching: find.byIcon(Icons.pets_rounded),
        ),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('Fotoğraf hatasında profil ekranı açılabilir', (tester) async {
      profileRepository.failAvatarUrl = true;

      await changeAvatarPath('test-user-id/avatar.jpg');

      int profileTapCount = 0;

      await pumpHome(tester, onProfile: () => profileTapCount++);

      await tester.tap(find.byTooltip('Profilim'));

      await tester.pumpAndSettle();

      expect(profileTapCount, 1);
    });
  });
}
