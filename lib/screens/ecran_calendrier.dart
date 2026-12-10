import 'package:flutter/material.dart';

class EcranCalendrier extends StatefulWidget {
  const EcranCalendrier({super.key});

  @override
  State<EcranCalendrier> createState() => _EcranCalendrierState();
}

class _EcranCalendrierState extends State<EcranCalendrier> {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Mon calendrier'));
  }
}
