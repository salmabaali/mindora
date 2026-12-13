import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'screens/navigation_principale.dart';
import 'screens/ecran_connexion.dart';
import 'services/stockage_service.dart';

void main() async {
  // Nécessaire avant d'utiliser shared_preferences
  WidgetsFlutterBinding.ensureInitialized();

  // Crée les données d'exemple au premier lancement
  await StockageService.initialiserDonnees();

  // Vérifie si l'utilisateur est déjà connecté
  final connecte = await StockageService.estConnecte();

  runApp(MainApp(connecte: connecte));
}

class MainApp extends StatelessWidget {
  final bool connecte;

  const MainApp({super.key, required this.connecte});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MINDORA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: connecte ? NavigationPrincipale() : EcranConnexion(),
    );
  }
}
