class Cours {
  String id;
  String nom;
  String horaire;
  String salle;
  int progression;

  Cours({
    required this.id,
    required this.nom,
    required this.horaire,
    required this.salle,
    this.progression = 0,
  });

  // Transforme l'objet en Map pour la sauvegarde
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'horaire': horaire,
      'salle': salle,
      'progression': progression,
    };
  }

  // Crée un objet Cours à partir d'une Map
  factory Cours.fromMap(Map<String, dynamic> map) {
    return Cours(
      id: map['id'],
      nom: map['nom'],
      horaire: map['horaire'],
      salle: map['salle'],
      progression: map['progression'],
    );
  }
}
