import 'package:flutter/material.dart';

import '../models/cours.dart';
import '../models/travail.dart';
import '../services/stockage_service.dart';

// Formulaire pour ajouter ou modifier un travail
class EcranFormulaireTravail extends StatefulWidget {
  final Travail? travail; // null = ajout, sinon modification

  const EcranFormulaireTravail({super.key, this.travail});

  @override
  State<EcranFormulaireTravail> createState() => _EcranFormulaireTravailState();
}

class _EcranFormulaireTravailState extends State<EcranFormulaireTravail> {
  final formKey = GlobalKey<FormState>();
  final titreController = TextEditingController();
  final consignesController = TextEditingController();
  List<Cours> listeCours = [];
  String? coursChoisi;
  DateTime dateLimite = DateTime.now().add(Duration(days: 7));
  String statut = 'À faire';

  final List<String> statuts = ['À faire', 'En cours', 'Terminé'];

  @override
  void initState() {
    super.initState();
    // Si on modifie un travail, on remplit les champs
    if (widget.travail != null) {
      titreController.text = widget.travail!.titre;
      consignesController.text = widget.travail!.consignes;
      coursChoisi = widget.travail!.coursId;
      dateLimite = widget.travail!.dateLimite;
      statut = widget.travail!.statut;
    }
    chargerCours();
  }

  Future<void> chargerCours() async {
    final cours = await StockageService.chargerCours();
    setState(() {
      listeCours = cours;
      if (coursChoisi == null && cours.isNotEmpty) coursChoisi = cours.first.id;
    });
  }

  Future<void> choisirDate() async {
    final resultat = await showDatePicker(
      context: context,
      initialDate: dateLimite,
      firstDate: DateTime(2026),
      lastDate: DateTime(2028),
    );
    if (resultat != null) {
      setState(() {
        dateLimite = resultat;
      });
    }
  }

  String formaterDate(DateTime d) {
    const mois = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ];
    return '${d.day} ${mois[d.month - 1]} ${d.year}';
  }

  void enregistrer() {
    if (formKey.currentState!.validate() && coursChoisi != null) {
      final travail = Travail(
        id:
            widget.travail?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        coursId: coursChoisi!,
        titre: titreController.text,
        consignes: consignesController.text,
        dateLimite: dateLimite,
        statut: statut,
      );
      // On renvoie le travail à l'écran précédent
      Navigator.pop(context, travail);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estModification = widget.travail != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          estModification ? 'Modifier le travail' : 'Ajouter un travail',
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Titre', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextFormField(
                controller: titreController,
                decoration: InputDecoration(hintText: 'Ex. : Atelier 04'),
                validator: (valeur) {
                  if (valeur == null || valeur.isEmpty) {
                    return 'Le titre est obligatoire';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              Text('Cours', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              DropdownButtonFormField<String>(
                key: ValueKey(coursChoisi),
                initialValue: coursChoisi,
                items: listeCours
                    .map(
                      (c) => DropdownMenuItem(value: c.id, child: Text(c.nom)),
                    )
                    .toList(),
                onChanged: (valeur) {
                  setState(() {
                    coursChoisi = valeur;
                  });
                },
              ),
              SizedBox(height: 16),

              Text('Consignes', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextFormField(
                controller: consignesController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Décris ce qu’il faut faire',
                ),
                validator: (valeur) {
                  if (valeur == null || valeur.isEmpty) {
                    return 'Les consignes sont obligatoires';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              Text(
                'Date limite',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: choisirDate,
                icon: Icon(Icons.calendar_today, size: 18),
                label: Text(formaterDate(dateLimite)),
              ),
              SizedBox(height: 16),

              Text('Statut', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: statut,
                items: statuts
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (valeur) {
                  setState(() {
                    statut = valeur!;
                  });
                },
              ),
              SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: enregistrer,
                  child: Text(
                    estModification ? 'Enregistrer' : 'Ajouter le travail',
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
