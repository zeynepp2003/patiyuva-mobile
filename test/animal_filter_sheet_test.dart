// P-6.6 - Hayvan filtreleme paneli widget testleri

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/models/animal_type.dart';
import 'package:patiyuva_mobile/providers/animal_provider.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/animal_filter_sheet.dart';
import 'package:patiyuva_mobile/widgets/primary_button.dart';
import 'package:patiyuva_mobile/widgets/secondary_button.dart';

void main() {
  const types = [
    AnimalType(id: 1, name: 'Kedi'),
    AnimalType(id: 2, name: 'Köpek'),
    AnimalType(id: 3, name: 'Kuş'),
    AnimalType(id: 4, name: 'Tavşan'),
    AnimalType(id: 5, name: 'Diğer'),
  ];

  AnimalFilterResult? result;

  setUp(() {
    result = null;
  });

  Future<void> pumpSheet(
    WidgetTester tester, {
    List<int>? selectedTypeIds,
    AnimalCategory category = AnimalCategory.all,
    int? minAge,
    int? maxAge,
    String? gender,
    double width = 400,
    double height = 1100,
    double textScale = 1,
    List<AnimalType> animalTypes = types,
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
          body: Builder(
            builder: (context) {
              return Center(
                child: ElevatedButton(
                  onPressed: () async {
                    result = await showModalBottomSheet<AnimalFilterResult>(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (context) {
                        return AnimalFilterSheet(
                          animalTypes: animalTypes,
                          selectedTypeIds: selectedTypeIds,
                          category: category,
                          minAge: minAge,
                          maxAge: maxAge,
                          gender: gender,
                        );
                      },
                    );
                  },
                  child: const Text('Paneli aç'),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Paneli aç'));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).last;

    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();

    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> enterAge(WidgetTester tester, int index, String value) async {
    final field = find.byType(TextField).at(index);

    await tester.ensureVisible(field);
    await tester.pumpAndSettle();

    await tester.enterText(field, value);
    await tester.pumpAndSettle();
  }

  Future<void> selectType(WidgetTester tester, String name) async {
    final dropdown = find.byType(DropdownButtonFormField<String>);

    await tester.ensureVisible(dropdown);
    await tester.pumpAndSettle();

    await tester.tap(dropdown);
    await tester.pumpAndSettle();

    await tapText(tester, name);
  }

  ChoiceChip genderChip(WidgetTester tester, String label) {
    return tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));
  }

  String ageValue(WidgetTester tester, int index) {
    return tester
        .widget<TextField>(find.byType(TextField).at(index))
        .controller!
        .text;
  }

  // Panelin temel görünümü

  group('Filtre paneli görünümü', () {
    testWidgets('Filtre paneli açılır', (tester) async {
      await pumpSheet(tester);

      expect(find.byType(AnimalFilterSheet), findsOneWidget);

      expect(find.text('Filtrele'), findsOneWidget);
    });

    testWidgets('Hayvan türü başlığı görünür', (tester) async {
      await pumpSheet(tester);

      expect(find.text('Hayvan türü'), findsOneWidget);
    });

    testWidgets('Yaş aralığı başlığı görünür', (tester) async {
      await pumpSheet(tester);

      expect(find.text('Yaş aralığı (yıl)'), findsOneWidget);
    });

    testWidgets('Cinsiyet başlığı görünür', (tester) async {
      await pumpSheet(tester);

      expect(find.text('Cinsiyet'), findsOneWidget);
    });

    testWidgets('İki yaş giriş alanı bulunur', (tester) async {
      await pumpSheet(tester);

      expect(find.byType(TextField), findsNWidgets(2));

      expect(find.text('En az'), findsOneWidget);
      expect(find.text('En fazla'), findsOneWidget);
    });

    testWidgets('Sıfır yaş açıklaması görünür', (tester) async {
      await pumpSheet(tester);

      expect(find.text('0 yaş, 1 yaşından küçükleri kapsar.'), findsOneWidget);
    });

    testWidgets('Üç cinsiyet seçeneği bulunur', (tester) async {
      await pumpSheet(tester);

      expect(find.byType(ChoiceChip), findsNWidgets(3));
    });

    testWidgets('Temizle butonu bulunur', (tester) async {
      await pumpSheet(tester);

      expect(find.byType(SecondaryButton), findsOneWidget);

      expect(find.text('Temizle'), findsOneWidget);
    });

    testWidgets('Uygula butonu bulunur', (tester) async {
      await pumpSheet(tester);

      expect(find.byType(PrimaryButton), findsOneWidget);

      expect(find.text('Uygula'), findsOneWidget);
    });

    testWidgets('Kapatma butonu erişilebilir', (tester) async {
      await pumpSheet(tester);

      expect(find.byTooltip('Filtre panelini kapat'), findsOneWidget);
    });
  });

  // Başlangıç değerleri

  group('Başlangıç filtre değerleri', () {
    testWidgets('Yaş alanları başlangıçta boştur', (tester) async {
      await pumpSheet(tester);

      expect(ageValue(tester, 0), isEmpty);
      expect(ageValue(tester, 1), isEmpty);
    });

    testWidgets('Varsayılan cinsiyet Tümü olur', (tester) async {
      await pumpSheet(tester);

      expect(genderChip(tester, 'Tümü').selected, isTrue);
      expect(genderChip(tester, 'Dişi').selected, isFalse);
      expect(genderChip(tester, 'Erkek').selected, isFalse);
    });

    testWidgets('Mevcut minimum yaş yüklenir', (tester) async {
      await pumpSheet(tester, minAge: 2);

      expect(ageValue(tester, 0), '2');
    });

    testWidgets('Mevcut maksimum yaş yüklenir', (tester) async {
      await pumpSheet(tester, maxAge: 8);

      expect(ageValue(tester, 1), '8');
    });

    testWidgets('Mevcut dişi seçimi yüklenir', (tester) async {
      await pumpSheet(tester, gender: 'female');

      expect(genderChip(tester, 'Dişi').selected, isTrue);
    });

    testWidgets('Mevcut erkek seçimi yüklenir', (tester) async {
      await pumpSheet(tester, gender: 'male');

      expect(genderChip(tester, 'Erkek').selected, isTrue);
    });

    testWidgets('Mevcut kedi filtresi korunur', (tester) async {
      await pumpSheet(
        tester,
        selectedTypeIds: [1],
        category: AnimalCategory.cat,
      );

      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, [1]);
      expect(result!.category, AnimalCategory.cat);
    });

    testWidgets('Mevcut köpek filtresi korunur', (tester) async {
      await pumpSheet(
        tester,
        selectedTypeIds: [2],
        category: AnimalCategory.dog,
      );

      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, [2]);
      expect(result!.category, AnimalCategory.dog);
    });

    testWidgets('Mevcut birleşik filtreler korunur', (tester) async {
      await pumpSheet(
        tester,
        selectedTypeIds: [1],
        category: AnimalCategory.cat,
        minAge: 1,
        maxAge: 4,
        gender: 'female',
      );

      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, [1]);
      expect(result!.minAge, 1);
      expect(result!.maxAge, 4);
      expect(result!.gender, 'female');
    });
  });

  // Hayvan türü seçimleri

  group('Hayvan türü filtreleri', () {
    testWidgets('Tümü seçimi tür kısıtlaması oluşturmaz', (tester) async {
      await pumpSheet(tester);

      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, isNull);
      expect(result!.category, AnimalCategory.all);
    });

    testWidgets('Kedi seçimi doğru kimliği döndürür', (tester) async {
      await pumpSheet(tester);

      await selectType(tester, 'Kedi');
      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, [1]);
      expect(result!.category, AnimalCategory.cat);
    });

    testWidgets('Köpek seçimi doğru kimliği döndürür', (tester) async {
      await pumpSheet(tester);

      await selectType(tester, 'Köpek');
      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, [2]);
      expect(result!.category, AnimalCategory.dog);
    });

    testWidgets('Kuş seçimi gerçek tür kimliğini korur', (tester) async {
      await pumpSheet(tester);

      await selectType(tester, 'Kuş');
      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, [3]);
    });

    testWidgets('Tavşan seçimi gerçek tür kimliğini korur', (tester) async {
      await pumpSheet(tester);

      await selectType(tester, 'Tavşan');
      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, [4]);
    });

    testWidgets('Diğer türlerin tümü kategori olarak uygulanır', (
      tester,
    ) async {
      await pumpSheet(tester);

      await selectType(tester, 'Diğer türlerin tümü');
      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, [3, 4, 5]);
      expect(result!.category, AnimalCategory.other);
    });

    testWidgets('Veritabanındaki Diğer türü ayrı seçilebilir', (tester) async {
      await pumpSheet(tester);

      await selectType(tester, 'Diğer');
      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, [5]);
    });

    testWidgets('Tür kimlikleri sabit kabul edilmez', (tester) async {
      await pumpSheet(
        tester,
        animalTypes: const [
          AnimalType(id: 42, name: 'Kedi'),
          AnimalType(id: 87, name: 'Köpek'),
        ],
      );

      await selectType(tester, 'Kedi');
      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, [42]);
    });

    testWidgets('Boş tür listesi hata oluşturmaz', (tester) async {
      await pumpSheet(tester, animalTypes: const []);

      expect(tester.takeException(), isNull);

      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, isNull);
    });
  });

  // Yaş doğrulamaları

  group('Yaş aralığı filtreleri', () {
    testWidgets('İki yaş alanı da boş bırakılabilir', (tester) async {
      await pumpSheet(tester);

      await tapText(tester, 'Uygula');

      expect(result!.minAge, isNull);
      expect(result!.maxAge, isNull);
    });

    testWidgets('Yalnızca minimum yaş uygulanabilir', (tester) async {
      await pumpSheet(tester);

      await enterAge(tester, 0, '2');
      await tapText(tester, 'Uygula');

      expect(result!.minAge, 2);
      expect(result!.maxAge, isNull);
    });

    testWidgets('Yalnızca maksimum yaş uygulanabilir', (tester) async {
      await pumpSheet(tester);

      await enterAge(tester, 1, '5');
      await tapText(tester, 'Uygula');

      expect(result!.minAge, isNull);
      expect(result!.maxAge, 5);
    });

    testWidgets('Geçerli yaş aralığı uygulanır', (tester) async {
      await pumpSheet(tester);

      await enterAge(tester, 0, '1');
      await enterAge(tester, 1, '4');

      await tapText(tester, 'Uygula');

      expect(result!.minAge, 1);
      expect(result!.maxAge, 4);
    });

    testWidgets('Eşit minimum ve maksimum yaş kabul edilir', (tester) async {
      await pumpSheet(tester);

      await enterAge(tester, 0, '3');
      await enterAge(tester, 1, '3');

      await tapText(tester, 'Uygula');

      expect(result!.minAge, 3);
      expect(result!.maxAge, 3);
    });

    testWidgets('Sıfır yaş aralığı kabul edilir', (tester) async {
      await pumpSheet(tester);

      await enterAge(tester, 0, '0');
      await enterAge(tester, 1, '0');

      await tapText(tester, 'Uygula');

      expect(result!.minAge, 0);
      expect(result!.maxAge, 0);
    });

    testWidgets('Geçersiz yaş aralığında hata gösterilir', (tester) async {
      await pumpSheet(tester);

      await enterAge(tester, 0, '5');
      await enterAge(tester, 1, '2');

      await tapText(tester, 'Uygula');

      expect(
        find.text('Minimum yaş maksimum yaştan büyük olamaz.'),
        findsOneWidget,
      );

      expect(find.byType(AnimalFilterSheet), findsOneWidget);

      expect(result, isNull);
    });

    testWidgets('Yaş düzeltilince hata temizlenir', (tester) async {
      await pumpSheet(tester);

      await enterAge(tester, 0, '5');
      await enterAge(tester, 1, '2');

      await tapText(tester, 'Uygula');

      await enterAge(tester, 0, '1');

      expect(
        find.text('Minimum yaş maksimum yaştan büyük olamaz.'),
        findsNothing,
      );
    });

    testWidgets('Yaş alanına harf girilemez', (tester) async {
      await pumpSheet(tester);

      await enterAge(tester, 0, 'abc');

      expect(ageValue(tester, 0), isEmpty);
    });
  });

  // Cinsiyet işlemleri

  group('Cinsiyet filtreleri', () {
    testWidgets('Dişi seçimi uygulanır', (tester) async {
      await pumpSheet(tester);

      await tapText(tester, 'Dişi');
      await tapText(tester, 'Uygula');

      expect(result!.gender, 'female');
    });

    testWidgets('Erkek seçimi uygulanır', (tester) async {
      await pumpSheet(tester);

      await tapText(tester, 'Erkek');
      await tapText(tester, 'Uygula');

      expect(result!.gender, 'male');
    });

    testWidgets('Aynı anda tek cinsiyet seçilebilir', (tester) async {
      await pumpSheet(tester);

      await tapText(tester, 'Dişi');
      await tapText(tester, 'Erkek');

      expect(genderChip(tester, 'Dişi').selected, isFalse);
      expect(genderChip(tester, 'Erkek').selected, isTrue);
      expect(genderChip(tester, 'Tümü').selected, isFalse);
    });

    testWidgets('Tümü seçilince cinsiyet filtresi kaldırılır', (tester) async {
      await pumpSheet(tester, gender: 'female');

      await tester.tap(find.widgetWithText(ChoiceChip, 'Tümü'));

      await tester.pumpAndSettle();

      await tapText(tester, 'Uygula');

      expect(result!.gender, isNull);
    });
  });

  // Temizleme ve iptal işlemleri

  group('Filtre temizleme ve iptal işlemleri', () {
    testWidgets('Temizle yaş alanlarını sıfırlar', (tester) async {
      await pumpSheet(tester, minAge: 2, maxAge: 6);

      await tapText(tester, 'Temizle');

      expect(ageValue(tester, 0), isEmpty);
      expect(ageValue(tester, 1), isEmpty);
    });

    testWidgets('Temizle cinsiyeti sıfırlar', (tester) async {
      await pumpSheet(tester, gender: 'female');

      await tapText(tester, 'Temizle');

      expect(genderChip(tester, 'Tümü').selected, isTrue);
    });

    testWidgets('Temizle paneli kapatmaz', (tester) async {
      await pumpSheet(tester, minAge: 3);

      await tapText(tester, 'Temizle');

      expect(find.byType(AnimalFilterSheet), findsOneWidget);

      expect(result, isNull);
    });

    testWidgets('Temizle doğrulama hatasını kaldırır', (tester) async {
      await pumpSheet(tester);

      await enterAge(tester, 0, '9');
      await enterAge(tester, 1, '2');

      await tapText(tester, 'Uygula');
      await tapText(tester, 'Temizle');

      expect(
        find.text('Minimum yaş maksimum yaştan büyük olamaz.'),
        findsNothing,
      );
    });

    testWidgets('Temizle ve Uygula bütün filtreleri kaldırır', (tester) async {
      await pumpSheet(
        tester,
        selectedTypeIds: [1],
        category: AnimalCategory.cat,
        minAge: 2,
        maxAge: 6,
        gender: 'female',
      );

      await tapText(tester, 'Temizle');
      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, isNull);
      expect(result!.category, AnimalCategory.all);
      expect(result!.minAge, isNull);
      expect(result!.maxAge, isNull);
      expect(result!.gender, isNull);
    });

    testWidgets('Kapatma simgesi değişiklikleri iptal eder', (tester) async {
      await pumpSheet(tester);

      await tapText(tester, 'Dişi');

      await tester.tap(find.byTooltip('Filtre panelini kapat'));

      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(find.byType(AnimalFilterSheet), findsNothing);
    });

    testWidgets('Geri tuşu değişiklikleri iptal eder', (tester) async {
      await pumpSheet(tester);

      await tapText(tester, 'Erkek');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(find.byType(AnimalFilterSheet), findsNothing);
    });

    testWidgets('Panel dışına dokunmak işlemi iptal eder', (tester) async {
      await pumpSheet(tester);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(find.byType(AnimalFilterSheet), findsNothing);
    });

    testWidgets('Uygula öncesinde sonuç döndürülmez', (tester) async {
      await pumpSheet(tester);

      await selectType(tester, 'Kedi');
      await enterAge(tester, 0, '2');
      await tapText(tester, 'Dişi');

      expect(result, isNull);

      expect(find.byType(AnimalFilterSheet), findsOneWidget);
    });

    testWidgets('Birleşik filtreler doğru sonuç döndürür', (tester) async {
      await pumpSheet(tester);

      await selectType(tester, 'Köpek');

      await enterAge(tester, 0, '1');
      await enterAge(tester, 1, '5');

      await tapText(tester, 'Erkek');
      await tapText(tester, 'Uygula');

      expect(result!.animalTypeIds, [2]);
      expect(result!.category, AnimalCategory.dog);
      expect(result!.minAge, 1);
      expect(result!.maxAge, 5);
      expect(result!.gender, 'male');
    });
  });

  // Ekran uyumluluğu

  group('Filtre paneli ekran uyumluluğu', () {
    testWidgets('Dar ekranda taşma oluşmaz', (tester) async {
      await pumpSheet(tester, width: 320, height: 640);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet ekranında taşma oluşmaz', (tester) async {
      await pumpSheet(tester, width: 800, height: 1200);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Büyütülmüş yazılarda taşma oluşmaz', (tester) async {
      await pumpSheet(tester, width: 400, height: 1000, textScale: 1.5);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Küçük ekranda Uygula butonuna erişilebilir', (tester) async {
      await pumpSheet(tester, width: 320, height: 600);

      await tapText(tester, 'Uygula');

      expect(result, isNotNull);
    });

    testWidgets('Klavye açıkken taşma oluşmaz', (tester) async {
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);

      addTearDown(tester.view.resetViewInsets);

      await pumpSheet(tester, width: 360, height: 700);

      expect(tester.takeException(), isNull);
    });
  });
}
