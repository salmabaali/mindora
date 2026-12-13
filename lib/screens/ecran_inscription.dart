import 'package:flutter/material.dart';

import '../models/utilisateur.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import 'navigation_principale.dart';

// Écran pour créer un compte
class EcranInscription extends StatefulWidget {
  const EcranInscription({super.key});

  @override
  State<EcranInscription> createState() => _EcranInscriptionState();
}

class _EcranInscriptionState extends State<EcranInscription> {
  final formKey = GlobalKey<FormState>();
  final nomController = TextEditingController();
  final courrielController = TextEditingController();
  final motDePasseController = TextEditingController();
  final confirmationController = TextEditingController();
  bool cacherMotDePasse = true;

  Future<void> creerCompte() async {
    if (formKey.currentState!.validate()) {
      final utilisateur = Utilisateur(
        nom: nomController.text.trim(),
        courriel: courrielController.text.trim(),
        motDePasse: motDePasseController.text,
      );
      await StockageService.sauvegarderUtilisateur(utilisateur);
      await StockageService.changerConnexion(true);

      if (!mounted) return;
      // On remplace l'écran pour ne pas revenir à l'inscription
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => NavigationPrincipale()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Créer un compte')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bienvenue sur MINDORA',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6),
              Text(
                'Crée ton compte pour organiser tes cours et tes travaux.',
                style: TextStyle(color: AppCouleurs.gris),
              ),
              SizedBox(height: 24),

              TextFormField(
                controller: nomController,
                decoration: InputDecoration(
                  hintText: 'Nom complet',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (valeur) {
                  if (valeur == null || valeur.trim().isEmpty) {
                    return 'Le nom est obligatoire';
                  }
                  return null;
                },
              ),
              SizedBox(height: 14),

              TextFormField(
                controller: courrielController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Courriel',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (valeur) {
                  if (valeur == null ||
                      !valeur.contains('@') ||
                      !valeur.contains('.')) {
                    return 'Entre un courriel valide';
                  }
                  return null;
                },
              ),
              SizedBox(height: 14),

              TextFormField(
                controller: motDePasseController,
                obscureText: cacherMotDePasse,
                decoration: InputDecoration(
                  hintText: 'Mot de passe',
                  prefixIcon: Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      cacherMotDePasse
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        cacherMotDePasse = !cacherMotDePasse;
                      });
                    },
                  ),
                ),
                validator: (valeur) {
                  if (valeur == null || valeur.length < 6) {
                    return 'Au moins 6 caractères';
                  }
                  return null;
                },
              ),
              SizedBox(height: 14),

              TextFormField(
                controller: confirmationController,
                obscureText: cacherMotDePasse,
                decoration: InputDecoration(
                  hintText: 'Confirmer le mot de passe',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: (valeur) {
                  if (valeur != motDePasseController.text) {
                    return 'Les mots de passe ne sont pas identiques';
                  }
                  return null;
                },
              ),
              SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: creerCompte,
                  child: Text('Créer mon compte'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
