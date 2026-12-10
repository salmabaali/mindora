import 'package:flutter/material.dart';

class EcranProfil extends StatefulWidget {
  const EcranProfil({super.key});

  @override
  State<EcranProfil> createState() => _EcranProfilState();
}

class _EcranProfilState extends State<EcranProfil> {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Mon profil'));
  }
}
