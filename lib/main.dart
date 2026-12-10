import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'screens/navigation_principale.dart';
import 'services/stockage_service.dart';

void main() async {
  // Nécessaire avant d'utiliser shared_preferences
  WidgetsFlutterBinding.ensureInitialized();

  // Crée les données d'exemple au premier lancement
  await StockageService.initialiserDonnees();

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
