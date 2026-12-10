import 'package:flutter/material.dart';

import '../models/objectif.dart';
import '../models/travail.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';
import '../widgets/barre_progression.dart';

class EcranAccueil extends StatefulWidget {
  const EcranAccueil({super.key});

  @override
  State<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends State<EcranAccueil> {
  List<Objectif> listeObjectifs = [];
  List<Travail> listeTravaux = [];

  @override
  void initState() {
    super.initState();
    chargerDonnees();
  }

  // Charge les données sauvegardées
  Future<void> chargerDonnees() async {
    final objectifs = await StockageService.chargerObjectifs();
    final travaux = await StockageService.chargerTravaux();
    setState(() {
      listeObjectifs = objectifs;
      listeTravaux = travaux;
    });
  }

  // Calcule le pourcentage d'objectifs terminés
  int calculerProgression() {
    if (listeObjectifs.isEmpty) return 0;
    int termines = listeObjectifs.where((o) => o.termine).length;
    return (termines * 100 / listeObjectifs.length).round();
  }

  @override
  Widget build(BuildContext context) {
    // Seulement les travaux qui ne sont pas terminés
    final tachesDuJour = listeTravaux
        .where((t) => t.statut != 'Terminé')
        .toList();

    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MINDORA',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppCouleurs.violet,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: 20),
          Text(
            'Bonjour ! 👋\nPrête à organiser ta journée ?',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 6),
          Text(
            'Avance à ton rythme, un objectif à la fois.',
            style: TextStyle(color: AppCouleurs.gris),
          ),
          SizedBox(height: 24),

          // Tâches du jour
          Carte(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tâches du jour',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 10),
                if (tachesDuJour.isEmpty)
                  Text(
                    'Aucune tâche pour aujourd’hui 🎉',
                    style: TextStyle(color: AppCouleurs.gris),
                  ),
                for (var travail in tachesDuJour)
                  Padding(
                    padding: EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Icon(
                          Icons.radio_button_unchecked,
                          size: 18,
                          color: AppCouleurs.violet,
                        ),
                        SizedBox(width: 8),
                        Text(travail.titre),
                        Spacer(),
                        Text(
                          travail.statut,
                          style: TextStyle(
                            color: AppCouleurs.gris,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Progression de la semaine
          Carte(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progression de la semaine',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 12),
                BarreProgression(pourcentage: calculerProgression()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
