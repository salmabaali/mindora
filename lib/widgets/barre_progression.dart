import 'package:flutter/material.dart';

import '../theme/app_couleurs.dart';

// Barre qui affiche une progression en pourcentage
class BarreProgression extends StatelessWidget {
  final int pourcentage;

  const BarreProgression({super.key, required this.pourcentage});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: pourcentage / 100,
            minHeight: 8,
            backgroundColor: AppCouleurs.violetClair,
            color: AppCouleurs.violet,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Progression : $pourcentage %',
          style: TextStyle(color: AppCouleurs.gris, fontSize: 13),
        ),
      ],
    );
  }
}
