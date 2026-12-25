// P-6.8 - Hayvan yönetimi ekranı widget testleri

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/models/animal_page_result.dart';
import 'package:patiyuva_mobile/models/role.dart';
import 'package:patiyuva_mobile/providers/auth_provider.dart';
import 'package:patiyuva_mobile/screens/auth/auth_gate.dart';
import 'package:patiyuva_mobile/screens/auth/login_screen.dart';
import 'package:patiyuva_mobile/screens/animals/animal_detail_screen.dart';
import 'package:patiyuva_mobile/screens/animals/animal_management_screen.dart';
import 'package:patiyuva_mobile/screens/home/shelter_manager_home_screen.dart';
import 'package:patiyuva_mobile/screens/profile/profile_screen.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/animal_management_card.dart';
import 'package:patiyuva_mobile/widgets/error_view.dart';

import 'auth_provider_test.dart' show FakeAuthRepository, FakeProfileRepository;

import 'animal_detail_provider_test.dart' show FakeAnimalDetailRepository;

import 'animal_management_provider_test.dart'
    show
        FakeManagementShelterRepository,
        createManagementShelter,
        createManagementAnimal;

// Liste ve detay ekranlarında kullanılacak sahte repository

class FakeManagementScreenRepository extends FakeAnimalDetailRepository {
  bool empty = false;
  bool failList = false;

  String? lastSearchQuery;
  String? lastStatus;
  int? lastTypeId;

  @override
  Future<AnimalPageResult> getShelterAnimals({
    required String shelterId,
    String searchQuery = '',
    int? animalTypeId,
    String? status,
    int page = 1,
    int pageSize = 12,
  }) async {
    lastSearchQuery = searchQuery;
    lastStatus = status;
    lastTypeId = animalTypeId;

    if (failList) {
      throw Exception('Hayvanlar yüklenemedi.');
    }

    final items =
        [
          createManagementAnimal(
            'animal-1',
            shelterId: shelterId,
            name: 'Pamuk',
          ),
          createManagementAnimal(
            'animal-2',
            shelterId: shelterId,
            name: 'Luna',
            status: 'under_treatment',
          ),
        ].where((item) {
          if (empty) return false;

          if (animalTypeId != null &&
              item.animal.animalTypeId != animalTypeId) {
            return false;
          }

          if (status != null && item.animal.status != status) {
            return false;
          }

          return item.animal.name.toLowerCase().contains(
            searchQuery.toLowerCase(),
          );
        }).toList();

    return AnimalPageResult(
      items: items,
      totalCount: items.length,
      page: page,
      pageSize: pageSize,
    );
  }
}

