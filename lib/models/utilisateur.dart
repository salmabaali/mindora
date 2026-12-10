class Utilisateur {
  String nom;
  String courriel;
  String motDePasse;
  String role;

  Utilisateur({
    required this.nom,
    required this.courriel,
    required this.motDePasse,
    this.role = 'Étudiante',
  });

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'courriel': courriel,
      'motDePasse': motDePasse,
      'role': role,
    };
  }

  factory Utilisateur.fromMap(Map<String, dynamic> map) {
    return Utilisateur(
      nom: map['nom'],
      courriel: map['courriel'],
      motDePasse: map['motDePasse'],
      role: map['role'],
    );
  }
}
