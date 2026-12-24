// P-1.1, P-1.3, P-3.5, P-4.2, P-5.7 - Uygulama başlangıcı

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'providers/auth_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/profile_repository.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/start_screen.dart';
import 'theme/app_theme.dart';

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

  @override
  void initState() {
    super.initState();

    _authProvider = AuthProvider(
      AuthRepository(widget.client),
      ProfileRepository(widget.client),
    );
  }

  @override
  void dispose() {
    _authProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthGate(authProvider: _authProvider);
  }
}
