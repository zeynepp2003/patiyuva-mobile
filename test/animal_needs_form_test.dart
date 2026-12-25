// P-6.9 - Hayvan bakım ihtiyaçları formu testleri

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patiyuva_mobile/providers/animal_form_provider.dart';
import 'package:patiyuva_mobile/widgets/animal_needs_form.dart';

import 'animal_form_provider_test.dart' show FakeAnimalFormRepository;

import 'animal_management_provider_test.dart'
    show FakeManagementShelterRepository;

void main() {
  late AnimalFormProvider provider;
  late GlobalKey<FormState> formKey;

  setUp(() {
    formKey = GlobalKey<FormState>();

    provider = AnimalFormProvider(
      FakeAnimalFormRepository(),
      FakeManagementShelterRepository(),
      shelterId: 'shelter-1',
    );
  });

  tearDown(() {
    provider.dispose();
  });

  Future<void> pumpForm(WidgetTester tester) async {
    await provider.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: AnimalNeedsForm(provider: provider),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('Hayvan bakım ihtiyaçları formu', () {
    testWidgets('Bütün bakım alanları görüntülenir', (tester) async {
      await pumpForm(tester);

      expect(find.text('Bakım ihtiyaçları'), findsOneWidget);

      expect(find.byType(SwitchListTile), findsNWidgets(5));

      expect(find.text('Apartman yaşamına uygun'), findsOneWidget);

      expect(find.text('Bahçeye ihtiyaç duyuyor'), findsOneWidget);

      expect(find.text('Çocuklarla uyumlu'), findsOneWidget);

      expect(find.text('Diğer hayvanlarla uyumlu'), findsOneWidget);

      expect(find.text('Deneyimli bir sahibe ihtiyaç duyuyor'), findsOneWidget);

      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('Bakım seçimleri provider üzerinde güncellenir', (
      tester,
    ) async {
      await pumpForm(tester);

      final switches = find.byType(SwitchListTile);

      for (int index = 0; index < 5; index++) {
        await tester.ensureVisible(switches.at(index));
        await tester.pumpAndSettle();

        await tester.tap(switches.at(index));
        await tester.pumpAndSettle();
      }

      expect(provider.apartmentFriendly, isTrue);
      expect(provider.needsGarden, isTrue);
      expect(provider.childFriendly, isTrue);
      expect(provider.petFriendly, isTrue);
      expect(provider.requiresExperience, isTrue);
      expect(provider.hasChanges, isTrue);
    });

    testWidgets('Günlük bakım süresi boş bırakılamaz', (tester) async {
      await pumpForm(tester);

      expect(formKey.currentState!.validate(), isFalse);

      await tester.pumpAndSettle();

      expect(find.text('Günlük bakım süresi boş bırakılamaz.'), findsOneWidget);
    });

    testWidgets('Bakım süresinin sınır değerleri doğrulanır', (tester) async {
      await pumpForm(tester);

      final field = find.byType(TextFormField);

      await tester.ensureVisible(field);
      await tester.pumpAndSettle();

      for (final value in ['0', '30', '1440']) {
        await tester.enterText(field, value);
        await tester.pump();

        expect(formKey.currentState!.validate(), isTrue);
        expect(provider.dailyMinutes, value);
      }

      await tester.enterText(field, '1441');

      expect(formKey.currentState!.validate(), isFalse);

      await tester.pumpAndSettle();

      expect(
        find.text('Bakım süresi 0 ile 1440 dakika arasında olmalıdır.'),
        findsOneWidget,
      );
    });

    testWidgets('Bakım süresine yalnızca rakam girilebilir', (tester) async {
      await pumpForm(tester);

      final field = find.byType(TextFormField);

      await tester.ensureVisible(field);
      await tester.pumpAndSettle();

      await tester.enterText(field, 'abc30dk');
      await tester.pump();

      expect(provider.dailyMinutes, '30');
      expect(formKey.currentState!.validate(), isTrue);
    });
  });
}
