import 'package:flutter/material.dart';

import '../models/cours.dart';
import '../models/objectif.dart';
import '../models/session.dart';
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
  List<Cours> listeCours = [];
  List<Session> listeSessions = [];

  @override
  void initState() {
    super.initState();
    chargerDonnees();
  }

  // Charge les données sauvegardées
  Future<void> chargerDonnees() async {
    final objectifs = await StockageService.chargerObjectifs();
    final travaux = await StockageService.chargerTravaux();
    final cours = await StockageService.chargerCours();
    final sessions = await StockageService.chargerSessions();
    setState(() {
      listeObjectifs = objectifs;
      listeTravaux = travaux;
      listeCours = cours;
      listeSessions = sessions;
    });
  }

  // Calcule le pourcentage d'objectifs terminés
  int calculerProgression() {
    if (listeObjectifs.isEmpty) return 0;
    int termines = listeObjectifs.where((o) => o.termine).length;
    return (termines * 100 / listeObjectifs.length).round();
  }

  // Retourne la prochaine session non terminée
  Session? prochaineSession() {
    final aVenir = listeSessions.where((s) => !s.terminee).toList();
    if (aVenir.isEmpty) return null;
    aVenir.sort((a, b) => a.date.compareTo(b.date));
    return aVenir.first;
  }

  // Trouve le nom d'un cours à partir de son id
  String nomDuCours(String coursId) {
    for (var c in listeCours) {
      if (c.id == coursId) return c.nom;
    }
    return 'Cours inconnu';
  }

  // Formate une heure comme dans le prototype (10 h 00)
  String formaterHeure(DateTime date) {
    String minutes = date.minute.toString().padLeft(2, '0');
    return '${date.hour} h $minutes';
  }

  @override
  Widget build(BuildContext context) {
    // Seulement les travaux qui ne sont pas terminés
    final tachesDuJour = listeTravaux
        .where((t) => t.statut != 'Terminé')
        .toList();
    final session = prochaineSession();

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

          // Prochain cours (carte violette comme dans le prototype)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppCouleurs.violet,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prochain cours',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                SizedBox(height: 6),
                if (session == null)
                  Text(
                    'Aucune session planifiée',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  )
                else ...[
                  Text(
                    nomDuCours(session.coursId),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${formaterHeure(session.date)} • ${session.duree} min • ${session.objectif}',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 14),

          // Recommandation du jour
          Text(
            tachesDuJour.isEmpty
                ? 'Recommandation du jour : planifie ta prochaine révision'
                : 'Recommandation du jour : ${tachesDuJour.first.titre}',
            style: TextStyle(
              color: AppCouleurs.gris,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../models/cours.dart';
import '../models/objectif.dart';
import '../models/session.dart';
import '../models/travail.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';
import '../widgets/barre_progression.dart';
import 'ecran_objectifs.dart';

class EcranAccueil extends StatefulWidget {
  const EcranAccueil({super.key});

  @override
  State<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends State<EcranAccueil> {
  List<Objectif> listeObjectifs = [];
  List<Travail> listeTravaux = [];
  List<Cours> listeCours = [];
  List<Session> listeSessions = [];

  @override
  void initState() {
    super.initState();
    chargerDonnees();
  }

  // Charge les données sauvegardées
  Future<void> chargerDonnees() async {
    final objectifs = await StockageService.chargerObjectifs();
    final travaux = await StockageService.chargerTravaux();
    final cours = await StockageService.chargerCours();
    final sessions = await StockageService.chargerSessions();
    setState(() {
      listeObjectifs = objectifs;
      listeTravaux = travaux;
      listeCours = cours;
      listeSessions = sessions;
    });
  }

  // Ouvre l'écran des objectifs puis recharge les données au retour
  Future<void> ouvrirObjectifs() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EcranObjectifs()),
    );
    chargerDonnees();
  }

  // Calcule le pourcentage d'objectifs terminés
  int calculerProgression() {
    if (listeObjectifs.isEmpty) return 0;
    int termines = listeObjectifs.where((o) => o.termine).length;
    return (termines * 100 / listeObjectifs.length).round();
  }

  // Retourne la prochaine session non terminée
  Session? prochaineSession() {
    final aVenir = listeSessions.where((s) => !s.terminee).toList();
    if (aVenir.isEmpty) return null;
    aVenir.sort((a, b) => a.date.compareTo(b.date));
    return aVenir.first;
  }

  // Trouve le nom d'un cours à partir de son id
  String nomDuCours(String coursId) {
    for (var c in listeCours) {
      if (c.id == coursId) return c.nom;
    }
    return 'Cours inconnu';
  }

  // Formate une heure comme dans le prototype (10 h 00)
  String formaterHeure(DateTime date) {
    String minutes = date.minute.toString().padLeft(2, '0');
    return '${date.hour} h $minutes';
  }

  @override
  Widget build(BuildContext context) {
    // Seulement les travaux qui ne sont pas terminés
    final tachesDuJour = listeTravaux.where((t) => t.statut != 'Terminé').toList();
    final session = prochaineSession();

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
                        Icon(Icons.radio_button_unchecked, size: 18, color: AppCouleurs.violet),
                        SizedBox(width: 8),
                        Text(travail.titre),
                        Spacer(),
                        Text(
                          travail.statut,
                          style: TextStyle(color: AppCouleurs.gris, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Progression de la semaine (ouvre Mes objectifs)
          Carte(
            onTap: ouvrirObjectifs,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Progression de la semaine',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    Text(
                      'Objectifs →',
                      style: TextStyle(color: AppCouleurs.violet, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                BarreProgression(pourcentage: calculerProgression()),
              ],
            ),
          ),

          // Prochain cours (carte violette comme dans le prototype)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppCouleurs.violet,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prochain cours',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                SizedBox(height: 6),
                if (session == null)
                  Text(
                    'Aucune session planifiée',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  )
                else ...[
                  Text(
                    nomDuCours(session.coursId),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '${formaterHeure(session.date)} • ${session.duree} min • ${session.objectif}',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: 14),

          // Recommandation du jour
          Text(
            tachesDuJour.isEmpty
                ? 'Recommandation du jour : planifie ta prochaine révision'
                : 'Recommandation du jour : ${tachesDuJour.first.titre}',
            style: TextStyle(color: AppCouleurs.gris, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}