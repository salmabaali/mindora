import 'package:flutter/material.dart';

import '../models/objectif.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';
import '../widgets/barre_progression.dart';

// Écran qui affiche les objectifs de la semaine
class EcranObjectifs extends StatefulWidget {
  const EcranObjectifs({super.key});

  @override
  State<EcranObjectifs> createState() => _EcranObjectifsState();
}

class _EcranObjectifsState extends State<EcranObjectifs> {
  List<Objectif> listeObjectifs = [];

  @override
  void initState() {
    super.initState();
    chargerObjectifs();
  }

  Future<void> chargerObjectifs() async {
    final objectifs = await StockageService.chargerObjectifs();
    setState(() {
      listeObjectifs = objectifs;
    });
  }

  // Coche ou décoche un objectif
  Future<void> changerEtat(Objectif objectif, bool termine) async {
    setState(() {
      objectif.termine = termine;
    });
    await StockageService.sauvegarderObjectifs(listeObjectifs);
  }

  // Ouvre une fenêtre pour ajouter un objectif
  Future<void> ajouterObjectif() async {
    final titreController = TextEditingController();
    DateTime echeance = DateTime.now().add(Duration(days: 7));

    final ajoute = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text('Nouvel objectif'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titreController,
                    decoration: InputDecoration(
                      hintText: 'Ex. : Réviser le chapitre 3',
                    ),
                  ),
                  SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: Icon(Icons.calendar_today, size: 18),
                    label: Text('Échéance : ${formaterDate(echeance)}'),
                    onPressed: () async {
                      final resultat = await showDatePicker(
                        context: context,
                        initialDate: echeance,
                        firstDate: DateTime(2026),
                        lastDate: DateTime(2028),
                      );
                      if (resultat != null) {
                        setStateDialog(() {
                          echeance = resultat;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (titreController.text.isNotEmpty) {
                      Navigator.pop(context, true);
                    }
                  },
                  child: Text('Ajouter'),
                ),
              ],
            );
          },
        );
      },
    );

    if (ajoute == true) {
      setState(() {
        listeObjectifs.add(
          Objectif(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            titre: titreController.text,
            echeance: echeance,
          ),
        );
      });
      await StockageService.sauvegarderObjectifs(listeObjectifs);

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Objectif ajouté')));
    }
  }

  // Demande une confirmation puis supprime l'objectif
  Future<void> supprimerObjectif(Objectif objectif) async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer l’objectif'),
        content: Text('Voulez-vous vraiment supprimer « ${objectif.titre} » ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmation == true) {
      setState(() {
        listeObjectifs.removeWhere((o) => o.id == objectif.id);
      });
      await StockageService.sauvegarderObjectifs(listeObjectifs);

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Objectif supprimé')));
    }
  }

  int nombreTermines() {
    return listeObjectifs.where((o) => o.termine).length;
  }

  int progression() {
    if (listeObjectifs.isEmpty) return 0;
    return (nombreTermines() * 100 / listeObjectifs.length).round();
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
    return '${d.day} ${mois[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mes objectifs')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppCouleurs.violet,
        foregroundColor: Colors.white,
        onPressed: ajouterObjectif,
        child: Icon(Icons.add),
      ),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // Résumé de la semaine
          Carte(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Semaine', style: TextStyle(color: AppCouleurs.gris)),
                SizedBox(height: 4),
                Text(
                  '${listeObjectifs.length} objectifs • ${nombreTermines()} terminés',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),
                BarreProgression(pourcentage: progression()),
              ],
            ),
          ),
          SizedBox(height: 6),

          Text(
            'Liste des objectifs',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          if (listeObjectifs.isEmpty)
            Text(
              'Aucun objectif pour le moment',
              style: TextStyle(color: AppCouleurs.gris),
            ),

          // Liste des objectifs
          for (var objectif in listeObjectifs)
            Carte(
              child: Row(
                children: [
                  Checkbox(
                    value: objectif.termine,
                    activeColor: AppCouleurs.violet,
                    onChanged: (valeur) => changerEtat(objectif, valeur!),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          objectif.titre,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            decoration: objectif.termine
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Échéance : ${formaterDate(objectif.echeance)}',
                          style: TextStyle(
                            color: AppCouleurs.gris,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    objectif.termine ? 'Terminé' : 'À terminer',
                    style: TextStyle(
                      color: objectif.termine
                          ? Colors.green
                          : AppCouleurs.violet,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: 'Supprimer',
                    onPressed: () => supprimerObjectif(objectif),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
