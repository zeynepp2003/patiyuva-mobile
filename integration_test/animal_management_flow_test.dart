// P-6.12 - Hayvan yönetimi entegrasyon testi

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:patiyuva_mobile/providers/animal_management_provider.dart';
import 'package:patiyuva_mobile/screens/animals/animal_management_screen.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/animal_delete_dialog.dart';

import '../test/animal_deletion_test.dart' show FakeDeletionRepository;

import '../test/animal_management_provider_test.dart'
    show FakeManagementShelterRepository;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Yönetici hayvanı görüntüler, silmekten vazgeçer '
      've ardından silme işlemini onaylar', (tester) async {
    final repository = FakeDeletionRepository();

    final shelterRepository = FakeManagementShelterRepository();

    final provider = AnimalManagementProvider(repository, shelterRepository);

    addTearDown(provider.dispose);

    await provider.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AnimalManagementScreen(provider: provider, onAnimalTap: (_) {}),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Hayvan Yönetimi'), findsOneWidget);
    expect(find.text('Pamuk'), findsOneWidget);
    expect(provider.occupancy, 6);

    Future<void> openDeleteDialog() async {
      final menu = find.byTooltip('Hayvan işlemleri').first;

      await tester.ensureVisible(menu);
      await tester.pumpAndSettle();

      await tester.tap(menu);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sil').first);
      await tester.pumpAndSettle();

      expect(find.byType(AnimalDeleteDialog), findsOneWidget);
    }

    // İlk silme işleminden vazgeçilir.

    await openDeleteDialog();

    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();

    expect(repository.deleteCount, 0);
    expect(provider.animals, hasLength(1));
    expect(find.text('Pamuk'), findsOneWidget);

    // İkinci silme işlemi onaylanır.

    await openDeleteDialog();

    shelterRepository.occupancy = 5;

    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();

    expect(repository.deleteCount, 1);
    expect(provider.animals, isEmpty);
    expect(provider.occupancy, 5);
    expect(find.text('Pamuk'), findsNothing);

    expect(
      find.text('Bu barınakta henüz hayvan kaydı bulunmuyor.'),
      findsOneWidget,
    );
  });
}
