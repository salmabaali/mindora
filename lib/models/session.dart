class Session {
  String id;
  String coursId;
  DateTime date;
  int duree; // en minutes
  String objectif;
  bool terminee;

  Session({
    required this.id,
    required this.coursId,
    required this.date,
    required this.duree,
    required this.objectif,
    this.terminee = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'coursId': coursId,
      'date': date.toIso8601String(),
      'duree': duree,
      'objectif': objectif,
      'terminee': terminee,
    };
  }

  factory Session.fromMap(Map<String, dynamic> map) {
    return Session(
      id: map['id'],
      coursId: map['coursId'],
      date: DateTime.parse(map['date']),
      duree: map['duree'],
      objectif: map['objectif'],
      terminee: map['terminee'],
    );
  }
}
