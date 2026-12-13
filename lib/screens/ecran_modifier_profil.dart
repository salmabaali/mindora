import 'package:flutter/material.dart';

import '../models/utilisateur.dart';
import '../services/stockage_service.dart';

// Formulaire pour modifier le nom et le courriel de l'utilisateur
class EcranModifierProfil extends StatefulWidget {
  final Utilisateur utilisateur;

  const EcranModifierProfil({super.key, required this.utilisateur});

  @override
  State<EcranModifierProfil> createState() => _EcranModifierProfilState();
}

class _EcranModifierProfilState extends State<EcranModifierProfil> {
  final formKey = GlobalKey<FormState>();
  final nomController = TextEditingController();
  final courrielController = TextEditingController();

  @override
  void initState() {
    super.initState();
    nomController.text = widget.utilisateur.nom;
    courrielController.text = widget.utilisateur.courriel;
  }

  Future<void> enregistrer() async {
    if (formKey.currentState!.validate()) {
      final utilisateurModifie = Utilisateur(
        nom: nomController.text.trim(),
        courriel: courrielController.text.trim(),
        motDePasse: widget.utilisateur.motDePasse,
        role: widget.utilisateur.role,
      );
      await StockageService.sauvegarderUtilisateur(utilisateurModifie);

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Profil modifié')));
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Modifier le profil')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nom complet',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: nomController,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (valeur) {
                  if (valeur == null || valeur.trim().isEmpty) {
                    return 'Le nom est obligatoire';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              Text('Courriel', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextFormField(
                controller: courrielController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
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
              SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: enregistrer,
                  child: Text('Enregistrer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

