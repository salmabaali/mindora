import 'package:flutter/material.dart';

class EcranCours extends StatefulWidget {
  const EcranCours({super.key});

  @override
  State<EcranCours> createState() => _EcranCoursState();
}

class _EcranCoursState extends State<EcranCours> {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Mes cours'));
  }
}
