import 'package:flutter/material.dart';

import '../models/cours.dart';
import '../models/session.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';

// Formulaire pour planifier une session d'étude
class EcranPlanifierSession extends StatefulWidget {
  const EcranPlanifierSession({super.key});

  @override
  State<EcranPlanifierSession> createState() => _EcranPlanifierSessionState();
}

class _EcranPlanifierSessionState extends State<EcranPlanifierSession> {
  List<Cours> listeCours = [];
  String? coursChoisi;
  DateTime date = DateTime.now();
  TimeOfDay heure = TimeOfDay(hour: 10, minute: 0);
  int duree = 60;
  String objectif = 'Réviser';

  final List<int> durees = [15, 30, 45, 60, 90, 120];
  final List<String> objectifs = [
    'Réviser',
    'Faire des exercices',
    'Lire le chapitre',
    'Préparer un examen',
  ];

  @override
  void initState() {
    super.initState();
    chargerCours();
  }

  Future<void> chargerCours() async {
    final cours = await StockageService.chargerCours();
    setState(() {
      listeCours = cours;
      if (cours.isNotEmpty) coursChoisi = cours.first.id;
    });
  }

  // Ouvre le calendrier pour choisir la date
  Future<void> choisirDate() async {
    final resultat = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2026),
      lastDate: DateTime(2028),
    );
    if (resultat != null) {
      setState(() {
        date = resultat;
      });
    }
  }

  // Ouvre l'horloge pour choisir l'heure
  Future<void> choisirHeure() async {
    final resultat = await showTimePicker(context: context, initialTime: heure);
    if (resultat != null) {
      setState(() {
        heure = resultat;
      });
    }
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
    return '${d.day} ${mois[d.month - 1]} ${d.year}';
  }

  String formaterHeure(TimeOfDay h) {
    return '${h.hour} h ${h.minute.toString().padLeft(2, '0')}';
  }

  // Affiche la durée en minutes ou en heures
  String formaterDuree(int d) {
    if (d < 60) return '$d min';
    if (d % 60 == 0) return '${d ~/ 60} h';
    return '${d ~/ 60} h ${d % 60}';
  }

  void planifier() {
    if (coursChoisi == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Ajoute d’abord un cours')));
      return;
    }

    final session = Session(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      coursId: coursChoisi!,
      date: DateTime(date.year, date.month, date.day, heure.hour, heure.minute),
      duree: duree,
      objectif: objectif,
    );
    // On renvoie la session à l'écran précédent
    Navigator.pop(context, session);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Planifier une session')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Choix du cours
            Text('Cours', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey(coursChoisi),
              initialValue: coursChoisi,
              items: listeCours
                  .map((c) => DropdownMenuItem(value: c.id, child: Text(c.nom)))
                  .toList(),
              onChanged: (valeur) {
                setState(() {
                  coursChoisi = valeur;
                });
              },
            ),
            SizedBox(height: 16),

            // Date et heure
            Carte(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Date', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: choisirDate,
                          icon: Icon(Icons.calendar_today, size: 18),
                          label: Text(formaterDate(date)),
                        ),
                      ),
                      SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: choisirHeure,
                        icon: Icon(Icons.access_time, size: 18),
                        label: Text(formaterHeure(heure)),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Durée
            Carte(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Durée', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: durees.map((d) {
                      return ChoiceChip(
                        label: Text(formaterDuree(d)),
                        selected: duree == d,
                        selectedColor: AppCouleurs.violetClair,
                        onSelected: (_) {
                          setState(() {
                            duree = d;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // Objectif
            Carte(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Objectif',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: objectif,
                    items: objectifs
                        .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                        .toList(),
                    onChanged: (valeur) {
                      setState(() {
                        objectif = valeur!;
                      });
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: planifier,
                child: Text('Planifier →'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
