// P-1.3 - Başlangıç ekranı

import 'package:flutter/material.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Text('PatiYuva'),
        ),
      ),
    );
  }
}