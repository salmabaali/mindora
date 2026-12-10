class Objectif {
  String id;
  String titre;
  DateTime echeance;
  bool termine;

  Objectif({
    required this.id,
    required this.titre,
    required this.echeance,
    this.termine = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titre': titre,
      'echeance': echeance.toIso8601String(),
      'termine': termine,
    };
  }

  factory Objectif.fromMap(Map<String, dynamic> map) {
    return Objectif(
      id: map['id'],
      titre: map['titre'],
      echeance: DateTime.parse(map['echeance']),
      termine: map['termine'],
    );
  }
}
