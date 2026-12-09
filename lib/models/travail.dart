class Travail {
  String id;
  String coursId;
  String titre;
  String consignes;
  DateTime dateLimite;
  String statut; // "À faire", "En cours" ou "Terminé"

  Travail({
    required this.id,
    required this.coursId,
    required this.titre,
    required this.consignes,
    required this.dateLimite,
    this.statut = 'À faire',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'coursId': coursId,
      'titre': titre,
      'consignes': consignes,
      'dateLimite': dateLimite.toIso8601String(),
      'statut': statut,
    };
  }

  factory Travail.fromMap(Map<String, dynamic> map) {
    return Travail(
      id: map['id'],
      coursId: map['coursId'],
      titre: map['titre'],
      consignes: map['consignes'],
      dateLimite: DateTime.parse(map['dateLimite']),
      statut: map['statut'],
    );
  }
}
