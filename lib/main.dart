import 'package:flutter/material.dart';
import 'presentation/pages/auth_screen.dart';
import 'themes/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Folder Hider',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: const AuthScreen(),
    );
  }
}