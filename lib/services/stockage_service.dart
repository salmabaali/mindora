import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cours.dart';
import '../models/travail.dart';
import '../models/session.dart';
import '../models/objectif.dart';

// Service qui sauvegarde et charge les données de l'application
class StockageService {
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
