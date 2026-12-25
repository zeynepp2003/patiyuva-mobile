// P-6.7 - Hayvan bakım ihtiyaçları widget testleri

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/models/animal_need.dart';
import 'package:patiyuva_mobile/theme/app_colors.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/animal_need_chip.dart';

void main() {
  AnimalNeed createNeeds({
    bool apartmentFriendly = true,
    bool needsGarden = false,
    bool childFriendly = true,
    bool petFriendly = true,
    int requiredDailyMinutes = 30,
    bool requiresExperience = false,
  }) {
    return AnimalNeed(
      id: 'need-1',
      animalId: 'animal-1',
      apartmentFriendly: apartmentFriendly,
      needsGarden: needsGarden,
      childFriendly: childFriendly,
      petFriendly: petFriendly,
      requiredDailyMinutes: requiredDailyMinutes,
      requiresExperience: requiresExperience,
    );
  }

  Future<void> pumpWidgetContent(
    WidgetTester tester,
    Widget child, {
    double width = 400,
    double height = 900,
    double textScale = 1,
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
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> pumpSection(
    WidgetTester tester,
    AnimalNeed? needs, {
    double width = 400,
    double height = 900,
    double textScale = 1,
  }) async {
    await pumpWidgetContent(
      tester,
      AnimalNeedsSection(needs: needs),
      width: width,
      height: height,
      textScale: textScale,
    );
  }

  Future<void> pumpChip(
    WidgetTester tester, {
    String label = 'Apartman yaşamına uygun',
    IconData icon = Icons.apartment_rounded,
  }) async {
    await pumpWidgetContent(tester, AnimalNeedChip(icon: icon, label: label));
  }

  // Tekil bakım etiketi testleri

  group('AnimalNeedChip görünümü', () {
    testWidgets('Bakım etiketi oluşturulur', (tester) async {
      await pumpChip(tester);

      expect(find.byType(AnimalNeedChip), findsOneWidget);
    });

    testWidgets('Etiket metni doğru görüntülenir', (tester) async {
      await pumpChip(tester);

      expect(find.text('Apartman yaşamına uygun'), findsOneWidget);
    });

    testWidgets('Verilen simge doğru görüntülenir', (tester) async {
      await pumpChip(tester, icon: Icons.pets_rounded);

      expect(find.byIcon(Icons.pets_rounded), findsOneWidget);
    });

    testWidgets('Simge boyutu 20 olmalıdır', (tester) async {
      await pumpChip(tester);

      final icon = tester.widget<Icon>(find.byIcon(Icons.apartment_rounded));

      expect(icon.size, 20);
    });

    testWidgets('Simge ana tema rengini kullanır', (tester) async {
      await pumpChip(tester);

      final icon = tester.widget<Icon>(find.byIcon(Icons.apartment_rounded));

      expect(icon.color, AppColors.primary);
    });

    testWidgets('Etiket yazı boyutu 14 olmalıdır', (tester) async {
      await pumpChip(tester);

      final text = tester.widget<Text>(find.text('Apartman yaşamına uygun'));

      expect(text.style?.fontSize, 14);
    });

    testWidgets('Etiket metni doğru rengi kullanır', (tester) async {
      await pumpChip(tester);

      final text = tester.widget<Text>(find.text('Apartman yaşamına uygun'));

      expect(text.style?.color, AppColors.textPrimary);
    });

    testWidgets('Etiket arka planı açık pembedir', (tester) async {
      await pumpChip(tester);

      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(AnimalNeedChip),
              matching: find.byType(Container),
            )
            .first,
      );

      final decoration = container.decoration as BoxDecoration;

      expect(decoration.color, AppColors.lightPink);
    });

    testWidgets('Etiket köşeleri 16 birim yuvarlatılır', (tester) async {
      await pumpChip(tester);

      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(AnimalNeedChip),
              matching: find.byType(Container),
            )
            .first,
      );

      final decoration = container.decoration as BoxDecoration;

      expect(decoration.borderRadius, BorderRadius.circular(16));
    });

    testWidgets('Etiket iç boşlukları doğru uygulanır', (tester) async {
      await pumpChip(tester);

      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(AnimalNeedChip),
              matching: find.byType(Container),
            )
            .first,
      );

      expect(
        container.padding,
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      );
    });

    testWidgets('Uzun etiket metni alt satıra geçebilir', (tester) async {
      const label =
          'Bu hayvanın düzenli ve deneyimli bir kişi '
          'tarafından bakılması gerekmektedir.';

      await pumpChip(tester, label: label);

      final text = tester.widget<Text>(find.text(label));

      expect(text.softWrap, isTrue);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Etiket erişilebilirlik açıklaması içerir', (tester) async {
      await pumpChip(tester);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'Apartman yaşamına uygun',
        ),
        findsOneWidget,
      );
    });
  });

  // Bakım ihtiyaçları bölümünün genel görünümü

  group('AnimalNeedsSection görünümü', () {
    testWidgets('Bakım ihtiyaçları başlığı görüntülenir', (tester) async {
      await pumpSection(tester, createNeeds());

      expect(find.text('Bakım ihtiyaçları'), findsOneWidget);
    });

    testWidgets('Başlık simgesi görüntülenir', (tester) async {
      await pumpSection(tester, createNeeds());

      expect(find.byIcon(Icons.volunteer_activism_rounded), findsOneWidget);
    });

    testWidgets('Altı bakım etiketi oluşturulur', (tester) async {
      await pumpSection(tester, createNeeds());

      expect(find.byType(AnimalNeedChip), findsNWidgets(6));
    });

    testWidgets('Bakım etiketleri Wrap içerisinde gösterilir', (tester) async {
      await pumpSection(tester, createNeeds());

      expect(
        find.descendant(
          of: find.byType(AnimalNeedsSection),
          matching: find.byType(Wrap),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Etiketler arasındaki boşluklar doğrudur', (tester) async {
      await pumpSection(tester, createNeeds());

      final wrap = tester.widget<Wrap>(
        find.descendant(
          of: find.byType(AnimalNeedsSection),
          matching: find.byType(Wrap),
        ),
      );

      expect(wrap.spacing, 10);
      expect(wrap.runSpacing, 10);
    });

    testWidgets('Bakım bilgileri varsa boş veri mesajı gösterilmez', (
      tester,
    ) async {
      await pumpSection(tester, createNeeds());

      expect(
        find.text('Bu dostumuzun bakım ihtiyaçları henüz eklenmemiş.'),
        findsNothing,
      );
    });
  });

  // Apartman ve bahçe ihtiyaçları

  group('Yaşam alanı ihtiyaçları', () {
    testWidgets('Apartmana uygun hayvan doğru gösterilir', (tester) async {
      await pumpSection(tester, createNeeds(apartmentFriendly: true));

      expect(find.text('Apartman yaşamına uygun'), findsOneWidget);

      expect(find.text('Apartman yaşamına uygun değil'), findsNothing);
    });

    testWidgets('Apartmana uygun olmayan hayvan doğru gösterilir', (
      tester,
    ) async {
      await pumpSection(tester, createNeeds(apartmentFriendly: false));

      expect(find.text('Apartman yaşamına uygun değil'), findsOneWidget);

      expect(find.text('Apartman yaşamına uygun'), findsNothing);
    });

    testWidgets('Bahçe ihtiyacı doğru gösterilir', (tester) async {
      await pumpSection(tester, createNeeds(needsGarden: true));

      expect(find.text('Bahçe gerekli'), findsOneWidget);

      expect(find.text('Bahçe gerekmiyor'), findsNothing);
    });

    testWidgets('Bahçe gerekmeyen hayvan doğru gösterilir', (tester) async {
      await pumpSection(tester, createNeeds(needsGarden: false));

      expect(find.text('Bahçe gerekmiyor'), findsOneWidget);
    });

    testWidgets('Apartman simgesi görüntülenir', (tester) async {
      await pumpSection(tester, createNeeds());

      expect(find.byIcon(Icons.apartment_rounded), findsOneWidget);
    });

    testWidgets('Bahçe simgesi görüntülenir', (tester) async {
      await pumpSection(tester, createNeeds());

      expect(find.byIcon(Icons.grass_rounded), findsOneWidget);
    });
  });

  // Sosyal uyumluluk

  group('Sosyal uyumluluk bilgileri', () {
    testWidgets('Çocuklarla uyumlu hayvan doğru gösterilir', (tester) async {
      await pumpSection(tester, createNeeds(childFriendly: true));

      expect(find.text('Çocuklarla uyumlu'), findsOneWidget);
    });

    testWidgets('Çocuklarla uyumsuz hayvan doğru gösterilir', (tester) async {
      await pumpSection(tester, createNeeds(childFriendly: false));

      expect(find.text('Çocuklarla uyumlu değil'), findsOneWidget);

      expect(find.text('Çocuklarla uyumlu'), findsNothing);
    });

    testWidgets('Diğer hayvanlarla uyumluluk gösterilir', (tester) async {
      await pumpSection(tester, createNeeds(petFriendly: true));

      expect(find.text('Diğer hayvanlarla uyumlu'), findsOneWidget);
    });

    testWidgets('Diğer hayvanlarla uyumsuzluk gösterilir', (tester) async {
      await pumpSection(tester, createNeeds(petFriendly: false));

      expect(find.text('Diğer hayvanlarla uyumlu değil'), findsOneWidget);

      expect(find.text('Diğer hayvanlarla uyumlu'), findsNothing);
    });

    testWidgets('Çocuk uyumluluğu simgesi görüntülenir', (tester) async {
      await pumpSection(tester, createNeeds());

      expect(find.byIcon(Icons.child_care_rounded), findsOneWidget);
    });

    testWidgets('Hayvan uyumluluğu simgesi görüntülenir', (tester) async {
      await pumpSection(tester, createNeeds());

      expect(find.byIcon(Icons.pets_rounded), findsOneWidget);
    });
  });

  // Günlük bakım süreleri

  group('Günlük bakım süresi', () {
    for (final minutes in [0, 1, 30, 60, 90, 120, 1440]) {
      testWidgets('$minutes dakikalık bakım süresi doğru gösterilir', (
        tester,
      ) async {
        await pumpSection(tester, createNeeds(requiredDailyMinutes: minutes));

        expect(find.text('Günde $minutes dk bakım'), findsOneWidget);
      });
    }

    testWidgets('Bakım süresi simgesi görüntülenir', (tester) async {
      await pumpSection(tester, createNeeds());

      expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
    });
  });

  // Sahip deneyimi

  group('Deneyimli sahip ihtiyacı', () {
    testWidgets('Deneyim gereksinimi doğru görüntülenir', (tester) async {
      await pumpSection(tester, createNeeds(requiresExperience: true));

      expect(find.text('Deneyimli sahip gerekli'), findsOneWidget);

      expect(find.text('Önceden deneyim gerekmiyor'), findsNothing);
    });

    testWidgets('Deneyim gerekmediği doğru görüntülenir', (tester) async {
      await pumpSection(tester, createNeeds(requiresExperience: false));

      expect(find.text('Önceden deneyim gerekmiyor'), findsOneWidget);
    });

    testWidgets('Deneyim simgesi görüntülenir', (tester) async {
      await pumpSection(tester, createNeeds());

      expect(find.byIcon(Icons.workspace_premium_rounded), findsOneWidget);
    });
  });

  // Eksik bakım bilgileri

  group('Bakım bilgisi bulunmadığında', () {
    testWidgets('Bilgilendirme mesajı gösterilir', (tester) async {
      await pumpSection(tester, null);

      expect(
        find.text('Bu dostumuzun bakım ihtiyaçları henüz eklenmemiş.'),
        findsOneWidget,
      );
    });

    testWidgets('Bakım etiketi oluşturulmaz', (tester) async {
      await pumpSection(tester, null);

      expect(find.byType(AnimalNeedChip), findsNothing);
    });

    testWidgets('Bilgilendirme simgesi görüntülenir', (tester) async {
      await pumpSection(tester, null);

      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
    });

    testWidgets('Bölüm başlığı korunur', (tester) async {
      await pumpSection(tester, null);

      expect(find.text('Bakım ihtiyaçları'), findsOneWidget);
    });

    testWidgets('Eksik bilgiler hata oluşturmaz', (tester) async {
      await pumpSection(tester, null);

      expect(tester.takeException(), isNull);
    });
  });

  // Birleşik bakım senaryoları

  group('Birleşik bakım özellikleri', () {
    testWidgets('Farklı bakım koşulları birlikte gösterilir', (tester) async {
      await pumpSection(
        tester,
        createNeeds(
          apartmentFriendly: false,
          needsGarden: true,
          childFriendly: false,
          petFriendly: true,
          requiredDailyMinutes: 90,
          requiresExperience: true,
        ),
      );

      expect(find.text('Apartman yaşamına uygun değil'), findsOneWidget);

      expect(find.text('Bahçe gerekli'), findsOneWidget);

      expect(find.text('Çocuklarla uyumlu değil'), findsOneWidget);

      expect(find.text('Diğer hayvanlarla uyumlu'), findsOneWidget);

      expect(find.text('Günde 90 dk bakım'), findsOneWidget);

      expect(find.text('Deneyimli sahip gerekli'), findsOneWidget);
    });

    testWidgets('Güncellenen bakım verileri ekrana yansır', (tester) async {
      await pumpSection(tester, createNeeds(requiredDailyMinutes: 30));

      expect(find.text('Günde 30 dk bakım'), findsOneWidget);

      await pumpSection(tester, createNeeds(requiredDailyMinutes: 60));

      expect(find.text('Günde 60 dk bakım'), findsOneWidget);

      expect(find.text('Günde 30 dk bakım'), findsNothing);
    });

    testWidgets('Bakım bilgisi kaldırıldığında görünüm güncellenir', (
      tester,
    ) async {
      await pumpSection(tester, createNeeds());

      await pumpSection(tester, null);

      expect(find.byType(AnimalNeedChip), findsNothing);

      expect(
        find.text('Bu dostumuzun bakım ihtiyaçları henüz eklenmemiş.'),
        findsOneWidget,
      );
    });
  });

  // Responsive görünüm

  group('Bakım etiketleri ekran uyumluluğu', () {
    testWidgets('Dar telefon ekranında taşma oluşmaz', (tester) async {
      await pumpSection(
        tester,
        createNeeds(apartmentFriendly: false, petFriendly: false),
        width: 320,
        height: 640,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet ekranında taşma oluşmaz', (tester) async {
      await pumpSection(tester, createNeeds(), width: 800, height: 1200);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Büyütülmüş yazılarda taşma oluşmaz', (tester) async {
      await pumpSection(tester, createNeeds(), textScale: 1.5);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Dar ekran ve büyük yazı birlikte desteklenir', (tester) async {
      await pumpSection(
        tester,
        createNeeds(
          apartmentFriendly: false,
          childFriendly: false,
          petFriendly: false,
          requiresExperience: true,
        ),
        width: 320,
        height: 640,
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('Boş veri görünümü dar ekrana uyum sağlar', (tester) async {
      await pumpSection(tester, null, width: 320, height: 640, textScale: 1.5);

      expect(tester.takeException(), isNull);
    });
  });
}
