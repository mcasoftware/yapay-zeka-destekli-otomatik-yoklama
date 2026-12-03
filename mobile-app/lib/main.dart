import 'package:flutter/material.dart';
import 'screens/auth_start_screen.dart';

void main() {
  runApp(const YoklamaApp());
}

class YoklamaApp extends StatelessWidget {
  const YoklamaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'YoklamaAI',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      ),
      home: const AuthStartScreen(),
    );
  }
} 