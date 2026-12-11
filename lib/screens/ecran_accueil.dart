import 'package:flutter/material.dart';

import '../models/cours.dart';
import '../models/session.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';
import 'ecran_planifier_session.dart';
import 'ecran_mode_etude.dart';

class EcranCalendrier extends StatefulWidget {
  const EcranCalendrier({super.key});

  @override
  State<EcranCalendrier> createState() => _EcranCalendrierState();
}

class _EcranCalendrierState extends State<EcranCalendrier> {
  List<Session> listeSessions = [];
  List<Cours> listeCours = [];
  DateTime moisAffiche = DateTime(DateTime.now().year, DateTime.now().month);

  final List<String> nomsMois = [
    'Janvier',
    'Février',
    'Mars',
    'Avril',
    'Mai',
    'Juin',
    'Juillet',
    'Août',
    'Septembre',
    'Octobre',
    'Novembre',
    'Décembre',
  ];

  @override
  void initState() {
    super.initState();
    chargerDonnees();
  }

  Future<void> chargerDonnees() async {
    final sessions = await StockageService.chargerSessions();
    final cours = await StockageService.chargerCours();
    setState(() {
      listeSessions = sessions;
      listeCours = cours;
    });
  }

  // Ouvre le formulaire et ajoute la nouvelle session
  Future<void> ajouterSession() async {
    final nouvelleSession = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EcranPlanifierSession()),
    );

    if (nouvelleSession != null) {
      setState(() {
        listeSessions.add(nouvelleSession);
      });
      await StockageService.sauvegarderSessions(listeSessions);

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Session planifiée')));
    }
  }

  // Ouvre le mode étude et marque la session comme terminée au retour
  Future<void> ouvrirModeEtude(Session session) async {
    final terminee = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EcranModeEtude(
          session: session,
          nomCours: nomDuCours(session.coursId),
        ),
      ),
    );

    if (terminee == true) {
      setState(() {
        session.terminee = true;
      });
      await StockageService.sauvegarderSessions(listeSessions);
    }
  }

  // Trouve le nom d'un cours à partir de son id
  String nomDuCours(String coursId) {
    for (var c in listeCours) {
      if (c.id == coursId) return c.nom;
    }
    return 'Cours supprimé';
  }

  // Vérifie si une session est prévue ce jour-là
  bool aUneSession(DateTime jour) {
    return listeSessions.any(
      (s) =>
          s.date.year == jour.year &&
          s.date.month == jour.month &&
          s.date.day == jour.day,
    );
  }

  void changerMois(int decalage) {
    setState(() {
      moisAffiche = DateTime(moisAffiche.year, moisAffiche.month + decalage);
    });
  }

  String formaterSession(Session s) {
    String minutes = s.date.minute.toString().padLeft(2, '0');
    return '${s.date.day}/${s.date.month} • ${s.date.hour} h $minutes';
  }

  // Construit la grille des jours du mois
  Widget grilleDuMois() {
    final premierJour = DateTime(moisAffiche.year, moisAffiche.month, 1);
    final nbJours = DateTime(moisAffiche.year, moisAffiche.month + 1, 0).day;
    final decalage = premierJour.weekday - 1; // lundi = 0
    final aujourdhui = DateTime.now();

    List<Widget> cases = [];
    for (var nom in ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim']) {
      cases.add(
        Center(
          child: Text(
            nom,
            style: TextStyle(color: AppCouleurs.gris, fontSize: 12),
          ),
        ),
      );
    }
    for (int i = 0; i < decalage; i++) {
      cases.add(SizedBox());
    }
    for (int jour = 1; jour <= nbJours; jour++) {
      final date = DateTime(moisAffiche.year, moisAffiche.month, jour);
      final estAujourdhui =
          date.year == aujourdhui.year &&
          date.month == aujourdhui.month &&
          date.day == aujourdhui.day;

      cases.add(
        Container(
          margin: EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: estAujourdhui ? AppCouleurs.violet : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$jour',
                style: TextStyle(
                  color: estAujourdhui ? Colors.white : AppCouleurs.texte,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (aUneSession(date))
                Container(
                  width: 5,
                  height: 5,
                  margin: EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: estAujourdhui ? Colors.white : AppCouleurs.violet,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      children: cases,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Sessions triées par date
    final sessionsTriees = List<Session>.from(listeSessions);
    sessionsTriees.sort((a, b) => a.date.compareTo(b.date));

    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Mon calendrier',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton(
                onPressed: ajouterSession,
                child: Text('+ Ajouter'),
              ),
            ],
          ),
          SizedBox(height: 16),

          // Calendrier du mois
          Carte(
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.chevron_left),
                      onPressed: () => changerMois(-1),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          '${nomsMois[moisAffiche.month - 1]} ${moisAffiche.year}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.chevron_right),
                      onPressed: () => changerMois(1),
                    ),
                  ],
                ),
                grilleDuMois(),
              ],
            ),
          ),

          // Prochains événements
          Text(
            'Prochains événements',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          if (sessionsTriees.isEmpty)
            Text(
              'Aucune session planifiée',
              style: TextStyle(color: AppCouleurs.gris),
            ),
          for (var session in sessionsTriees)
            Carte(
              onTap: () => ouvrirModeEtude(session),
              child: Row(
                children: [
                  Icon(
                    session.terminee ? Icons.check_circle : Icons.event_note,
                    color: session.terminee ? Colors.green : AppCouleurs.violet,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nomDuCours(session.coursId),
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 2),
                        Text(
                          '${formaterSession(session)} • ${session.duree} min • ${session.objectif}',
                          style: TextStyle(
                            color: AppCouleurs.gris,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppCouleurs.gris),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
