import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/navigation_principale.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MINDORA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: NavigationPrincipale(),
    );
  }
}