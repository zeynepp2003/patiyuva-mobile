// P-4.7 - Tema ve ortak arayüz bileşenlerinin testleri

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patiyuva_mobile/main.dart';
import 'package:patiyuva_mobile/theme/app_colors.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/primary_button.dart';
import 'package:patiyuva_mobile/widgets/secondary_button.dart';
import 'package:patiyuva_mobile/widgets/app_text_field.dart';
import 'package:patiyuva_mobile/widgets/loading_view.dart';
import 'package:patiyuva_mobile/widgets/error_view.dart';
import 'package:patiyuva_mobile/widgets/empty_view.dart';

// Ortak test ortamı
Widget buildTestWidget(Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(body: child),
  );
}

void main() {
  group('P-4.2 - Tema testleri', () {
    testWidgets('Uygulama açık tema kullanmalı', (tester) async {
      await tester.pumpWidget(const PatiYuvaApp());

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));

      expect(app.theme?.brightness, Brightness.light);
      expect(app.theme?.useMaterial3, isTrue);
    });

    testWidgets('Ana tema rengi doğru olmalı', (tester) async {
      await tester.pumpWidget(const PatiYuvaApp());

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));

      expect(app.theme?.colorScheme.primary, AppColors.primary);
    });
  });

  group('P-4.3 - Buton testleri', () {
    testWidgets('PrimaryButton verilen metni göstermeli', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(PrimaryButton(text: 'Giriş Yap', onPressed: () {})),
      );

      expect(find.text('Giriş Yap'), findsOneWidget);
    });

    testWidgets('PrimaryButton tıklandığında işlem çalışmalı', (tester) async {
      bool clicked = false;

      await tester.pumpWidget(
        buildTestWidget(
          PrimaryButton(
            text: 'Kaydet',
            onPressed: () {
              clicked = true;
            },
          ),
        ),
      );

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(clicked, isTrue);
    });

    testWidgets('Yüklenen PrimaryButton devre dışı olmalı', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          PrimaryButton(text: 'Kaydet', isLoading: true, onPressed: () {}),
        ),
      );

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));

      expect(button.onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Kaydet'), findsNothing);
    });

    testWidgets('SecondaryButton verilen metni göstermeli', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(SecondaryButton(text: 'İptal', onPressed: () {})),
      );

      expect(find.text('İptal'), findsOneWidget);
    });
  });

  group('P-4.4 - Form alanı testleri', () {
    testWidgets('AppTextField verilen etiketi göstermeli', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        buildTestWidget(AppTextField(controller: controller, label: 'E-posta')),
      );

      expect(find.text('E-posta'), findsOneWidget);
    });

    testWidgets('Boş form alanında doğrulama hatası gösterilmeli', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        buildTestWidget(
          Form(
            key: formKey,
            child: AppTextField(
              controller: controller,
              label: 'Ad Soyad',
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Bu alan zorunludur.';
                }
                return null;
              },
            ),
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);

      await tester.pump();

      expect(find.text('Bu alan zorunludur.'), findsOneWidget);
    });

    testWidgets('Şifre görünürlüğü değiştirilebilmeli', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        buildTestWidget(
          AppTextField(
            controller: controller,
            label: 'Şifre',
            obscureText: true,
          ),
        ),
      );

      var field = tester.widget<TextField>(find.byType(TextField));

      expect(field.obscureText, isTrue);

      await tester.tap(find.byIcon(Icons.visibility));
      await tester.pump();

      field = tester.widget<TextField>(find.byType(TextField));

      expect(field.obscureText, isFalse);

      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();

      field = tester.widget<TextField>(find.byType(TextField));

      expect(field.obscureText, isTrue);
    });
  });

  group('P-4.5 - Durum bileşenlerinin testleri', () {
    testWidgets('LoadingView yüklenme göstergesi göstermeli', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const LoadingView(message: 'Yükleniyor...')),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      expect(find.text('Yükleniyor...'), findsOneWidget);
    });

    testWidgets('ErrorView hata mesajını göstermeli', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(const ErrorView(message: 'Bir hata oluştu.')),
      );

      expect(find.text('Bir hata oluştu.'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Tekrar Dene'), findsNothing);
    });

    testWidgets('Tekrar Dene butonu ilgili işlemi çalıştırmalı', (
      tester,
    ) async {
      bool retried = false;

      await tester.pumpWidget(
        buildTestWidget(
          ErrorView(
            message: 'Bağlantı hatası.',
            onRetry: () {
              retried = true;
            },
          ),
        ),
      );

      await tester.tap(find.text('Tekrar Dene'));
      await tester.pump();

      expect(retried, isTrue);
    });

    testWidgets('EmptyView boş durum mesajını göstermeli', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          const EmptyView(message: 'Henüz favoriniz bulunmuyor.'),
        ),
      );

      expect(find.text('Henüz favoriniz bulunmuyor.'), findsOneWidget);

      expect(find.byIcon(Icons.pets), findsOneWidget);
    });
  });

  group('P-4.6 - Başlangıç ekranı testleri', () {
    testWidgets('Başlangıç ekranında pati ikonu görünmeli', (tester) async {
      await tester.pumpWidget(const PatiYuvaApp());

      expect(find.byIcon(Icons.pets), findsOneWidget);
    });

    testWidgets('Başlangıç ekranında slogan görünmeli', (tester) async {
      await tester.pumpWidget(const PatiYuvaApp());

      expect(find.text('Her pati bir yuva hak eder.'), findsOneWidget);
    });
  });
}
