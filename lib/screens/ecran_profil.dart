import 'package:flutter/material.dart';

import '../models/utilisateur.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';
import 'ecran_travaux.dart';
import 'ecran_objectifs.dart';
import 'ecran_modifier_profil.dart';
import 'ecran_connexion.dart';

class EcranProfil extends StatefulWidget {
  const EcranProfil({super.key});

  @override
  State<EcranProfil> createState() => _EcranProfilState();
}

class _EcranProfilState extends State<EcranProfil> {
  Utilisateur? utilisateur;
  int nbCours = 0;
  int nbTravauxTermines = 0;
  int nbObjectifs = 0;

  @override
  void initState() {
    super.initState();
    chargerDonnees();
  }

  Future<void> chargerDonnees() async {
    final user = await StockageService.chargerUtilisateur();
    final cours = await StockageService.chargerCours();
    final travaux = await StockageService.chargerTravaux();
    final objectifs = await StockageService.chargerObjectifs();
    setState(() {
      utilisateur = user;
      nbCours = cours.length;
      nbTravauxTermines = travaux.where((t) => t.statut == 'Terminé').length;
      nbObjectifs = objectifs.length;
    });
  }

  // Ouvre un écran puis recharge les statistiques au retour
  Future<void> ouvrir(Widget ecran) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ecran),
    );
    chargerDonnees();
  }

  // Ouvre le formulaire de modification du profil
  void modifierProfil() {
    if (utilisateur == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Aucun compte trouvé')));
      return;
    }
    ouvrir(EcranModifierProfil(utilisateur: utilisateur!));
  }

  // Demande une confirmation puis revient à l'écran de connexion
  Future<void> seDeconnecter() async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Se déconnecter'),
        content: Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Se déconnecter', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmation == true) {
      await StockageService.changerConnexion(false);

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => EcranConnexion()),
        (route) => false,
      );
    }
  }

  // Initiales du nom pour l'avatar (ex. : Salma Baali -> SB)
  String initiales(String nom) {
    final mots = nom.trim().split(' ').where((m) => m.isNotEmpty).toList();
    if (mots.isEmpty) return '?';
    if (mots.length == 1) return mots[0][0].toUpperCase();
    return (mots[0][0] + mots[1][0]).toUpperCase();
  }

  // Petite case de statistique
  Widget statistique(String valeur, String texte) {
    return Expanded(
      child: Column(
        children: [
          Text(
            valeur,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppCouleurs.violet,
            ),
          ),
          SizedBox(height: 4),
          Text(texte, style: TextStyle(color: AppCouleurs.gris, fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nom = utilisateur?.nom ?? 'Étudiante';
    final courriel = utilisateur?.courriel ?? '';

    return SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Mon profil',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(height: 20),

          // Avatar et informations
          CircleAvatar(
            radius: 42,
            backgroundColor: AppCouleurs.violet,
            child: Text(
              initiales(nom),
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 12),
          Text(
            nom,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Text(courriel, style: TextStyle(color: AppCouleurs.gris)),
          SizedBox(height: 4),
          Text(
            utilisateur?.role ?? 'Étudiante',
            style: TextStyle(
              color: AppCouleurs.violet,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: modifierProfil,
            icon: Icon(Icons.edit_outlined),
            label: Text('Modifier le profil'),
          ),
          SizedBox(height: 20),

          // Statistiques
          Carte(
            child: Row(
              children: [
                statistique('$nbCours', 'Cours'),
                statistique('$nbTravauxTermines', 'Travaux terminés'),
                statistique('$nbObjectifs', 'Objectifs'),
              ],
            ),
          ),

          // Raccourcis
          Carte(
            onTap: () => ouvrir(EcranTravaux()),
            child: Row(
              children: [
                Icon(Icons.assignment_outlined, color: AppCouleurs.violet),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Mes travaux',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.chevron_right, color: AppCouleurs.gris),
              ],
            ),
          ),
          Carte(
            onTap: () => ouvrir(EcranObjectifs()),
            child: Row(
              children: [
                Icon(Icons.flag_outlined, color: AppCouleurs.violet),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Mes objectifs',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.chevron_right, color: AppCouleurs.gris),
              ],
            ),
          ),

          // Déconnexion
          Carte(
            onTap: seDeconnecter,
            child: Row(
              children: [
                Icon(Icons.logout, color: Colors.red),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Se déconnecter',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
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
