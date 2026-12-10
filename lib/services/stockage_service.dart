import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cours.dart';
import '../models/travail.dart';

// Service qui sauvegarde et charge les données de l'application
class StockageService {
  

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
}
