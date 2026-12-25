// P-6.10 - Hayvan fotoğrafları ekranı testleri

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/models/animal_photo.dart';
import 'package:patiyuva_mobile/screens/animals/animal_photos_screen.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/empty_view.dart';
import 'package:patiyuva_mobile/widgets/error_view.dart';

import 'animal_photo_provider_test.dart' show FakeAnimalPhotoRepository;

class FakePhotoScreenRepository extends FakeAnimalPhotoRepository {
  @override
  Future<Map<String, String>> getPhotoUrls(Iterable<String> photoPaths) async {
    return {for (final path in photoPaths) path: ''};
  }
}

void main() {
  late FakePhotoScreenRepository repository;

  const firstPhoto = AnimalPhoto(
    id: 'photo-1',
    animalId: 'animal-1',
    photoPath: 'shelter-1/animal-1/photo-1.png',
    isPrimary: true,
  );

  const secondPhoto = AnimalPhoto(
    id: 'photo-2',
    animalId: 'animal-1',
    photoPath: 'shelter-1/animal-1/photo-2.png',
    isPrimary: false,
  );

  setUp(() {
    repository = FakePhotoScreenRepository();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;

    tester.view.physicalSize = const Size(400, 1200);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AnimalPhotosScreen(
          animalId: 'animal-1',
          animalName: 'Pamuk',
          shelterId: 'shelter-1',
          repository: repository,
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> openMenu(WidgetTester tester, int index) async {
    final menu = find.byTooltip('Fotoğraf işlemleri').at(index);

    await tester.ensureVisible(menu);

    await tester.pumpAndSettle();

    await tester.tap(menu);

    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).last;

    await tester.ensureVisible(finder);

    await tester.pumpAndSettle();

    await tester.tap(finder);

    await tester.pumpAndSettle();
  }

  group('Hayvan fotoğrafları ekranı', () {
    testWidgets('Fotoğraf bulunmadığında boş ekran gösterilir', (tester) async {
      await pumpScreen(tester);

      expect(find.text('Hayvan Fotoğrafları'), findsOneWidget);

      expect(find.text('Pamuk'), findsOneWidget);

      expect(find.text('0 fotoğraf'), findsOneWidget);

      expect(find.text('Fotoğraf Yükle'), findsOneWidget);

      expect(find.byType(EmptyView), findsOneWidget);
    });

    testWidgets('Fotoğraflar ve ana fotoğraf etiketi gösterilir', (
      tester,
    ) async {
      repository.photos = [firstPhoto, secondPhoto];

      await pumpScreen(tester);

      expect(find.text('2 fotoğraf'), findsOneWidget);

      expect(find.text('Ana Fotoğraf'), findsOneWidget);

      expect(find.byTooltip('Fotoğraf işlemleri'), findsNWidgets(2));

      expect(find.byType(SliverGrid), findsOneWidget);

      expect(find.byType(EmptyView), findsNothing);

      expect(tester.takeException(), isNull);
    });

    testWidgets('İşlem menüsünden ana fotoğraf değiştirilebilir', (
      tester,
    ) async {
      repository.photos = [firstPhoto, secondPhoto];

      await pumpScreen(tester);

      await openMenu(tester, 1);

      expect(find.text('Fotoğrafı Görüntüle'), findsOneWidget);

      expect(find.text('Ana Fotoğraf Yap'), findsOneWidget);

      expect(find.text('Fotoğrafı Sil'), findsOneWidget);

      await tapText(tester, 'Ana Fotoğraf Yap');

      expect(repository.primaryCount, 1);

      expect(repository.photos[1].isPrimary, isTrue);

      expect(repository.photos[0].isPrimary, isFalse);

      expect(find.text('Ana Fotoğraf'), findsOneWidget);
    });

    testWidgets('Fotoğraf silme işlemi iptal edilebilir', (tester) async {
      repository.photos = [firstPhoto];

      await pumpScreen(tester);

      await openMenu(tester, 0);

      await tapText(tester, 'Fotoğrafı Sil');

      expect(
        find.text('Bu fotoğrafı silmek istediğinize emin misiniz?'),
        findsOneWidget,
      );

      await tapText(tester, 'Vazgeç');

      expect(repository.deleteCount, 0);

      expect(repository.photos, hasLength(1));

      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('Son fotoğraf silindiğinde boş ekran gösterilir', (
      tester,
    ) async {
      repository.photos = [firstPhoto];

      await pumpScreen(tester);

      await openMenu(tester, 0);

      await tapText(tester, 'Fotoğrafı Sil');

      await tapText(tester, 'Sil');

      expect(repository.deleteCount, 1);

      expect(repository.photos, isEmpty);

      expect(find.text('0 fotoğraf'), findsOneWidget);

      expect(find.byType(EmptyView), findsOneWidget);

      expect(find.text('Ana Fotoğraf'), findsNothing);
    });

    testWidgets('Bağlantı hatasından sonra tekrar denenebilir', (tester) async {
      repository.failLoad = true;

      await pumpScreen(tester);

      expect(find.byType(ErrorView), findsOneWidget);

      repository.failLoad = false;
      repository.photos = [firstPhoto];

      await tapText(tester, 'Tekrar Dene');

      expect(find.byType(ErrorView), findsNothing);

      expect(find.text('1 fotoğraf'), findsOneWidget);

      expect(find.text('Ana Fotoğraf'), findsOneWidget);
    });
  });
}
