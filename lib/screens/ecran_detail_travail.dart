import 'package:flutter/material.dart';

import '../models/travail.dart';
import '../services/stockage_service.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';
import 'ecran_formulaire_travail.dart';

// Écran qui affiche le détail d'un travail
class EcranDetailTravail extends StatefulWidget {
  final Travail travail;

  const EcranDetailTravail({super.key, required this.travail});

  @override
  State<EcranDetailTravail> createState() => _EcranDetailTravailState();
}

class _EcranDetailTravailState extends State<EcranDetailTravail> {
  late Travail travail;

  @override
  void initState() {
    super.initState();
    travail = widget.travail;
  }

  // Remplace le travail dans la liste sauvegardée
  Future<void> sauvegarder() async {
    final liste = await StockageService.chargerTravaux();
    int index = liste.indexWhere((t) => t.id == travail.id);
    if (index != -1) {
      liste[index] = travail;
      await StockageService.sauvegarderTravaux(liste);
    }
  }

  Future<void> marquerTermine() async {
    setState(() {
      travail.statut = 'Terminé';
    });
    await sauvegarder();

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Travail marqué comme terminé')));
  }

  Future<void> modifier() async {
    final travailModifie = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EcranFormulaireTravail(travail: travail),
      ),
    );

    if (travailModifie != null) {
      setState(() {
        travail = travailModifie;
      });
      await sauvegarder();
    }
  }

  // Demande une confirmation puis supprime le travail
  Future<void> supprimer() async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer le travail'),
        content: Text('Voulez-vous vraiment supprimer « ${travail.titre} » ?'),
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
      final liste = await StockageService.chargerTravaux();
      liste.removeWhere((t) => t.id == travail.id);
      await StockageService.sauvegarderTravaux(liste);

      if (!mounted) return;
      Navigator.pop(context);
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

  // Ligne d'étape avec une coche
  Widget etape(String texte, bool faite) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            faite ? Icons.check_circle : Icons.radio_button_unchecked,
            color: faite ? Colors.green : AppCouleurs.gris,
            size: 20,
          ),
          SizedBox(width: 10),
          Text(texte),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estTermine = travail.statut == 'Terminé';
    final estEnRetard =
        !estTermine && travail.dateLimite.isBefore(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text('Détail du travail'),
        actions: [
          IconButton(
            icon: Icon(Icons.edit_outlined),
            tooltip: 'Modifier',
            onPressed: modifier,
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: Colors.red),
            tooltip: 'Supprimer',
            onPressed: supprimer,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Titre et statut
            Carte(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      travail.titre,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    travail.statut,
                    style: TextStyle(
                      color: estTermine ? Colors.green : AppCouleurs.violet,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // Consignes
            Carte(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Consignes',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    travail.consignes,
                    style: TextStyle(color: AppCouleurs.gris),
                  ),
                ],
              ),
            ),

            // Date limite
            Carte(
              child: Row(
                children: [
                  Icon(Icons.event, color: AppCouleurs.violet),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Date limite : ${formaterDate(travail.dateLimite)}',
                    ),
                  ),
                  Text(
                    estTermine
                        ? 'Remis'
                        : (estEnRetard ? 'En retard' : 'À venir'),
                    style: TextStyle(
                      color: estEnRetard ? Colors.red : AppCouleurs.gris,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // Étapes
            Carte(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Étapes', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  etape('Lire les consignes', travail.statut != 'À faire'),
                  etape('Réaliser le travail', estTermine),
                  etape('Remettre', estTermine),
                ],
              ),
            ),
            SizedBox(height: 10),

            if (!estTermine)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: marquerTermine,
                  child: Text('Marquer Terminé →'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
