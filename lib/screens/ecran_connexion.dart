import 'package:flutter/material.dart';

import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import 'navigation_principale.dart';
import 'ecran_inscription.dart';

// Écran de connexion de l'application
class EcranConnexion extends StatefulWidget {
  const EcranConnexion({super.key});

  @override
  State<EcranConnexion> createState() => _EcranConnexionState();
}

class _EcranConnexionState extends State<EcranConnexion> {
  final formKey = GlobalKey<FormState>();
  final courrielController = TextEditingController();
  final motDePasseController = TextEditingController();
  bool cacherMotDePasse = true;
  String messageErreur = '';

  // Compare les informations avec le compte sauvegardé
  Future<void> seConnecter() async {
    if (!formKey.currentState!.validate()) return;

    final utilisateur = await StockageService.chargerUtilisateur();

    if (utilisateur != null &&
        utilisateur.courriel == courrielController.text.trim() &&
        utilisateur.motDePasse == motDePasseController.text) {
      await StockageService.changerConnexion(true);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => NavigationPrincipale()),
      );
    } else {
      setState(() {
        messageErreur = 'Courriel ou mot de passe incorrect';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  // Logo
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppCouleurs.violet,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Icon(
                      Icons.school_outlined,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'MINDORA',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppCouleurs.violet,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Organise tes études, un objectif à la fois.',
                    style: TextStyle(color: AppCouleurs.gris),
                  ),
                  SizedBox(height: 32),

                  TextFormField(
                    controller: courrielController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'Courriel',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (valeur) {
                      if (valeur == null || valeur.trim().isEmpty) {
                        return 'Entre ton courriel';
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
                      if (valeur == null || valeur.isEmpty) {
                        return 'Entre ton mot de passe';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 10),

                  if (messageErreur.isNotEmpty)
                    Text(messageErreur, style: TextStyle(color: Colors.red)),
                  SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: seConnecter,
                      child: Text('Se connecter'),
                    ),
                  ),
                  SizedBox(height: 12),

                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EcranInscription(),
                        ),
                      );
                    },
                    child: Text('Pas de compte ? Créer un compte'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
