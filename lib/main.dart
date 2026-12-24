// P-1.1, P-1.3, P-3.5, P-4.2 - Uygulama başlangıcı ve tema

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'screens/start_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SupabaseConfig.validate();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );

  runApp(const PatiYuvaApp());
}

class PatiYuvaApp extends StatelessWidget {
  const PatiYuvaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PatiYuva',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const StartScreen(),
    );
  }
}
