// P-6.11 - Hayvan silme onay penceresi testleri

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/widgets/animal_delete_dialog.dart';

void main() {
  bool? result;

  Future<void> openDialog(WidgetTester tester) async {
    result = null;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  result = await showDialog<bool>(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) {
                      return const AnimalDeleteDialog(animalName: 'Pamuk');
                    },
                  );
                },
                child: const Text('Pencereyi aç'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pencereyi aç'));
    await tester.pumpAndSettle();
  }

  group('Hayvan silme onay penceresi', () {
    testWidgets('Hayvan adı ve silme uyarıları görüntülenir', (tester) async {
      await openDialog(tester);

      expect(find.text('Hayvan kaydını sil'), findsOneWidget);

      expect(find.textContaining('Pamuk'), findsOneWidget);

      expect(find.text('Bu işlem geri alınamaz.'), findsOneWidget);

      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

      expect(find.text('Vazgeç'), findsOneWidget);
      expect(find.text('Sil'), findsOneWidget);

      expect(result, isNull);
    });

    testWidgets('Vazgeç seçildiğinde silme onaylanmaz', (tester) async {
      await openDialog(tester);

      await tester.ensureVisible(find.text('Vazgeç'));
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();

      expect(result, isFalse);

      expect(find.byType(AnimalDeleteDialog), findsNothing);
    });

    testWidgets('Sil seçildiğinde silme onaylanır', (tester) async {
      await openDialog(tester);

      await tester.ensureVisible(find.text('Sil'));
      await tester.tap(find.text('Sil'));
      await tester.pumpAndSettle();

      expect(result, isTrue);

      expect(find.byType(AnimalDeleteDialog), findsNothing);
    });
  });
}
