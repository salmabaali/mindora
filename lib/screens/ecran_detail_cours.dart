import 'package:flutter/material.dart';

import '../models/cours.dart';
import '../models/travail.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';
import '../widgets/barre_progression.dart';
import 'ecran_travaux.dart';
import 'ecran_detail_travail.dart';

// Écran qui affiche le détail d'un cours
class EcranDetailCours extends StatefulWidget {
  final Cours cours;

  const EcranDetailCours({super.key, required this.cours});

  @override
  State<EcranDetailCours> createState() => _EcranDetailCoursState();
}

class _EcranDetailCoursState extends State<EcranDetailCours> {
  List<Travail> travauxDuCours = [];

  @override
  void initState() {
    super.initState();
    chargerTravaux();
  }

  // Charge seulement les travaux de ce cours
  Future<void> chargerTravaux() async {
    final travaux = await StockageService.chargerTravaux();
    setState(() {
      travauxDuCours = travaux
          .where((t) => t.coursId == widget.cours.id)
          .toList();
    });
  }

  // Ouvre l'écran de tous les travaux
  Future<void> ouvrirTravaux() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EcranTravaux()),
    );
    chargerTravaux();
  }

  // Ouvre le détail d'un travail
  Future<void> ouvrirDetailTravail(Travail travail) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EcranDetailTravail(travail: travail),
      ),
    );
    chargerTravaux();
  }

  @override
  Widget build(BuildContext context) {
    final cours = widget.cours;

    return Scaffold(
      appBar: AppBar(title: Text('Détail du cours')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Informations du cours
            Carte(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cours.nom,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${cours.horaire} • ${cours.salle}',
                    style: TextStyle(color: AppCouleurs.gris),
                  ),
                  SizedBox(height: 14),
                  BarreProgression(pourcentage: cours.progression),
                ],
              ),
            ),

            // Chapitres
            Text(
              'Chapitres',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Carte(
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: AppCouleurs.violet),
                  SizedBox(width: 10),
                  Text('Chapitre 1'),
                ],
              ),
            ),
            Carte(
              child: Row(
                children: [
                  Icon(Icons.radio_button_unchecked, color: AppCouleurs.violet),
                  SizedBox(width: 10),
                  Text('Chapitre 2'),
                ],
              ),
            ),
            SizedBox(height: 10),

            // Travaux du cours
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Mes travaux',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                TextButton(
                  onPressed: ouvrirTravaux,
                  child: Text('Tous les travaux →'),
                ),
              ],
            ),
            SizedBox(height: 6),
            if (travauxDuCours.isEmpty)
              Text(
                'Aucun travail pour ce cours',
                style: TextStyle(color: AppCouleurs.gris),
              ),
            for (var travail in travauxDuCours)
              Carte(
                onTap: () => ouvrirDetailTravail(travail),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        travail.titre,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      travail.statut,
                      style: TextStyle(color: AppCouleurs.gris, fontSize: 13),
                    ),
                    SizedBox(width: 6),
                    Icon(Icons.chevron_right, color: AppCouleurs.gris),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