void main() {
  late FakeAuthRepository authRepository;
  late FakeProfileRepository profileRepository;
  late FakeManagementShelterRepository shelterRepository;
  late FakeManagementScreenRepository animalRepository;

  late AuthProvider authProvider;

  setUp(() {
    authRepository = FakeAuthRepository();
    profileRepository = FakeProfileRepository();

    shelterRepository = FakeManagementShelterRepository();
    animalRepository = FakeManagementScreenRepository();

    profileRepository.role = const Role(id: 1, name: 'shelter_manager');

    authRepository.createSession();

    authProvider = AuthProvider(authRepository, profileRepository);
  });

  tearDown(() async {
    authProvider.dispose();

    await authRepository.dispose();
  });

  // Yönetici ana ekranını açar.

  Future<void> pumpManager(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 1600);

    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AuthGate(
          authProvider: authProvider,
          animalRepository: animalRepository,
          shelterRepository: shelterRepository,
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  // Metin içeren bileşene dokunur.

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).first;

    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();

    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  // Hayvan yönetimi ekranına geçer.

  Future<void> openManagement(WidgetTester tester) async {
    await pumpManager(tester);

    await tapText(tester, 'Hayvan Yönetimi');

    expect(find.byType(AnimalManagementScreen), findsOneWidget);
  }

  group('Barınak yöneticisi ekranları', () {
    testWidgets(
      'Yönetici ana ekranında barınak ve kapasite bilgileri gösterilir',
      (tester) async {
        await pumpManager(tester);

        expect(find.byType(ShelterManagerHomeScreen), findsOneWidget);

        expect(find.text('Hoş geldin, Ayşe Yılmaz'), findsOneWidget);

        expect(find.text('Barınak Yöneticisi'), findsOneWidget);

        expect(find.text('PatiYuva Barınağı'), findsOneWidget);
        expect(find.text('Gaziantep'), findsOneWidget);

        expect(find.text('100'), findsOneWidget);
        expect(find.text('6'), findsOneWidget);
        expect(find.text('94'), findsOneWidget);

        expect(find.text('Hayvan Yönetimi'), findsOneWidget);
        expect(find.text('Profilim'), findsOneWidget);
        expect(find.text('Çıkış Yap'), findsOneWidget);
      },
    );

    testWidgets('Barınak atanmamış yöneticiye bilgilendirme gösterilir', (
      tester,
    ) async {
      shelterRepository.shelters = [];

      await pumpManager(tester);

      expect(find.text('Henüz bir barınağa atanmadınız.'), findsOneWidget);

      expect(find.text('Hayvan Yönetimi'), findsNothing);

      expect(find.text('Profilim'), findsOneWidget);
      expect(find.text('Çıkış Yap'), findsOneWidget);
    });

    testWidgets('Birden fazla barınakta yöneticinin seçim yapması sağlanır', (
      tester,
    ) async {
      shelterRepository.shelters = [
        createManagementShelter('shelter-1'),
        createManagementShelter(
          'shelter-2',
          name: 'Umut Barınağı',
          capacity: 50,
        ),
      ];

      await pumpManager(tester);

      expect(find.text('Barınak seçiniz'), findsOneWidget);

      expect(find.text('Hayvan Yönetimi'), findsNothing);

      await tester.tap(find.byType(DropdownButtonFormField<String>));

      await tester.pumpAndSettle();

      await tester.tap(find.text('Umut Barınağı').last);
      await tester.pumpAndSettle();

      expect(find.text('50'), findsOneWidget);
      expect(find.text('44'), findsOneWidget);

      expect(find.text('Hayvan Yönetimi'), findsOneWidget);
    });

    testWidgets('Hayvan listesi, kapasite göstergesi ve işlem menüsü açılır', (
      tester,
    ) async {
      await openManagement(tester);

      expect(find.text('6 / 100'), findsOneWidget);
      expect(find.text('94 boş yer'), findsOneWidget);

      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      expect(find.text('2 sonuç'), findsOneWidget);

      expect(find.byType(AnimalManagementCard), findsNWidgets(2));

      expect(find.text('Pamuk'), findsOneWidget);
      expect(find.text('Luna'), findsOneWidget);

      expect(find.text('Hayvan Ekle'), findsOneWidget);

      await tester.tap(find.byTooltip('Hayvan işlemleri').first);

      await tester.pumpAndSettle();

      expect(find.text('Detayları Gör'), findsOneWidget);
      expect(find.text('Düzenle'), findsOneWidget);

      expect(find.text('Fotoğrafları Yönet'), findsOneWidget);

      expect(find.text('Bakım İhtiyaçlarını Düzenle'), findsOneWidget);

      expect(find.text('Sil'), findsOneWidget);
    });

    testWidgets('Dolu barınakta hayvan ekleme butonu pasif olur', (
      tester,
    ) async {
      shelterRepository.occupancy = 100;

      await openManagement(tester);

      expect(find.text('100 / 100'), findsOneWidget);

      expect(find.text('0 boş yer'), findsOneWidget);

      expect(find.text('Barınak kapasitesi dolmuştur.'), findsOneWidget);

      final button = tester.widget<FloatingActionButton>(
        find.byType(FloatingActionButton),
      );

      expect(button.onPressed, isNull);
    });

    testWidgets('Arama ve durum filtreleri uygulanıp temizlenebilir', (
      tester,
    ) async {
      await openManagement(tester);

      final search = find.byType(TextField).first;

      await tester.enterText(search, 'Pamuk');

      await tester.pump(const Duration(milliseconds: 450));

      await tester.pumpAndSettle();

      expect(animalRepository.lastSearchQuery, 'Pamuk');

      expect(find.text('1 sonuç'), findsOneWidget);
      expect(find.text('Luna'), findsNothing);

      await tapText(tester, 'Tedavi Altında');

      expect(animalRepository.lastStatus, 'under_treatment');

      expect(
        find.text('Arama kriterlerine uygun hayvan bulunamadı.'),
        findsOneWidget,
      );

      await tapText(tester, 'Arama ve filtreleri temizle');

      expect(animalRepository.lastSearchQuery, isEmpty);
      expect(animalRepository.lastStatus, isNull);

      expect(find.text('2 sonuç'), findsOneWidget);
    });

    testWidgets('Yönetici hayvan detayını açar ve başvuru butonunu görmez', (
      tester,
    ) async {
      await openManagement(tester);

      await tapText(tester, 'Pamuk');

      expect(find.byType(AnimalDetailScreen), findsOneWidget);

      expect(find.text('Pamuk'), findsOneWidget);

      expect(find.text('Sahiplenme Başvurusu Yap'), findsNothing);

      await tester.tap(find.byTooltip('Geri dön'));
      await tester.pumpAndSettle();

      expect(find.byType(AnimalManagementScreen), findsOneWidget);
    });

    testWidgets('Bağlantı hatasından dönülür, profil ve çıkış çalışır', (
      tester,
    ) async {
      shelterRepository.failShelters = true;

      await pumpManager(tester);

      expect(find.byType(ErrorView), findsOneWidget);

      shelterRepository.failShelters = false;

      await tapText(tester, 'Tekrar Dene');

      expect(find.text('Hayvan Yönetimi'), findsOneWidget);

      await tapText(tester, 'Profilim');

      expect(find.byType(ProfileScreen), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.byType(ShelterManagerHomeScreen), findsOneWidget);

      await tapText(tester, 'Çıkış Yap');

      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });
}
