// P-7.6 - İmzalı fotoğraf URL yönetimi testleri

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/repositories/animal_photo_repository.dart';
import 'package:patiyuva_mobile/widgets/animal_photo_url_builder.dart';

class FakeUrlRepository extends Fake implements AnimalPhotoRepository {
  int callCount = 0;

  bool fail = false;
  bool partial = false;

  List<String> requestedPaths = [];

  Completer<Map<String, String>>? pending;

  @override
  Future<Map<String, String>> getPhotoUrls(Iterable<String> photoPaths) async {
    callCount++;

    requestedPaths = photoPaths.toList();

    if (fail) {
      throw Exception('Bağlantı hatası');
    }

    if (pending != null) {
      return pending!.future;
    }

    if (partial) {
      return {
        if (requestedPaths.isNotEmpty)
          requestedPaths.first: 'signed-$callCount',
      };
    }

    return {for (final path in requestedPaths) path: 'signed-$callCount-$path'};
  }
}

void main() {
  late FakeUrlRepository repository;

  setUp(() {
    repository = FakeUrlRepository();
  });

  Future<void> pumpBuilder(WidgetTester tester, List<String?> paths) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AnimalPhotoUrlBuilder(
            repository: repository,
            paths: paths,
            builder: (urls) {
              return Column(
                children: [
                  for (final entry in urls.entries)
                    Text('${entry.key}=${entry.value}'),
                ],
              );
            },
          ),
        ),
      ),
    );

    await tester.pump();
  }

  Future<void> closeBuilder(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  }

  group('AnimalPhotoUrlBuilder', () {
    testWidgets('Geçerli yollar için toplu URL oluşturulur', (tester) async {
      await pumpBuilder(tester, ['a.jpg', 'b.png']);

      expect(repository.callCount, 1);

      expect(repository.requestedPaths, containsAll(['a.jpg', 'b.png']));

      expect(find.text('a.jpg=signed-1-a.jpg'), findsOneWidget);
      expect(find.text('b.png=signed-1-b.png'), findsOneWidget);

      await closeBuilder(tester);
    });

    testWidgets('Tekrarlanan fotoğraf yolları tekilleştirilir', (tester) async {
      await pumpBuilder(tester, ['a.jpg', 'a.jpg', ' a.jpg ']);

      expect(repository.callCount, 1);
      expect(repository.requestedPaths, ['a.jpg']);

      await closeBuilder(tester);
    });

    testWidgets('Boş ve null yollar için istek gönderilmez', (tester) async {
      await pumpBuilder(tester, [null, '', '   ']);

      expect(repository.callCount, 0);

      await closeBuilder(tester);
    });

    testWidgets('Aynı yollar tekrar yüklenmez', (tester) async {
      await pumpBuilder(tester, ['a.jpg', 'b.jpg']);

      await pumpBuilder(tester, ['b.jpg', 'a.jpg']);

      expect(repository.callCount, 1);

      await closeBuilder(tester);
    });

    testWidgets('Fotoğraf yolları değişince adresler yenilenir', (
      tester,
    ) async {
      await pumpBuilder(tester, ['a.jpg']);

      await pumpBuilder(tester, ['b.jpg']);

      expect(repository.callCount, 2);

      expect(find.text('a.jpg=signed-1-a.jpg'), findsNothing);

      expect(find.text('b.jpg=signed-2-b.jpg'), findsOneWidget);

      await closeBuilder(tester);
    });

    testWidgets('55 dakika sonunda imzalı adres yenilenir', (tester) async {
      await pumpBuilder(tester, ['a.jpg']);

      expect(repository.callCount, 1);

      await tester.pump(const Duration(minutes: 54));

      expect(repository.callCount, 1);

      await tester.pump(const Duration(minutes: 1));
      await tester.pump();

      expect(repository.callCount, 2);

      expect(find.text('a.jpg=signed-2-a.jpg'), findsOneWidget);

      await closeBuilder(tester);
    });

    testWidgets('Bağlantı hatasında bir dakika sonra tekrar denenir', (
      tester,
    ) async {
      repository.fail = true;

      await pumpBuilder(tester, ['a.jpg']);

      expect(repository.callCount, 1);

      repository.fail = false;

      await tester.pump(const Duration(seconds: 59));

      expect(repository.callCount, 1);

      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      expect(repository.callCount, 2);

      expect(find.text('a.jpg=signed-2-a.jpg'), findsOneWidget);

      await closeBuilder(tester);
    });

    testWidgets('Eksik URL sonucunda kısa süreli yenileme yapılır', (
      tester,
    ) async {
      repository.partial = true;

      await pumpBuilder(tester, ['a.jpg', 'b.jpg']);

      expect(repository.callCount, 1);

      repository.partial = false;

      await tester.pump(const Duration(minutes: 1));
      await tester.pump();

      expect(repository.callCount, 2);

      expect(find.text('b.jpg=signed-2-b.jpg'), findsOneWidget);

      await closeBuilder(tester);
    });

    testWidgets('Eski istek yeni fotoğraf adresini değiştiremez', (
      tester,
    ) async {
      final oldRequest = Completer<Map<String, String>>();

      repository.pending = oldRequest;

      await pumpBuilder(tester, ['old.jpg']);

      repository.pending = null;

      await pumpBuilder(tester, ['new.jpg']);

      oldRequest.complete({'old.jpg': 'expired-url'});

      await tester.pump();

      expect(find.text('old.jpg=expired-url'), findsNothing);

      expect(find.text('new.jpg=signed-2-new.jpg'), findsOneWidget);

      await closeBuilder(tester);
    });

    testWidgets('Ekran kapandığında yenileme zamanlayıcısı durur', (
      tester,
    ) async {
      await pumpBuilder(tester, ['a.jpg']);

      expect(repository.callCount, 1);

      await closeBuilder(tester);

      await tester.pump(const Duration(hours: 2));

      expect(repository.callCount, 1);
      expect(tester.takeException(), isNull);
    });
  });
}
