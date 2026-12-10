import 'package:flutter/material.dart';

import '../theme/app_couleurs.dart';
import 'ecran_accueil.dart';
import 'ecran_cours.dart';
import 'ecran_calendrier.dart';
import 'ecran_profil.dart';

// Écran qui contient la barre de navigation du bas
class NavigationPrincipale extends StatefulWidget {
  const NavigationPrincipale({super.key});

  @override
  State<NavigationPrincipale> createState() => _NavigationPrincipaleState();
}

class _NavigationPrincipaleState extends State<NavigationPrincipale> {
  int indexSelectionne = 0;

  // Liste des écrans affichés selon l'onglet choisi
  final List<Widget> ecrans = [
    EcranAccueil(),
    EcranCours(),
    EcranCalendrier(),
    EcranProfil(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: ecrans[indexSelectionne]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: indexSelectionne,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppCouleurs.violet,
        unselectedItemColor: AppCouleurs.gris,
        onTap: (index) {
          setState(() {
            indexSelectionne = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Cours',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Calendrier',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
