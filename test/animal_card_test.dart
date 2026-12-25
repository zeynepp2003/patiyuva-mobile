// P-6.4 - Ortak hayvan kartı widget testleri

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/models/animal.dart';
import 'package:patiyuva_mobile/models/animal_card_data.dart';
import 'package:patiyuva_mobile/theme/app_colors.dart';
import 'package:patiyuva_mobile/utils/animal_age_helper.dart';
import 'package:patiyuva_mobile/widgets/animal_card.dart';

class _FakeHttpClient extends Fake implements HttpClient {
  final int statusCode;

  _FakeHttpClient(this.statusCode);

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    return _FakeHttpRequest(statusCode);
  }
}

class _FakeHttpRequest extends Fake implements HttpClientRequest {
  final int statusCode;

  _FakeHttpRequest(this.statusCode);

  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  Future<HttpClientResponse> close() async {
    return _FakeHttpResponse(statusCode);
  }
}

class _FakeHttpHeaders extends Fake implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _FakeHttpResponse extends Stream<List<int>>
    implements HttpClientResponse {
  @override
  final int statusCode;

  _FakeHttpResponse(this.statusCode);

  static final List<int> imageBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk'
    '+A8AAQUBAScY42YAAAAASUVORK5CYII=',
  );

  @override
  int get contentLength => imageBytes.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(imageBytes).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

AnimalCardData createCardData({
  String name = 'Pamuk',
  String gender = 'female',
  String typeName = 'Kedi',
  String city = 'Gaziantep',
  String status = 'available',
  DateTime? birthDate,
  String? primaryPhotoPath,
}) {
  return AnimalCardData(
    animal: Animal(
      id: 'animal-1',
      shelterId: 'shelter-1',
      animalTypeId: 1,
      name: name,
      gender: gender,
      status: status,
      birthDate: birthDate,
      createdAt: DateTime(2026, 1, 1),
    ),
    typeName: typeName,
    shelterCity: city,
    primaryPhotoPath: primaryPhotoPath,
  );
}

