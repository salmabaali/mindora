import 'package:flutter/material.dart';

import '../models/objectif.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';
import '../widgets/barre_progression.dart';

// Écran qui affiche les objectifs de la semaine
class EcranObjectifs extends StatefulWidget {
  const EcranObjectifs({super.key});

  @override
  State<EcranObjectifs> createState() => _EcranObjectifsState();
}

class _EcranObjectifsState extends State<EcranObjectifs> {
  List<Objectif> listeObjectifs = [];

  @override
  void initState() {
    super.initState();
    chargerObjectifs();
  }

  Future<void> chargerObjectifs() async {
    final objectifs = await StockageService.chargerObjectifs();
    setState(() {
      listeObjectifs = objectifs;
    });
  }

  // Coche ou décoche un objectif
  Future<void> changerEtat(Objectif objectif, bool termine) async {
    setState(() {
      objectif.termine = termine;
    });
    await StockageService.sauvegarderObjectifs(listeObjectifs);
  }

  int nombreTermines() {
    return listeObjectifs.where((o) => o.termine).length;
  }

  int progression() {
    if (listeObjectifs.isEmpty) return 0;
    return (nombreTermines() * 100 / listeObjectifs.length).round();
  }

  String formaterDate(DateTime d) {
    const mois = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ];
    return '${d.day} ${mois[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mes objectifs')),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // Résumé de la semaine
          Carte(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Semaine', style: TextStyle(color: AppCouleurs.gris)),
                SizedBox(height: 4),
                Text(
                  '${listeObjectifs.length} objectifs • ${nombreTermines()} terminés',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),
                BarreProgression(pourcentage: progression()),
              ],
            ),
          ),
          SizedBox(height: 6),

          Text(
            'Liste des objectifs',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          if (listeObjectifs.isEmpty)
            Text(
              'Aucun objectif pour le moment',
              style: TextStyle(color: AppCouleurs.gris),
            ),

          // Liste des objectifs
          for (var objectif in listeObjectifs)
            Carte(
              child: Row(
                children: [
                  Checkbox(
                    value: objectif.termine,
                    activeColor: AppCouleurs.violet,
                    onChanged: (valeur) => changerEtat(objectif, valeur!),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          objectif.titre,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            decoration: objectif.termine
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Échéance : ${formaterDate(objectif.echeance)}',
                          style: TextStyle(
                            color: AppCouleurs.gris,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    objectif.termine ? 'Terminé' : 'À terminer',
                    style: TextStyle(
                      color: objectif.termine
                          ? Colors.green
                          : AppCouleurs.violet,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
