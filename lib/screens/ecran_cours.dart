import 'package:flutter/material.dart';

import '../models/cours.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';
import '../widgets/barre_progression.dart';
import 'ecran_formulaire_cours.dart';
import 'ecran_detail_cours.dart';

class EcranCours extends StatefulWidget {
  const EcranCours({super.key});

  @override
  State<EcranCours> createState() => _EcranCoursState();
}

class _EcranCoursState extends State<EcranCours> {
  List<Cours> listeCours = [];
  String recherche = '';

  @override
  void initState() {
    super.initState();
    chargerCours();
  }

  Future<void> chargerCours() async {
    final cours = await StockageService.chargerCours();
    setState(() {
      listeCours = cours;
    });
  }

  // Ouvre le formulaire et ajoute le nouveau cours
  Future<void> ajouterCours() async {
    final nouveauCours = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EcranFormulaireCours()),
    );

    if (nouveauCours != null) {
      setState(() {
        listeCours.add(nouveauCours);
      });
      await StockageService.sauvegarderCours(listeCours);

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Cours ajouté')));
    }
  }

  // Ouvre le formulaire rempli et remplace le cours modifié
  Future<void> modifierCours(Cours cours) async {
    final coursModifie = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EcranFormulaireCours(cours: cours),
      ),
    );

    if (coursModifie != null) {
      setState(() {
        int index = listeCours.indexWhere((c) => c.id == cours.id);
        listeCours[index] = coursModifie;
      });
      await StockageService.sauvegarderCours(listeCours);

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Cours modifié')));
    }
  }

  // Demande une confirmation puis supprime le cours
  Future<void> supprimerCours(Cours cours) async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer le cours'),
        content: Text('Voulez-vous vraiment supprimer « ${cours.nom} » ?'),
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
        listeCours.removeWhere((c) => c.id == cours.id);
      });
      await StockageService.sauvegarderCours(listeCours);

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Cours supprimé')));
    }
  }

  // Ouvre l'écran de détail du cours choisi
  void ouvrirDetail(Cours cours) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EcranDetailCours(cours: cours)),
    );
  }

  // Calcule la progression moyenne de tous les cours
  int progressionMoyenne() {
    if (listeCours.isEmpty) return 0;
    int total = 0;
    for (var c in listeCours) {
      total += c.progression;
    }
    return (total / listeCours.length).round();
  }

  @override
  Widget build(BuildContext context) {
    // Garde seulement les cours qui contiennent le texte recherché
    final coursFiltres = listeCours
        .where((c) => c.nom.toLowerCase().contains(recherche.toLowerCase()))
        .toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppCouleurs.violet,
        foregroundColor: Colors.white,
        onPressed: ajouterCours,
        child: Icon(Icons.add),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mes cours',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 6),
            Text(
              '${listeCours.length} cours • Progression moyenne ${progressionMoyenne()} %',
              style: TextStyle(color: AppCouleurs.gris),
            ),
            SizedBox(height: 16),

            // Barre de recherche
            TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher un cours...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (valeur) {
                setState(() {
                  recherche = valeur;
                });
              },
            ),
            SizedBox(height: 16),

            // Liste des cours
            Expanded(
              child: coursFiltres.isEmpty
                  ? Center(
                      child: Text(
                        'Aucun cours trouvé',
                        style: TextStyle(color: AppCouleurs.gris),
                      ),
                    )
                  : ListView.builder(
                      itemCount: coursFiltres.length,
                      itemBuilder: (context, index) {
                        final cours = coursFiltres[index];
                        return Carte(
                          onTap: () => ouvrirDetail(cours),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      cours.nom,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.edit_outlined,
                                      color: AppCouleurs.gris,
                                    ),
                                    tooltip: 'Modifier',
                                    onPressed: () => modifierCours(cours),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),
                                    tooltip: 'Supprimer',
                                    onPressed: () => supprimerCours(cours),
                                  ),
                                ],
                              ),
                              Text(
                                '${cours.horaire} • ${cours.salle}',
                                style: TextStyle(
                                  color: AppCouleurs.gris,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 12),
                              BarreProgression(pourcentage: cours.progression),
                              SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'Continuer →',
                                  style: TextStyle(
                                    color: AppCouleurs.violet,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