Future<void> pumpAnimalCard(
  WidgetTester tester, {
  AnimalCardData? data,
  String? imageUrl,
  bool isFavorite = false,
  bool isFavoriteLoading = false,
  VoidCallback? onTap,
  VoidCallback? onFavoriteTap,
  double width = 220,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: width,
                child: AnimalCard(
                  data: data ?? createCardData(),
                  imageUrl: imageUrl,
                  isFavorite: isFavorite,
                  isFavoriteLoading: isFavoriteLoading,
                  onTap: onTap ?? () {},
                  onFavoriteTap: onFavoriteTap,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('AnimalCard - Hayvan bilgileri', () {
    testWidgets('Hayvan adı görüntülenir', (tester) async {
      await pumpAnimalCard(tester);

      expect(find.text('Pamuk'), findsOneWidget);
    });

    testWidgets('Hayvan türü görüntülenir', (tester) async {
      await pumpAnimalCard(tester);

      expect(find.textContaining('Kedi'), findsOneWidget);
    });

    testWidgets('Barınak şehri görüntülenir', (tester) async {
      await pumpAnimalCard(tester);

      expect(find.text('Gaziantep'), findsOneWidget);
    });

    testWidgets('Konum simgesi görüntülenir', (tester) async {
      await pumpAnimalCard(tester);

      expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
    });

    testWidgets('Farklı hayvan bilgileri gösterilir', (tester) async {
      await pumpAnimalCard(
        tester,
        data: createCardData(
          name: 'Karabaş',
          typeName: 'Köpek',
          city: 'Malatya',
          gender: 'male',
        ),
      );

      expect(find.text('Karabaş'), findsOneWidget);
      expect(find.textContaining('Köpek'), findsOneWidget);
      expect(find.text('Malatya'), findsOneWidget);
      expect(find.text('Pamuk'), findsNothing);
    });

    testWidgets('Hayvan adı doğru yazı stilini kullanır', (tester) async {
      await pumpAnimalCard(tester);

      final text = tester.widget<Text>(find.text('Pamuk'));

      expect(text.style?.fontSize, 18);
      expect(text.style?.fontWeight, FontWeight.w600);
      expect(text.style?.color, AppColors.textPrimary);
    });

    testWidgets('Şehir doğru yazı stilini kullanır', (tester) async {
      await pumpAnimalCard(tester);

      final text = tester.widget<Text>(find.text('Gaziantep'));

      expect(text.style?.fontSize, 13);
      expect(text.style?.color, AppColors.textSecondary);
    });
  });

  group('AnimalCard - Yaş bilgileri', () {
    testWidgets('Doğum tarihi bilinmeyen hayvan gösterilir', (tester) async {
      await pumpAnimalCard(tester);

      expect(find.textContaining('Yaşı bilinmiyor'), findsOneWidget);
    });

    testWidgets('Yaş AnimalAgeHelper ile uyumlu gösterilir', (tester) async {
      final birthDate = DateTime(2022, 5, 10);

      await pumpAnimalCard(tester, data: createCardData(birthDate: birthDate));

      final age = AnimalAgeHelper.formatAge(birthDate);

      expect(find.text('Kedi · $age'), findsOneWidget);
    });

    testWidgets('Yavru hayvanın yaşı gösterilir', (tester) async {
      final birthDate = DateTime.now().subtract(const Duration(days: 10));

      await pumpAnimalCard(tester, data: createCardData(birthDate: birthDate));

      expect(find.textContaining('1 aydan küçük'), findsOneWidget);
    });

    testWidgets('Aylık yaş bilgisi gösterilir', (tester) async {
      final birthDate = DateTime.now().subtract(const Duration(days: 150));

      await pumpAnimalCard(tester, data: createCardData(birthDate: birthDate));

      expect(find.textContaining('aylık'), findsOneWidget);
    });

    testWidgets('Gelecekteki doğum tarihi güvenli gösterilir', (tester) async {
      final birthDate = DateTime.now().add(const Duration(days: 30));

      await pumpAnimalCard(tester, data: createCardData(birthDate: birthDate));

      expect(find.textContaining('Yaşı bilinmiyor'), findsOneWidget);
    });

    testWidgets('Tür ve yaş yazı boyutu 14 olur', (tester) async {
      await pumpAnimalCard(tester);

      final text = tester.widget<Text>(find.textContaining('Kedi'));

      expect(text.style?.fontSize, 14);
      expect(text.style?.color, AppColors.textSecondary);
    });
  });

  group('AnimalCard - Cinsiyet gösterimi', () {
    testWidgets('Dişi hayvan simgesi gösterilir', (tester) async {
      await pumpAnimalCard(tester);

      expect(find.byIcon(Icons.female_rounded), findsOneWidget);
      expect(find.byIcon(Icons.male_rounded), findsNothing);
    });

    testWidgets('Erkek hayvan simgesi gösterilir', (tester) async {
      await pumpAnimalCard(tester, data: createCardData(gender: 'male'));

      expect(find.byIcon(Icons.male_rounded), findsOneWidget);
      expect(find.byIcon(Icons.female_rounded), findsNothing);
    });

    testWidgets('Dişi simgesinin rengi ve boyutu doğrudur', (tester) async {
      await pumpAnimalCard(tester);

      final icon = tester.widget<Icon>(find.byIcon(Icons.female_rounded));

      expect(icon.color, AppColors.favorite);
      expect(icon.size, 20);
    });

    testWidgets('Erkek simgesinin rengi ve boyutu doğrudur', (tester) async {
      await pumpAnimalCard(tester, data: createCardData(gender: 'male'));

      final icon = tester.widget<Icon>(find.byIcon(Icons.male_rounded));

      expect(icon.color, AppColors.primary);
      expect(icon.size, 20);
    });
  });

  group('AnimalCard - Fotoğraf yönetimi', () {
    testWidgets('Fotoğraf yoksa pati simgesi gösterilir', (tester) async {
      await pumpAnimalCard(tester);

      expect(find.byIcon(Icons.pets_rounded), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('Boş fotoğraf adresinde pati gösterilir', (tester) async {
      await pumpAnimalCard(tester, imageUrl: '');

      expect(find.byIcon(Icons.pets_rounded), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('Boşluk içeren fotoğraf adresi kullanılmaz', (tester) async {
      await pumpAnimalCard(tester, imageUrl: '   ');

      expect(find.byIcon(Icons.pets_rounded), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('Pati simgesi doğru renk ve boyuttadır', (tester) async {
      await pumpAnimalCard(tester);

      final icon = tester.widget<Icon>(find.byIcon(Icons.pets_rounded));

      expect(icon.size, 48);
      expect(icon.color, AppColors.primary);
    });

    testWidgets('Fotoğraf alanı 4:3 oranındadır', (tester) async {
      await pumpAnimalCard(tester);

      final ratio = tester.widget<AspectRatio>(find.byType(AspectRatio));

      expect(ratio.aspectRatio, 4 / 3);
    });

    testWidgets('Storage yolu doğrudan görsel adresi yapılmaz', (tester) async {
      await pumpAnimalCard(
        tester,
        data: createCardData(primaryPhotoPath: 'animals/animal-1/photo.jpg'),
      );

      expect(find.byType(Image), findsNothing);
      expect(find.byIcon(Icons.pets_rounded), findsOneWidget);
    });

    testWidgets('Hatalı görsel yanıtında pati simgesi gösterilir', (
      tester,
    ) async {
      await HttpOverrides.runZoned(() async {
        await pumpAnimalCard(
          tester,
          imageUrl: 'https://example.test/missing.jpg',
        );

        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.pets_rounded), findsOneWidget);
        expect(tester.takeException(), isNull);
      }, createHttpClient: (_) => _FakeHttpClient(404));
    });

    testWidgets('Fotoğraf BoxFit.cover kullanır', (tester) async {
      await HttpOverrides.runZoned(() async {
        await pumpAnimalCard(
          tester,
          imageUrl: 'https://example.test/animal.png',
        );

        final image = tester.widget<Image>(find.byType(Image));

        expect(image.fit, BoxFit.cover);
        expect(image.image, isA<NetworkImage>());
        expect(image.loadingBuilder, isNotNull);
        expect(image.errorBuilder, isNotNull);

        await tester.pumpAndSettle();
      }, createHttpClient: (_) => _FakeHttpClient(200));
    });
  });

  group('AnimalCard - Favori işlemleri', () {
    testWidgets('Başlangıçta boş kalp gösterilir', (tester) async {
      await pumpAnimalCard(tester);

      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

      expect(find.byIcon(Icons.favorite_rounded), findsNothing);
    });

    testWidgets('Favorideki hayvanda dolu kalp gösterilir', (tester) async {
      await pumpAnimalCard(tester, isFavorite: true);

      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

      expect(find.byIcon(Icons.favorite_border_rounded), findsNothing);
    });

    testWidgets('Boş kalp ana renge sahiptir', (tester) async {
      await pumpAnimalCard(tester);

      final icon = tester.widget<Icon>(
        find.byIcon(Icons.favorite_border_rounded),
      );

      expect(icon.color, AppColors.primary);
      expect(icon.size, 22);
    });

    testWidgets('Dolu kalp favori rengine sahiptir', (tester) async {
      await pumpAnimalCard(tester, isFavorite: true);

      final icon = tester.widget<Icon>(find.byIcon(Icons.favorite_rounded));

      expect(icon.color, AppColors.favorite);
      expect(icon.size, 22);
    });

    testWidgets('Favori yüklenirken gösterge görüntülenir', (tester) async {
      await pumpAnimalCard(tester, isFavoriteLoading: true);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      expect(find.byIcon(Icons.favorite_border_rounded), findsNothing);
    });

    testWidgets('Favori animasyonu 200 milisaniyedir', (tester) async {
      await pumpAnimalCard(tester);

      final switcher = tester.widget<AnimatedSwitcher>(
        find.descendant(
          of: find.byType(AnimalCard),
          matching: find.byType(AnimatedSwitcher),
        ),
      );

      expect(switcher.duration, const Duration(milliseconds: 200));
    });

    testWidgets('Favori durumu değiştiğinde simge güncellenir', (tester) async {
      await pumpAnimalCard(tester);

      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

      await pumpAnimalCard(tester, isFavorite: true);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

      expect(find.byIcon(Icons.favorite_border_rounded), findsNothing);
    });
  });

  group('AnimalCard - Kullanıcı etkileşimleri', () {
    testWidgets('Karta dokunulduğunda detay işlemi çalışır', (tester) async {
      int tapCount = 0;

      await pumpAnimalCard(tester, onTap: () => tapCount++);

      await tester.tap(find.byType(AnimalCard));
      await tester.pumpAndSettle();

      expect(tapCount, 1);
    });

    testWidgets('Favori butonu bağımsız çalışır', (tester) async {
      int cardTapCount = 0;
      int favoriteTapCount = 0;

      await pumpAnimalCard(
        tester,
        onTap: () => cardTapCount++,
        onFavoriteTap: () => favoriteTapCount++,
      );

      await tester.tapAt(
        tester.getCenter(find.byIcon(Icons.favorite_border_rounded)),
      );

      await tester.pumpAndSettle();

      expect(favoriteTapCount, 1);
      expect(cardTapCount, 0);
    });

    testWidgets('Kart tıklaması favori işlemini tetiklemez', (tester) async {
      int favoriteTapCount = 0;

      await pumpAnimalCard(tester, onFavoriteTap: () => favoriteTapCount++);

      await tester.tap(find.byType(AnimalCard));
      await tester.pumpAndSettle();

      expect(favoriteTapCount, 0);
    });

    testWidgets('Yükleme sırasında favori işlemi engellenir', (tester) async {
      int favoriteTapCount = 0;
      int cardTapCount = 0;

      await pumpAnimalCard(
        tester,
        isFavoriteLoading: true,
        onTap: () => cardTapCount++,
        onFavoriteTap: () => favoriteTapCount++,
      );

      await tester.tapAt(
        tester.getCenter(find.byType(CircularProgressIndicator)),
      );

      await tester.pump();

      expect(favoriteTapCount, 0);
      expect(cardTapCount, 0);
    });

    testWidgets('Callback yoksa favori alanı detayı açmaz', (tester) async {
      int cardTapCount = 0;

      await pumpAnimalCard(tester, onTap: () => cardTapCount++);

      await tester.tapAt(
        tester.getCenter(find.byIcon(Icons.favorite_border_rounded)),
      );

      await tester.pumpAndSettle();

      expect(cardTapCount, 0);
    });

    testWidgets('Sahiplenilmiş hayvan favoriye eklenemez', (tester) async {
      int favoriteTapCount = 0;

      await pumpAnimalCard(
        tester,
        data: createCardData(status: 'adopted'),
        onFavoriteTap: () => favoriteTapCount++,
      );

      await tester.tapAt(
        tester.getCenter(find.byIcon(Icons.favorite_border_rounded)),
      );

      await tester.pumpAndSettle();

      expect(favoriteTapCount, 0);
    });
  });

  group('AnimalCard - Ekran uyumluluğu', () {
    testWidgets('Uzun hayvan adı taşma oluşturmaz', (tester) async {
      const name = 'Çok Uzun İsimli Sevimli Bir Pamuk';

      await pumpAnimalCard(
        tester,
        data: createCardData(name: name),
        width: 150,
      );

      final text = tester.widget<Text>(find.text(name));

      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Uzun şehir bilgisi taşma oluşturmaz', (tester) async {
      const city = 'Çok Uzun Bir Şehir ve İlçe Bilgisi';

      await pumpAnimalCard(
        tester,
        data: createCardData(city: city),
        width: 150,
      );

      final text = tester.widget<Text>(find.text(city));

      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Dar kart genişliğinde taşma oluşmaz', (tester) async {
      await pumpAnimalCard(tester, width: 130);

      expect(find.byType(AnimalCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Büyütülmüş yazı boyutunda taşma oluşmaz', (tester) async {
      await pumpAnimalCard(tester, width: 160, textScale: 2);

      expect(find.text('Pamuk'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Kart yüksekliği yazı boyutuna göre değişir', (tester) async {
      await pumpAnimalCard(tester);

      final normalHeight = tester.getSize(find.byType(AnimalCard)).height;

      await pumpAnimalCard(tester, textScale: 2);

      final enlargedHeight = tester.getSize(find.byType(AnimalCard)).height;

      expect(enlargedHeight, greaterThan(normalHeight));
    });
  });

  group('AnimalCard - Erişilebilirlik', () {
    testWidgets('Favorilere ekle açıklaması bulunur', (tester) async {
      await pumpAnimalCard(tester, onFavoriteTap: () {});

      expect(find.byTooltip('Favorilere ekle'), findsOneWidget);
    });

    testWidgets('Favorilerden çıkar açıklaması bulunur', (tester) async {
      await pumpAnimalCard(tester, isFavorite: true, onFavoriteTap: () {});

      expect(find.byTooltip('Favorilerden çıkar'), findsOneWidget);
    });

    testWidgets('Favori yükleme açıklaması bulunur', (tester) async {
      await pumpAnimalCard(tester, isFavoriteLoading: true);

      expect(find.byTooltip('Favori işlemi devam ediyor'), findsOneWidget);
    });

    testWidgets('Dişi simgesinin erişilebilirlik açıklaması vardır', (
      tester,
    ) async {
      await pumpAnimalCard(tester);

      final icon = tester.widget<Icon>(find.byIcon(Icons.female_rounded));

      expect(icon.semanticLabel, 'Dişi');
    });

    testWidgets('Erkek simgesinin erişilebilirlik açıklaması vardır', (
      tester,
    ) async {
      await pumpAnimalCard(tester, data: createCardData(gender: 'male'));

      final icon = tester.widget<Icon>(find.byIcon(Icons.male_rounded));

      expect(icon.semanticLabel, 'Erkek');
    });

    testWidgets('Eksik fotoğraf açıklaması vardır', (tester) async {
      await pumpAnimalCard(tester);

      final icon = tester.widget<Icon>(find.byIcon(Icons.pets_rounded));

      expect(icon.semanticLabel, 'Fotoğraf bulunmuyor');
    });

    testWidgets('Kartın detay erişilebilirlik açıklaması vardır', (
      tester,
    ) async {
      await pumpAnimalCard(tester);

      expect(
        find.bySemanticsLabel('Pamuk detaylarını görüntüle'),
        findsOneWidget,
      );
    });
  });
}
