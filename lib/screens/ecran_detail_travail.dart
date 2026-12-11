import 'package:flutter/material.dart';

import '../models/travail.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';
import 'ecran_formulaire_travail.dart';
import 'ecran_detail_travail.dart';

// Écran qui affiche la liste des travaux avec des filtres
class EcranTravaux extends StatefulWidget {
  const EcranTravaux({super.key});

  @override
  State<EcranTravaux> createState() => _EcranTravauxState();
}

class _EcranTravauxState extends State<EcranTravaux> {
  List<Travail> listeTravaux = [];
  String filtre = 'Tous';

  final List<String> filtres = ['Tous', 'En cours', 'Terminé', 'À faire'];

  @override
  void initState() {
    super.initState();
    chargerTravaux();
  }

  Future<void> chargerTravaux() async {
    final travaux = await StockageService.chargerTravaux();
    setState(() {
      listeTravaux = travaux;
    });
  }

  // Ouvre le formulaire et ajoute le nouveau travail
  Future<void> ajouterTravail() async {
    final nouveauTravail = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => EcranFormulaireTravail()),
    );

    if (nouveauTravail != null) {
      setState(() {
        listeTravaux.add(nouveauTravail);
      });
      await StockageService.sauvegarderTravaux(listeTravaux);

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Travail ajouté')));
    }
  }

  // Ouvre le détail puis recharge la liste au retour
  Future<void> ouvrirDetail(Travail travail) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EcranDetailTravail(travail: travail),
      ),
    );
    chargerTravaux();
  }

  // Couleur selon le statut du travail
  Color couleurStatut(String statut) {
    if (statut == 'Terminé') return Colors.green;
    if (statut == 'En cours') return Colors.orange;
    return AppCouleurs.violet;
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
    // Applique le filtre choisi
    final travauxFiltres = filtre == 'Tous'
        ? listeTravaux
        : listeTravaux.where((t) => t.statut == filtre).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Mes travaux')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppCouleurs.violet,
        foregroundColor: Colors.white,
        onPressed: ajouterTravail,
        child: Icon(Icons.add),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filtres
            Wrap(
              spacing: 8,
              children: filtres.map((f) {
                return ChoiceChip(
                  label: Text(f),
                  selected: filtre == f,
                  selectedColor: AppCouleurs.violetClair,
                  onSelected: (_) {
                    setState(() {
                      filtre = f;
                    });
                  },
                );
              }).toList(),
            ),
            SizedBox(height: 16),

            // Liste des travaux
            Expanded(
              child: travauxFiltres.isEmpty
                  ? Center(
                      child: Text(
                        'Aucun travail',
                        style: TextStyle(color: AppCouleurs.gris),
                      ),
                    )
                  : ListView.builder(
                      itemCount: travauxFiltres.length,
                      itemBuilder: (context, index) {
                        final travail = travauxFiltres[index];
                        return Carte(
                          onTap: () => ouvrirDetail(travail),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      travail.titre,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Date limite : ${formaterDate(travail.dateLimite)}',
                                      style: TextStyle(
                                        color: AppCouleurs.gris,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: couleurStatut(travail.statut)
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  travail.statut,
                                  style: TextStyle(
                                    color: couleurStatut(travail.statut),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(
                                Icons.chevron_right,
                                color: AppCouleurs.gris,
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
