// P-6.9 - Hayvan ekleme ve düzenleme ekranı testleri

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/screens/animals/animal_form_screen.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/animal_needs_form.dart';
import 'package:patiyuva_mobile/widgets/app_text_field.dart';

import 'animal_form_provider_test.dart' show FakeAnimalFormRepository;

import 'animal_management_provider_test.dart'
    show FakeManagementShelterRepository;

void main() {
  late FakeAnimalFormRepository animalRepository;
  late FakeManagementShelterRepository shelterRepository;

  String? savedAnimalId;

  setUp(() {
    animalRepository = FakeAnimalFormRepository();

    shelterRepository = FakeManagementShelterRepository();

    savedAnimalId = null;
  });

  Future<void> pumpForm(
    WidgetTester tester, {
    String? animalId,
    bool openNeedsSection = false,
  }) async {
    tester.view.devicePixelRatio = 1;

    tester.view.physicalSize = const Size(400, 1600);

    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () async {
                  savedAnimalId = await Navigator.of(context).push<String>(
                    MaterialPageRoute<String>(
                      builder: (context) {
                        return AnimalFormScreen(
                          shelterId: 'shelter-1',
                          animalId: animalId,
                          animalRepository: animalRepository,
                          shelterRepository: shelterRepository,
                          openNeedsSection: openNeedsSection,
                        );
                      },
                    ),
                  );
                },
                child: const Text('Formu Aç'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Formu Aç'));

    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).last;

    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();

    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder nameField() {
    return find.descendant(
      of: find.byType(AppTextField),
      matching: find.byType(TextFormField),
    );
  }

  Finder minutesField() {
    return find.descendant(
      of: find.byType(AnimalNeedsForm),
      matching: find.byType(TextFormField),
    );
  }

  group('Hayvan ekleme ve düzenleme ekranı', () {
    testWidgets('Ekleme formu ve bütün bölümler açılır', (tester) async {
      await pumpForm(tester);

      expect(find.text('Hayvan Ekle'), findsOneWidget);

      expect(find.text('PatiYuva Barınağı'), findsOneWidget);

      expect(find.text('Temel bilgiler'), findsOneWidget);

      expect(find.text('Hayvan açıklaması'), findsOneWidget);

      expect(find.byType(AnimalNeedsForm), findsOneWidget);

      expect(find.text('Fotoğraflar'), findsOneWidget);

      expect(find.text('Hayvanı Kaydet'), findsOneWidget);

      expect(find.text('Yuva Arıyor'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Boş form kaydedilemez', (tester) async {
      await pumpForm(tester);

      await tapText(tester, 'Hayvanı Kaydet');

      expect(animalRepository.createCount, 0);

      expect(find.text('Lütfen hayvan türünü seçiniz.'), findsOneWidget);

      expect(find.text('Lütfen cinsiyet seçiniz.'), findsOneWidget);

      expect(find.text('Günlük bakım süresi boş bırakılamaz.'), findsOneWidget);

      expect(find.byType(AnimalFormScreen), findsOneWidget);
    });

    testWidgets('Yeni hayvan kaydedilir ve önceki ekrana dönülür', (
      tester,
    ) async {
      await pumpForm(tester);

      await tester.enterText(nameField(), 'Boncuk');

      await tester.pumpAndSettle();

      final typeDropdown = find.byType(DropdownButtonFormField<int>).first;

      await tester.tap(typeDropdown);

      await tester.pumpAndSettle();

      await tapText(tester, 'Kedi');

      await tapText(tester, 'Dişi');

      await tester.ensureVisible(minutesField());

      await tester.pumpAndSettle();

      await tester.enterText(minutesField(), '45');

      await tester.pumpAndSettle();

      await tapText(tester, 'Hayvanı Kaydet');

      expect(animalRepository.createCount, 1);

      expect(animalRepository.savedName, 'Boncuk');

      expect(animalRepository.savedMinutes, 45);

      expect(savedAnimalId, 'new-animal-id');

      expect(find.byType(AnimalFormScreen), findsNothing);

      expect(find.text('Formu Aç'), findsOneWidget);
    });

    testWidgets('Mevcut hayvan bilgileri yüklenir ve düzenlenir', (
      tester,
    ) async {
      await pumpForm(tester, animalId: 'animal-1');

      expect(find.text('Hayvan Düzenle'), findsOneWidget);

      expect(find.text('Pamuk'), findsOneWidget);

      expect(find.text('10.05.2024'), findsOneWidget);

      expect(find.textContaining('Yaş:'), findsOneWidget);

      expect(find.text('30'), findsOneWidget);

      await tester.enterText(nameField(), 'Minnoş');

      await tester.pumpAndSettle();

      await tapText(tester, 'Değişiklikleri Kaydet');

      expect(animalRepository.updateCount, 1);

      expect(animalRepository.createCount, 0);

      expect(animalRepository.savedName, 'Minnoş');

      expect(savedAnimalId, 'animal-1');

      expect(find.byType(AnimalFormScreen), findsNothing);
    });

    testWidgets('Kaydedilmemiş değişikliklerde çıkış onayı istenir', (
      tester,
    ) async {
      await pumpForm(tester);

      await tester.enterText(nameField(), 'Karabaş');

      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Geri'));

      await tester.pumpAndSettle();

      expect(find.text('Kaydedilmemiş değişiklikler'), findsOneWidget);

      await tapText(tester, 'Vazgeç');

      expect(find.text('Karabaş'), findsOneWidget);

      expect(find.byType(AnimalFormScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Geri'));

      await tester.pumpAndSettle();

      await tapText(tester, 'Çık');

      expect(find.byType(AnimalFormScreen), findsNothing);

      expect(animalRepository.createCount, 0);

      expect(savedAnimalId, isNull);
    });
  });
}
