// P-1.1, P-1.3, P-3.5, P-4.2, P-5.7, P-6.5
// Uygulama başlangıcı ve bağımlılık yönetimi

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'providers/auth_provider.dart';
import 'repositories/animal_repository.dart';
import 'repositories/favorite_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/profile_repository.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/start_screen.dart';
import 'theme/app_theme.dart';
import 'repositories/shelter_repository.dart';
import 'repositories/animal_photo_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SupabaseConfig.validate();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  final client = Supabase.instance.client;

  runApp(PatiYuvaApp(client: client));
}

class PatiYuvaApp extends StatelessWidget {
  final SupabaseClient? client;

  const PatiYuvaApp({super.key, this.client});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PatiYuva',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: client == null ? const StartScreen() : _AuthRoot(client: client!),
    );
  }
}

class _AuthRoot extends StatefulWidget {
  final SupabaseClient client;

  const _AuthRoot({required this.client});

  @override
  State<_AuthRoot> createState() => _AuthRootState();
}

class _AuthRootState extends State<_AuthRoot> {
  late final AuthProvider _authProvider;
  late final AnimalRepository _animalRepository;

  // P-7.4 - Favori veri erişimi
  late final FavoriteRepository _favoriteRepository;
  late final ShelterRepository _shelterRepository;
  late final AnimalPhotoRepository _animalPhotoRepository;

  @override
  void initState() {
    super.initState();

    _authProvider = AuthProvider(
      AuthRepository(widget.client),
      ProfileRepository(widget.client),
    );

    _animalRepository = AnimalRepository(widget.client);

    _favoriteRepository = FavoriteRepository(widget.client);
    _shelterRepository = ShelterRepository(widget.client);
    _animalPhotoRepository = AnimalPhotoRepository(
      widget.client,
      _animalRepository,
    );
  }

  @override
  void dispose() {
    _authProvider.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthGate(
      authProvider: _authProvider,
      animalRepository: _animalRepository,
      favoriteRepository: _favoriteRepository,
      shelterRepository: _shelterRepository,
      animalPhotoRepository: _animalPhotoRepository,
    );
  }
}
