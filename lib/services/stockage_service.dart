import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cours.dart';
import '../models/travail.dart';
import '../models/session.dart';
import '../models/objectif.dart';
import '../models/utilisateur.dart';

// Service qui sauvegarde et charge les données de l'application
class StockageService {
  // ----- Données de départ -----

  // Ajoute des exemples la première fois que l'application est ouverte
  static Future<void> initialiserDonnees() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('donneesInitialisees') == true) return;

    await sauvegarderUtilisateur(
      Utilisateur(
        nom: 'Salma Baali',
        courriel: 'salma@gmail.com',
        motDePasse: '123456',
      ),
    );

    await sauvegarderCours([
      Cours(
        id: 'c1',
        nom: 'Développement d’applications',
        horaire: '10 h 00',
        salle: 'Salle informatique',
        progression: 65,
      ),
      Cours(
        id: 'c2',
        nom: 'Réseaux informatiques',
        horaire: '13 h 00',
        salle: 'Local 2010',
        progression: 75,
      ),
      Cours(
        id: 'c3',
        nom: 'Bases de données',
        horaire: '15 h 00',
        salle: 'Local 1105',
        progression: 40,
      ),
    ]);

    await sauvegarderTravaux([
      Travail(
        id: 't1',
        coursId: 'c1',
        titre: 'Atelier 01',
        consignes: 'Créer une première application Flutter.',
        dateLimite: DateTime(2026, 12, 5),
        statut: 'Terminé',
      ),
      Travail(
        id: 't2',
        coursId: 'c1',
        titre: 'Atelier 02',
        consignes: 'Lire les consignes, créer le prototype et le remettre.',
        dateLimite: DateTime(2026, 12, 15),
        statut: 'En cours',
      ),
      Travail(
        id: 't3',
        coursId: 'c1',
        titre: 'Atelier 03',
        consignes: 'Développer les écrans principaux.',
        dateLimite: DateTime(2026, 12, 20),
      ),
    ]);

    await sauvegarderSessions([
      Session(
        id: 's1',
        coursId: 'c1',
        date: DateTime(2026, 12, 14, 10, 0),
        duree: 60,
        objectif: 'Réviser',
      ),
    ]);

    await sauvegarderObjectifs([
      Objectif(
        id: 'o1',
        titre: 'Réviser le chapitre 1',
        echeance: DateTime(2026, 12, 12),
        termine: true,
      ),
      Objectif(
        id: 'o2',
        titre: 'Terminer l’atelier 01',
        echeance: DateTime(2026, 12, 13),
        termine: true,
      ),
      Objectif(
        id: 'o3',
        titre: 'Terminer l’atelier 02',
        echeance: DateTime(2026, 12, 15),
      ),
    ]);

    await prefs.setBool('donneesInitialisees', true);
  }

  // ----- Utilisateur -----

  static Future<Utilisateur?> chargerUtilisateur() async {
    final prefs = await SharedPreferences.getInstance();
    final texte = prefs.getString('utilisateur');
    if (texte == null) return null;
    return Utilisateur.fromMap(jsonDecode(texte));
  }

  static Future<void> sauvegarderUtilisateur(Utilisateur utilisateur) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('utilisateur', jsonEncode(utilisateur.toMap()));
  }

  // Garde en mémoire si l'utilisateur est connecté
  static Future<bool> estConnecte() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('connecte') ?? false;
  }

  static Future<void> changerConnexion(bool connecte) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('connecte', connecte);
  }

  // ----- Cours -----

  static Future<List<Cours>> chargerCours() async {
    final prefs = await SharedPreferences.getInstance();
    final texte = prefs.getString('cours');
    if (texte == null) return [];

    final List liste = jsonDecode(texte);
    return liste.map((e) => Cours.fromMap(e)).toList();
  }

  static Future<void> sauvegarderCours(List<Cours> listeCours) async {
    final prefs = await SharedPreferences.getInstance();
    final texte = jsonEncode(listeCours.map((c) => c.toMap()).toList());
    await prefs.setString('cours', texte);
  }

  // ----- Travaux -----

  static Future<List<Travail>> chargerTravaux() async {
    final prefs = await SharedPreferences.getInstance();
    final texte = prefs.getString('travaux');
    if (texte == null) return [];

    final List liste = jsonDecode(texte);
    return liste.map((e) => Travail.fromMap(e)).toList();
  }

  static Future<void> sauvegarderTravaux(List<Travail> listeTravaux) async {
    final prefs = await SharedPreferences.getInstance();
    final texte = jsonEncode(listeTravaux.map((t) => t.toMap()).toList());
    await prefs.setString('travaux', texte);
  }

  // ----- Sessions -----

  static Future<List<Session>> chargerSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final texte = prefs.getString('sessions');
    if (texte == null) return [];

    final List liste = jsonDecode(texte);
    return liste.map((e) => Session.fromMap(e)).toList();
  }

  static Future<void> sauvegarderSessions(List<Session> listeSessions) async {
    final prefs = await SharedPreferences.getInstance();
    final texte = jsonEncode(listeSessions.map((s) => s.toMap()).toList());
    await prefs.setString('sessions', texte);
  }

  // ----- Objectifs -----

  static Future<List<Objectif>> chargerObjectifs() async {
    final prefs = await SharedPreferences.getInstance();
    final texte = prefs.getString('objectifs');
    if (texte == null) return [];

    final List liste = jsonDecode(texte);
    return liste.map((e) => Objectif.fromMap(e)).toList();
  }

  static Future<void> sauvegarderObjectifs(
    List<Objectif> listeObjectifs,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final texte = jsonEncode(listeObjectifs.map((o) => o.toMap()).toList());
    await prefs.setString('objectifs', texte);
  }
}
