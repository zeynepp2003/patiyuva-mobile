// P-5.10 - Kimlik doğrulama ve profil ekranı testleri

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:patiyuva_mobile/models/role.dart';
import 'package:patiyuva_mobile/providers/auth_provider.dart';
import 'package:patiyuva_mobile/screens/auth/auth_gate.dart';
import 'package:patiyuva_mobile/screens/auth/login_screen.dart';
import 'package:patiyuva_mobile/screens/auth/register_screen.dart';
import 'package:patiyuva_mobile/screens/profile/profile_screen.dart';
import 'package:patiyuva_mobile/screens/home/user_home_screen.dart';
import 'package:patiyuva_mobile/screens/home/volunteer_home_screen.dart';
import 'package:patiyuva_mobile/screens/home/veterinarian_home_screen.dart';
import 'package:patiyuva_mobile/screens/home/shelter_manager_home_screen.dart';
import 'package:patiyuva_mobile/theme/app_theme.dart';
import 'package:patiyuva_mobile/widgets/app_text_field.dart';
import 'package:patiyuva_mobile/widgets/primary_button.dart';

import 'auth_provider_test.dart' show FakeAuthRepository, FakeProfileRepository;

import 'package:patiyuva_mobile/screens/home/user_main_screen.dart';

import 'animal_provider_test.dart' show FakeAnimalRepository;
import 'animal_management_provider_test.dart'
    show FakeManagementShelterRepository;

