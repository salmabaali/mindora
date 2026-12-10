import 'package:flutter/material.dart';

import '../models/cours.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';
import '../widgets/barre_progression.dart';

class EcranCours extends StatefulWidget {
  const EcranCours({super.key});

  @override
  State<EcranCours> createState() => _EcranCoursState();
}

class _EcranCoursState extends State<EcranCours> {
  List<Cours> listeCours = [];

  @override
  void initState() {
    super.initState();
    chargerCours();
  }

  Future<void> chargerCours() async {
    final cours = await StockageService.chargerCours();
    setState(() {
      listeCours = cours;
    });
  }

  // Calcule la progression moyenne de tous les cours
  int progressionMoyenne() {
    if (listeCours.isEmpty) return 0;
    int total = 0;
    for (var c in listeCours) {
      total += c.progression;
    }
    return (total / listeCours.length).round();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mes cours',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            '${listeCours.length} cours • Progression moyenne ${progressionMoyenne()} %',
            style: TextStyle(color: AppCouleurs.gris),
          ),
          SizedBox(height: 20),

          // Liste des cours
          Expanded(
            child: ListView.builder(
              itemCount: listeCours.length,
              itemBuilder: (context, index) {
                final cours = listeCours[index];
                return Carte(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cours.nom,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${cours.horaire} • ${cours.salle}',
                        style: TextStyle(color: AppCouleurs.gris, fontSize: 13),
                      ),
                      SizedBox(height: 12),
                      BarreProgression(pourcentage: cours.progression),
                      SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Continuer →',
                          style: TextStyle(
                            color: AppCouleurs.violet,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
