// P-6.7 - Hayvan detay ekranı widget testleri

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/screens/animals/animal_detail_screen.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/utils/animal_age_helper.dart';
import 'package:patiyuva_mobile/widgets/animal_need_chip.dart';
import 'package:patiyuva_mobile/widgets/animal_photo_gallery.dart';
import 'package:patiyuva_mobile/widgets/error_view.dart';
import 'package:patiyuva_mobile/widgets/loading_view.dart';
import 'package:patiyuva_mobile/widgets/primary_button.dart';

import 'animal_detail_provider_test.dart'
    show FakeAnimalDetailRepository, createDetailAnimal;

void main() {
  late FakeAnimalDetailRepository repository;

  setUp(() {
    repository = FakeAnimalDetailRepository();
  });

  // Test ekranını hazırlar.

  Future<void> pumpDetail(
    WidgetTester tester, {
    double width = 400,
    double height = 1600,
    double textScale = 1,
    bool settle = true,
    ValueChanged<String>? onFavoriteTap,
    ValueChanged<String>? onCompatibility,
    ValueChanged<String>? onApplication,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);

    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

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
        home: AnimalDetailScreen(
          animalId: 'animal-1',
          repository: repository,
          onFavoriteTap: onFavoriteTap,
          onCompatibility: onCompatibility,
          onApplication: onApplication,
        ),
      ),
    );

    if (settle) {
      await tester.pumpAndSettle();
    }
  }

  // Kaydırma gerektiren butonlara erişir.

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text);

    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();

    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('Hayvan detay ekranı', () {
    testWidgets('Veriler yüklenirken yüklenme göstergesi görüntülenir', (
      tester,
    ) async {
      final gate = Completer<void>();

      repository.detailGate = gate;

      await pumpDetail(tester, settle: false);

      await tester.pump();

      expect(find.byType(LoadingView), findsOneWidget);

      gate.complete();

      await tester.pumpAndSettle();

      expect(find.byType(LoadingView), findsNothing);
      expect(find.text('Pamuk'), findsOneWidget);
    });

    testWidgets('Hayvanın temel bilgileri ve açıklaması görüntülenir', (
      tester,
    ) async {
      await pumpDetail(tester);

      final age = AnimalAgeHelper.formatAge(repository.animal!.birthDate);

      expect(repository.lastAnimalId, 'animal-1');

      expect(find.text('Pamuk'), findsOneWidget);
      expect(find.text('Yuva arıyor'), findsOneWidget);

      expect(find.text('Kedi · Tekir · $age · Dişi'), findsOneWidget);

      expect(find.text('Hakkında'), findsOneWidget);

      expect(find.text('Oyuncu ve sevecen bir dost.'), findsOneWidget);

      expect(find.byType(AnimalPhotoGallery), findsOneWidget);

      expect(find.byType(AnimalNeedsSection), findsOneWidget);

      expect(find.text('Bakım ihtiyaçları'), findsOneWidget);
    });

    testWidgets('Hayvan kaydı bulunamadığında uygun mesaj gösterilir', (
      tester,
    ) async {
      repository.animal = null;

      await pumpDetail(tester);

      expect(find.byType(ErrorView), findsOneWidget);

      expect(find.text('Hayvan kaydına ulaşılamadı.'), findsOneWidget);

      expect(find.text('Tekrar Dene'), findsOneWidget);

      expect(find.byType(AnimalPhotoGallery), findsNothing);
    });

    testWidgets('Yükleme hatasından sonra tekrar denenebilir', (tester) async {
      repository.failAnimal = true;

      await pumpDetail(tester);

      expect(find.byType(ErrorView), findsOneWidget);
      expect(repository.animalCallCount, 1);

      repository.failAnimal = false;

      await tapText(tester, 'Tekrar Dene');

      expect(repository.animalCallCount, 2);
      expect(find.byType(ErrorView), findsNothing);
      expect(find.text('Pamuk'), findsOneWidget);
    });

    testWidgets('Eksik ırk, fotoğraf, bakım ve barınak bilgileri yönetilir', (
      tester,
    ) async {
      repository.animal = createDetailAnimal(breedId: null);

      repository.photos = [];
      repository.needs = null;
      repository.shelter = null;

      await pumpDetail(tester);

      expect(find.text('Pamuk'), findsOneWidget);

      expect(find.textContaining('Tekir'), findsNothing);

      expect(find.byType(AnimalPhotoGallery), findsOneWidget);

      expect(
        find.text('Bu dostumuzun bakım ihtiyaçları henüz eklenmemiş.'),
        findsOneWidget,
      );

      expect(find.text('Barınak bilgilerine ulaşılamadı.'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Barınak kartı açılıp kapatılabilir', (tester) async {
      await pumpDetail(tester);

      expect(find.text('Barınak bilgileri'), findsOneWidget);

      expect(find.text('PatiYuva Barınağı'), findsOneWidget);

      expect(find.text('Gaziantep'), findsOneWidget);

      expect(find.text('Şahinbey'), findsNothing);
      expect(find.text('05551234567'), findsNothing);

      await tapText(tester, 'PatiYuva Barınağı');

      expect(find.text('Şahinbey'), findsOneWidget);
      expect(find.text('05551234567'), findsOneWidget);

      await tapText(tester, 'PatiYuva Barınağı');

      expect(find.text('Şahinbey'), findsNothing);
      expect(find.text('05551234567'), findsNothing);
    });

    testWidgets('Favori, uyumluluk ve başvuru işlemleri doğru kimliği iletir', (
      tester,
    ) async {
      String? favoriteId;
      String? compatibilityId;
      String? applicationId;

      await pumpDetail(
        tester,
        onFavoriteTap: (id) => favoriteId = id,
        onCompatibility: (id) => compatibilityId = id,
        onApplication: (id) => applicationId = id,
      );

      await tester.tap(find.byTooltip('Favorilere ekle'));
      await tester.pumpAndSettle();

      expect(favoriteId, 'animal-1');
      expect(compatibilityId, isNull);
      expect(applicationId, isNull);

      await tapText(tester, 'Uyumluluğu Kontrol Et');

      expect(compatibilityId, 'animal-1');
      expect(applicationId, isNull);

      await tapText(tester, 'Sahiplenme Başvurusu Yap');

      expect(applicationId, 'animal-1');
    });

    testWidgets('Sahiplendirilen hayvan için başvuru yapılamaz', (
      tester,
    ) async {
      repository.animal = createDetailAnimal(status: 'adopted');

      await pumpDetail(tester);

      expect(find.text('Sahiplendirildi'), findsOneWidget);

      expect(find.text('Bu dostumuz yeni yuvasına kavuştu.'), findsOneWidget);

      final button = tester.widget<PrimaryButton>(
        find.widgetWithText(PrimaryButton, 'Sahiplenme Başvurusu Yap'),
      );

      expect(button.onPressed, isNull);
    });

    testWidgets(
      'Tedavi altındaki hayvana başvuru ve favori işlemi engellenir',
      (tester) async {
        repository.animal = createDetailAnimal(status: 'under_treatment');

        String? favoriteId;

        await pumpDetail(tester, onFavoriteTap: (id) => favoriteId = id);

        expect(find.text('Tedavi altında'), findsOneWidget);

        expect(
          find.text(
            'Bu dostumuz tedavi altında olduğu için '
            'şu anda başvuru kabul edilmiyor.',
          ),
          findsOneWidget,
        );

        final button = tester.widget<PrimaryButton>(
          find.widgetWithText(PrimaryButton, 'Sahiplenme Başvurusu Yap'),
        );

        expect(button.onPressed, isNull);

        await tester.tap(find.byTooltip('Favorilere ekle'));
        await tester.pump();

        expect(favoriteId, isNull);

        expect(
          find.text('Bu hayvan şu anda favorilere eklenemiyor.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('Yenileme işlemi güncel hayvan bilgilerini getirir', (
      tester,
    ) async {
      await pumpDetail(tester);

      expect(find.text('Pamuk'), findsOneWidget);

      repository.animal = createDetailAnimal(name: 'Boncuk');

      final refresh = tester.state<RefreshIndicatorState>(
        find.byType(RefreshIndicator),
      );

      final refreshFuture = refresh.show();

      await tester.pumpAndSettle();

      await refreshFuture;

      expect(repository.animalCallCount, 2);
      expect(find.text('Boncuk'), findsOneWidget);
      expect(find.text('Pamuk'), findsNothing);
    });

    testWidgets('Geri dön butonu önceki ekranı açar', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) {
                            return AnimalDetailScreen(
                              animalId: 'animal-1',
                              repository: repository,
                            );
                          },
                        ),
                      );
                    },
                    child: const Text('Detayı aç'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Detayı aç'));
      await tester.pumpAndSettle();

      expect(find.byType(AnimalDetailScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Geri dön'));
      await tester.pumpAndSettle();

      expect(find.byType(AnimalDetailScreen), findsNothing);
      expect(find.text('Detayı aç'), findsOneWidget);
    });

    testWidgets('Dar ekranda ve büyük yazılarda içerik erişilebilir kalır', (
      tester,
    ) async {
      repository.animal = createDetailAnimal(name: 'Pamuk Şeker Minik Prenses');

      await pumpDetail(tester, width: 320, height: 800, textScale: 1.5);

      expect(find.text('Pamuk Şeker Minik Prenses'), findsOneWidget);

      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Sahiplenme Başvurusu Yap'));

      await tester.pumpAndSettle();

      expect(
        find.text('Sahiplenme Başvurusu Yap').hitTestable(),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
    });
  });
}
