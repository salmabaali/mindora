import 'dart:async';

import 'package:flutter/material.dart';

import '../models/session.dart';
import '../theme/app_couleurs.dart';
import '../widgets/carte.dart';

// Écran avec un minuteur pour étudier (méthode Pomodoro)
class EcranModeEtude extends StatefulWidget {
  final Session session;
  final String nomCours;

  const EcranModeEtude({
    super.key,
    required this.session,
    required this.nomCours,
  });

  @override
  State<EcranModeEtude> createState() => _EcranModeEtudeState();
}

class _EcranModeEtudeState extends State<EcranModeEtude> {
  static const int dureePomodoro = 25 * 60; // 25 minutes en secondes
  int secondesRestantes = dureePomodoro;
  Timer? minuteur;
  bool enMarche = false;

  // Démarre ou met en pause le minuteur
  void demarrerOuPause() {
    if (enMarche) {
      minuteur?.cancel();
      setState(() {
        enMarche = false;
      });
    } else {
      minuteur = Timer.periodic(Duration(seconds: 1), (timer) {
        if (secondesRestantes > 0) {
          setState(() {
            secondesRestantes--;
          });
        } else {
          timer.cancel();
          setState(() {
            enMarche = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Bravo ! Prends une pause de 5 minutes.')),
          );
        }
      });
      setState(() {
        enMarche = true;
      });
    }
  }

  void reinitialiser() {
    minuteur?.cancel();
    setState(() {
      enMarche = false;
      secondesRestantes = dureePomodoro;
    });
  }

  // Termine la session et revient à l'écran précédent
  void terminer() {
    minuteur?.cancel();
    Navigator.pop(context, true);
  }

  String formaterTemps(int secondes) {
    String minutes = (secondes ~/ 60).toString().padLeft(2, '0');
    String sec = (secondes % 60).toString().padLeft(2, '0');
    return '$minutes:$sec';
  }

  @override
  void dispose() {
    // On arrête le minuteur quand on quitte l'écran
    minuteur?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final progression = 1 - secondesRestantes / dureePomodoro;
    String minutes = session.date.minute.toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(title: Text('Mode étude')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.nomCours,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),

            // Informations de la session
            Carte(
              child: Row(
                children: [
                  Icon(Icons.event, color: AppCouleurs.violet),
                  SizedBox(width: 10),
                  Text(
                    'Session : ${session.date.day}/${session.date.month} • ${session.date.hour} h $minutes',
                  ),
                ],
              ),
            ),
            Carte(
              child: Row(
                children: [
                  Icon(Icons.flag_outlined, color: AppCouleurs.violet),
                  SizedBox(width: 10),
                  Text('Objectif : ${session.objectif}'),
                ],
              ),
            ),
            SizedBox(height: 20),

            // Minuteur
            Center(
              child: SizedBox(
                width: 220,
                height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: CircularProgressIndicator(
                        value: progression,
                        strokeWidth: 10,
                        backgroundColor: AppCouleurs.violetClair,
                        color: AppCouleurs.violet,
                      ),
                    ),
                    Text(
                      formaterTemps(secondesRestantes),
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: AppCouleurs.texte,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),

            // Boutons Démarrer / Pause et Réinitialiser
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: demarrerOuPause,
                  icon: Icon(enMarche ? Icons.pause : Icons.play_arrow),
                  label: Text(enMarche ? 'Pause' : 'Démarrer'),
                ),
                SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: reinitialiser,
                  icon: Icon(Icons.restart_alt),
                  label: Text('Recommencer'),
                ),
              ],
            ),
            SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: terminer,
                child: Text('Terminer la session →'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