void main() {
  late FakeAuthRepository authRepository;
  late FakeProfileRepository profileRepository;
  late AuthProvider provider;

  setUp(() {
    authRepository = FakeAuthRepository();
    profileRepository = FakeProfileRepository();

    provider = AuthProvider(authRepository, profileRepository);
  });

  tearDown(() async {
    provider.dispose();
    await authRepository.dispose();
  });

  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AuthGate(
          authProvider: provider,
          animalRepository: FakeAnimalRepository(),
          shelterRepository: FakeManagementShelterRepository()..shelters = [],
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> tapButton(WidgetTester tester, String text) async {
    final button = find.text(text);

    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> enterField(WidgetTester tester, int index, String value) async {
    final field = find.byType(TextFormField).at(index);

    await tester.ensureVisible(field);
    await tester.enterText(field, value);
    await tester.pump();
  }

  Future<void> openProfile(WidgetTester tester) async {
    authRepository.createSession();

    await openApp(tester);

    await tapButton(tester, 'Profil');
  }

  group('Giriş ekranı testleri', () {
    testWidgets('Oturum yoksa giriş ekranı ve gerekli alanlar gösterilmeli', (
      tester,
    ) async {
      await openApp(tester);

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('PatiYuva'), findsOneWidget);
      expect(find.text('Hoş geldin!'), findsOneWidget);
      expect(find.text('E-posta'), findsOneWidget);
      expect(find.text('Şifre'), findsOneWidget);
      expect(find.text('Giriş Yap'), findsOneWidget);
      expect(find.text('Kayıt Ol'), findsOneWidget);
      expect(find.byType(AppTextField), findsNWidgets(2));
    });

    testWidgets('Boş bilgilerle giriş yapılmamalı', (tester) async {
      await openApp(tester);

      await tapButton(tester, 'Giriş Yap');

      expect(find.text('E-posta alanı boş bırakılamaz.'), findsOneWidget);

      expect(find.text('Şifre alanı boş bırakılamaz.'), findsOneWidget);

      expect(authRepository.signInCallCount, 0);
    });

    testWidgets('Hatalı girişte kullanıcıya hata mesajı gösterilmeli', (
      tester,
    ) async {
      authRepository.failSignIn = true;

      await openApp(tester);

      await enterField(tester, 0, 'test@example.com');
      await enterField(tester, 1, 'PatiYuva123');

      await tapButton(tester, 'Giriş Yap');

      expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('Başarılı giriş sonrasında kullanıcı ana ekranı açılmalı', (
      tester,
    ) async {
      await openApp(tester);

      await enterField(tester, 0, 'test@example.com');
      await enterField(tester, 1, 'PatiYuva123');

      await tapButton(tester, 'Giriş Yap');

      expect(find.byType(UserHomeScreen), findsOneWidget);
      expect(find.text('Merhaba, Ayşe!'), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });
  });

  group('Kayıt ekranı testleri', () {
    testWidgets('Giriş ekranından kayıt ekranına geçilebilmeli', (
      tester,
    ) async {
      await openApp(tester);

      await tapButton(tester, 'Kayıt Ol');

      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(find.text('Hesap Oluştur'), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });

    testWidgets('Kayıt ekranında altı form alanı bulunmalı', (tester) async {
      await openApp(tester);

      await tapButton(tester, 'Kayıt Ol');

      expect(find.byType(AppTextField), findsNWidgets(6));
      expect(find.text('Ad Soyad'), findsOneWidget);
      expect(find.text('E-posta'), findsOneWidget);
      expect(find.text('Telefon Numarası'), findsOneWidget);
      expect(find.text('Şehir'), findsOneWidget);
      expect(find.text('Şifre'), findsOneWidget);
      expect(find.text('Şifre Tekrarı'), findsOneWidget);
    });

    testWidgets('Kayıt ekranından giriş ekranına dönülebilmeli', (
      tester,
    ) async {
      await openApp(tester);

      await tapButton(tester, 'Kayıt Ol');
      await tapButton(tester, 'Giriş Yap');

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(RegisterScreen), findsNothing);
    });

    testWidgets('Geçersiz kayıt bilgilerinde istek gönderilmemeli', (
      tester,
    ) async {
      await openApp(tester);

      await tapButton(tester, 'Kayıt Ol');
      await tapButton(tester, 'Kayıt Ol');

      expect(authRepository.signUpCallCount, 0);
      expect(find.byType(RegisterScreen), findsOneWidget);
    });

    testWidgets(
      'E-posta doğrulaması gerektiğinde kullanıcı bilgilendirilmeli',
      (tester) async {
        authRepository.requireEmailConfirmation = true;

        await openApp(tester);

        await tapButton(tester, 'Kayıt Ol');

        await enterField(tester, 0, 'Ayşe Yılmaz');
        await enterField(tester, 1, 'test@example.com');
        await enterField(tester, 2, '05551234567');
        await enterField(tester, 3, 'Gaziantep');
        await enterField(tester, 4, 'PatiYuva123');
        await enterField(tester, 5, 'PatiYuva123');

        await tapButton(tester, 'Kayıt Ol');

        expect(find.text('E-postanı doğrula'), findsOneWidget);
        expect(find.text('Tamam'), findsOneWidget);
        expect(authRepository.signUpCallCount, 1);

        await tapButton(tester, 'Tamam');

        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );
  });

  group('Rol bazlı yönlendirme testleri', () {
    final roleScreens = <String, Type>{
      'user': UserMainScreen,
      'volunteer': VolunteerHomeScreen,
      'veterinarian': VeterinarianHomeScreen,
      'shelter_manager': ShelterManagerHomeScreen,
    };

    for (final entry in roleScreens.entries) {
      testWidgets('${entry.key} rolü doğru ana ekrana yönlendirilmeli', (
        tester,
      ) async {
        authRepository.createSession();

        profileRepository.role = Role(id: 1, name: entry.key);

        await openApp(tester);

        expect(find.byType(entry.value), findsOneWidget);
        expect(find.byType(LoginScreen), findsNothing);

        for (final screen in roleScreens.values) {
          if (screen != entry.value) {
            expect(find.byType(screen), findsNothing);
          }
        }
      });
    }

    testWidgets('Bilinmeyen rol korumalı ekranlara erişememeli', (
      tester,
    ) async {
      authRepository.createSession();

      profileRepository.role = const Role(id: 99, name: 'unknown');

      await openApp(tester);

      expect(find.text('Kullanıcı rolü tanımlanamadı.'), findsOneWidget);

      for (final screen in roleScreens.values) {
        expect(find.byType(screen), findsNothing);
      }
    });

    testWidgets('Çıkış sonrasında giriş ekranı gösterilmeli', (tester) async {
      await openProfile(tester);

      await tapButton(tester, 'Çıkış Yap');

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(UserMainScreen), findsNothing);
      expect(find.byType(UserHomeScreen), findsNothing);
      expect(provider.isAuthenticated, isFalse);
    });
  });

  group('Profil ekranı testleri', () {
    testWidgets('Profil ekranında kullanıcı bilgileri gösterilmeli', (
      tester,
    ) async {
      await openProfile(tester);

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Ayşe Yılmaz'), findsWidgets);
      expect(find.text('Gaziantep'), findsOneWidget);
      expect(find.text('05551234567'), findsOneWidget);
      expect(find.text('test@example.com'), findsOneWidget);
      expect(find.text('Kullanıcı'), findsOneWidget);
    });

    testWidgets('E-posta salt okunur olmalı ve rol seçimi bulunmamalı', (
      tester,
    ) async {
      await openProfile(tester);

      final fields = tester
          .widgetList<AppTextField>(find.byType(AppTextField))
          .toList();

      final emailField = fields.firstWhere((field) => field.label == 'E-posta');

      expect(emailField.enabled, isFalse);

      expect(
        fields.where((field) => field.enabled).map((field) => field.label),
        ['Ad Soyad', 'Telefon Numarası', 'Şehir'],
      );

      expect(find.text('Kullanıcı'), findsOneWidget);
      expect(find.byType(DropdownButton<String>), findsNothing);
    });

    testWidgets('Değişiklik yapılmadığında kaydet butonu pasif olmalı', (
      tester,
    ) async {
      await openProfile(tester);

      final button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));

      expect(button.onPressed, isNull);
      expect(profileRepository.updateCallCount, 0);
    });

    testWidgets('Profil bilgileri değiştiğinde kaydet butonu aktif olmalı', (
      tester,
    ) async {
      await openProfile(tester);

      await enterField(tester, 3, 'Malatya');

      final button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));

      expect(button.onPressed, isNotNull);
    });

    testWidgets('Eski değer geri yazıldığında kaydet butonu pasif olmalı', (
      tester,
    ) async {
      await openProfile(tester);

      await enterField(tester, 3, 'Malatya');
      await enterField(tester, 3, 'Gaziantep');

      final button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));

      expect(button.onPressed, isNull);
    });

    testWidgets('Profil değişiklikleri kaydedilebilmeli', (tester) async {
      await openProfile(tester);

      await enterField(tester, 3, 'Malatya');

      await tapButton(tester, 'Değişiklikleri Kaydet');

      expect(provider.currentProfile?.city, 'Malatya');
      expect(profileRepository.updateCallCount, 1);

      expect(find.text('Profil bilgileri güncellendi.'), findsOneWidget);
    });

    testWidgets('Kaydedilmemiş değişikliklerde uyarı gösterilmeli', (
      tester,
    ) async {
      await openProfile(tester);

      await enterField(tester, 3, 'Malatya');

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.text('Kaydedilmemiş Değişiklikler'), findsOneWidget);

      expect(find.text('Düzenlemeye Devam Et'), findsOneWidget);

      expect(find.text('Değişiklikleri Sil'), findsOneWidget);
    });

    testWidgets('Düzenlemeye devam edildiğinde değişiklikler korunmalı', (
      tester,
    ) async {
      await openProfile(tester);

      await enterField(tester, 3, 'Malatya');

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      await tapButton(tester, 'Düzenlemeye Devam Et');

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Malatya'), findsOneWidget);
      expect(profileRepository.updateCallCount, 0);
    });

    testWidgets('Değişiklikler silindiğinde kayıtlı bilgiler korunmalı', (
      tester,
    ) async {
      await openProfile(tester);

      await enterField(tester, 3, 'Malatya');

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      await tapButton(tester, 'Değişiklikleri Sil');

      expect(find.byType(UserHomeScreen), findsOneWidget);
      expect(provider.currentProfile?.city, 'Gaziantep');
      expect(profileRepository.updateCallCount, 0);
    });
  });

  group('Profil fotoğrafı ekran testleri', () {
    testWidgets('Fotoğraf bulunmadığında pati ikonu gösterilmeli', (
      tester,
    ) async {
      authRepository.createSession();

      await openApp(tester);

      expect(
        find.descendant(
          of: find.byTooltip('Profilim'),
          matching: find.byIcon(Icons.pets_rounded),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Ana ekrandaki profil ikonuna dokunulduğunda profil açılmalı', (
      tester,
    ) async {
      authRepository.createSession();

      await openApp(tester);

      await tester.tap(find.byTooltip('Profilim'));

      await tester.pumpAndSettle();

      expect(find.byType(ProfileScreen), findsOneWidget);
    });

    testWidgets('Fotoğraf seçildiğinde kaydetmeden yükleme yapılmamalı', (
      tester,
    ) async {
      authRepository.createSession();

      await provider.initialize();

      final bytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwC'
        'AAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ProfileScreen(
            authProvider: provider,
            onBack: () {},
            pickImage: () async {
              return XFile.fromData(
                bytes,
                name: 'avatar.png',
                mimeType: 'image/png',
              );
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.photo_camera_outlined));

      await tester.pumpAndSettle();

      expect(profileRepository.updateCallCount, 0);
      expect(provider.currentProfile?.avatarUrl, isNull);

      expect(
        find.byWidgetPredicate(
          (widget) => widget is Image && widget.image is MemoryImage,
        ),
        findsOneWidget,
      );

      final button = tester.widget<PrimaryButton>(find.byType(PrimaryButton));

      expect(button.onPressed, isNotNull);
    });
  });
}
