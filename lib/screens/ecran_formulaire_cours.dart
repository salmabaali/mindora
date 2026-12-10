import 'package:flutter/material.dart';

import '../models/cours.dart';
import '../theme/app_couleurs.dart';

// Formulaire pour ajouter ou modifier un cours
class EcranFormulaireCours extends StatefulWidget {
  final Cours? cours; // null = ajout, sinon modification

  const EcranFormulaireCours({super.key, this.cours});

  @override
  State<EcranFormulaireCours> createState() => _EcranFormulaireCoursState();
}

class _EcranFormulaireCoursState extends State<EcranFormulaireCours> {
  final formKey = GlobalKey<FormState>();
  final nomController = TextEditingController();
  final horaireController = TextEditingController();
  final salleController = TextEditingController();
  double progression = 0;

  @override
  void initState() {
    super.initState();
    // Si on modifie un cours, on remplit les champs
    if (widget.cours != null) {
      nomController.text = widget.cours!.nom;
      horaireController.text = widget.cours!.horaire;
      salleController.text = widget.cours!.salle;
      progression = widget.cours!.progression.toDouble();
    }
  }

  void enregistrer() {
    if (formKey.currentState!.validate()) {
      final cours = Cours(
        id:
            widget.cours?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        nom: nomController.text,
        horaire: horaireController.text,
        salle: salleController.text,
        progression: progression.round(),
      );
      // On renvoie le cours à l'écran précédent
      Navigator.pop(context, cours);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estModification = widget.cours != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(estModification ? 'Modifier le cours' : 'Ajouter un cours'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nom du cours',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: nomController,
                decoration: InputDecoration(
                  hintText: 'Ex. : Développement d’applications',
                ),
                validator: (valeur) {
                  if (valeur == null || valeur.isEmpty) {
                    return 'Le nom du cours est obligatoire';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              Text('Horaire', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextFormField(
                controller: horaireController,
                decoration: InputDecoration(hintText: 'Ex. : 10 h 00'),
                validator: (valeur) {
                  if (valeur == null || valeur.isEmpty) {
                    return 'L’horaire est obligatoire';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              Text('Salle', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextFormField(
                controller: salleController,
                decoration: InputDecoration(
                  hintText: 'Ex. : Salle informatique',
                ),
                validator: (valeur) {
                  if (valeur == null || valeur.isEmpty) {
                    return 'La salle est obligatoire';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              Text(
                'Progression : ${progression.round()} %',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Slider(
                value: progression,
                min: 0,
                max: 100,
                divisions: 20,
                activeColor: AppCouleurs.violet,
                onChanged: (valeur) {
                  setState(() {
                    progression = valeur;
                  });
                },
              ),
              SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: enregistrer,
                  child: Text(
                    estModification ? 'Enregistrer' : 'Ajouter le cours',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
