// P-1.1, P-1.3 - Uygulama başlangıcı

import 'package:flutter/material.dart';
import 'screens/start_screen.dart';

void main() {
  runApp(const PatiYuvaApp());
}

class PatiYuvaApp extends StatelessWidget {
  const PatiYuvaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PatiYuva',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: const StartScreen(),
    );
  }
}