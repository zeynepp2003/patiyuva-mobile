// P-6.7 - Hayvan fotoğraf galerisi widget testleri

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/animal_photo_gallery.dart';

void main() {
  const firstUrl = 'https://example.com/animal1.jpg';
  const secondUrl = 'https://example.com/animal2.jpg';
  const thirdUrl = 'https://example.com/animal3.jpg';

  int backCount = 0;
  int favoriteCount = 0;

  setUp(() {
    backCount = 0;
    favoriteCount = 0;

    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  });

  tearDown(() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  });

  // Gerçek ağ bağlantısı olmadan test görseli hazırlar.

  Future<void> prepareImage(WidgetTester tester, String url) async {
    final image = await tester.runAsync(() {
      return createTestImage(width: 100, height: 100);
    });

    if (image == null) {
      throw StateError('Test görseli oluşturulamadı.');
    }

    final provider = NetworkImage(url);

    PaintingBinding.instance.imageCache.putIfAbsent(
      provider,
      () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: image))),
    );
  }

  Future<void> pumpGallery(
    WidgetTester tester, {
    List<String> imageUrls = const [],
    bool isFavorite = false,
    bool isFavoriteLoading = false,
    bool prepareImages = true,
    double width = 400,
    double height = 900,
  }) async {
    tester.view.devicePixelRatio = 1;

    tester.view.physicalSize = Size(width, height);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    if (prepareImages) {
      for (final url in imageUrls) {
        await prepareImage(tester, url);
      }
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: AnimalPhotoGallery(
            imageUrls: imageUrls,
            isFavorite: isFavorite,
            isFavoriteLoading: isFavoriteLoading,
            onBack: () {
              backCount++;
            },
            onFavoriteTap: () {
              favoriteCount++;
            },
          ),
        ),
      ),
    );

    if (isFavoriteLoading) {
      await tester.pump(const Duration(milliseconds: 300));
    } else {
      await tester.pumpAndSettle();
    }
  }

  group('Hayvan fotoğraf galerisi', () {
    testWidgets('Fotoğraf bulunmadığında pati simgesi gösterilir', (
      tester,
    ) async {
      await pumpGallery(tester);

      expect(find.byIcon(Icons.pets_rounded), findsOneWidget);

      expect(find.byType(PageView), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Geçersiz fotoğraf adresi güvenli şekilde yönetilir', (
      tester,
    ) async {
      await pumpGallery(
        tester,
        imageUrls: const ['gecersiz-adres'],
        prepareImages: false,
      );

      expect(find.byIcon(Icons.pets_rounded), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Tek fotoğraf görüntülenir ve gösterge oluşturulmaz', (
      tester,
    ) async {
      await pumpGallery(tester, imageUrls: const [firstUrl]);

      expect(find.byType(PageView), findsOneWidget);

      expect(find.byType(Image), findsOneWidget);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == '1 / 1 fotoğraf',
        ),
        findsNothing,
      );
    });

    testWidgets('İlk fotoğraf başlangıçta görüntülenir', (tester) async {
      await pumpGallery(
        tester,
        imageUrls: const [firstUrl, secondUrl, thirdUrl],
      );

      final pageView = tester.widget<PageView>(find.byType(PageView));

      expect(pageView.controller?.page, 0);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == '1 / 3 fotoğraf',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Yatay kaydırma fotoğrafı ve göstergeyi değiştirir', (
      tester,
    ) async {
      await pumpGallery(
        tester,
        imageUrls: const [firstUrl, secondUrl, thirdUrl],
      );

      await tester.drag(find.byType(PageView), const Offset(-350, 0));

      await tester.pumpAndSettle();

      final pageView = tester.widget<PageView>(find.byType(PageView));

      expect(pageView.controller?.page, 1);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == '2 / 3 fotoğraf',
        ),
        findsOneWidget,
      );
    });

    testWidgets('Geri dönüş butonu doğru işlemi çalıştırır', (tester) async {
      await pumpGallery(tester);

      await tester.tap(find.byTooltip('Geri dön'));

      await tester.pumpAndSettle();

      expect(backCount, 1);
      expect(favoriteCount, 0);
    });

    testWidgets('Favori butonu bağımsız çalışır', (tester) async {
      await pumpGallery(tester);

      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);

      await tester.tap(find.byTooltip('Favorilere ekle'));

      await tester.pumpAndSettle();

      expect(favoriteCount, 1);
      expect(backCount, 0);
    });

    testWidgets('Favorideki hayvan için dolu kalp gösterilir', (tester) async {
      await pumpGallery(tester, isFavorite: true);

      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

      await tester.tap(find.byTooltip('Favorilerden çıkar'));

      await tester.pumpAndSettle();

      expect(favoriteCount, 1);
    });

    testWidgets('Favori işlemi sırasında tekrar dokunma engellenir', (
      tester,
    ) async {
      await pumpGallery(tester, isFavoriteLoading: true);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final button = tester.widget<IconButton>(
        find.byWidgetPredicate(
          (widget) =>
              widget is IconButton && widget.tooltip == 'Favorilere ekle',
        ),
      );

      expect(button.onPressed, isNull);
      expect(favoriteCount, 0);
    });

    testWidgets('Fotoğrafa dokunulduğunda tam ekran galeri açılır', (
      tester,
    ) async {
      await pumpGallery(tester, imageUrls: const [firstUrl]);

      await tester.tapAt(tester.getCenter(find.byType(AnimalPhotoGallery)));

      await tester.pumpAndSettle();

      expect(find.byType(InteractiveViewer), findsOneWidget);

      expect(find.byTooltip('Galeriyi kapat'), findsOneWidget);

      final viewer = tester.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );

      expect(viewer.minScale, 1);
      expect(viewer.maxScale, 4);

      await tester.tap(find.byTooltip('Galeriyi kapat'));

      await tester.pumpAndSettle();

      expect(find.byType(InteractiveViewer), findsNothing);

      expect(find.byType(AnimalPhotoGallery), findsOneWidget);
    });

    testWidgets('Tam ekran galeri seçilen fotoğraftan başlar', (tester) async {
      await pumpGallery(
        tester,
        imageUrls: const [firstUrl, secondUrl, thirdUrl],
      );

      await tester.drag(find.byType(PageView), const Offset(-350, 0));

      await tester.pumpAndSettle();

      await tester.tapAt(tester.getCenter(find.byType(AnimalPhotoGallery)));

      await tester.pumpAndSettle();

      expect(find.text('2 / 3'), findsOneWidget);

      await tester.tap(find.byTooltip('Galeriyi kapat'));

      await tester.pumpAndSettle();

      final pageView = tester.widget<PageView>(find.byType(PageView));

      expect(pageView.controller?.page, 1);
    });

    testWidgets('Dar ekranda galeri ve işlem butonları taşma oluşturmaz', (
      tester,
    ) async {
      await pumpGallery(
        tester,
        imageUrls: const [firstUrl, secondUrl, thirdUrl],
        width: 320,
        height: 600,
      );

      expect(find.byTooltip('Geri dön'), findsOneWidget);

      expect(find.byTooltip('Favorilere ekle'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });
  });
}
