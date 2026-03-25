class Partie {
  final String id;
  final String module;
  final String categorie;
  final String difficulte;
  final int score;
  final int total;
  final DateTime date;
  final Map<String, bool> reponses; // questionId -> correct

  const Partie({
    required this.id,
    required this.module,
    required this.categorie,
    required this.difficulte,
    required this.score,
    required this.total,
    required this.date,
    required this.reponses,
  });

  // Pourcentage de réussite
  double get pourcentage => (score / total) * 100;

  // Mention selon le score
  String get mention {
    if (pourcentage >= 80) return 'Révolutionnaire';
    if (pourcentage >= 60) return 'Patriote engagé';
    if (pourcentage >= 40) return 'En apprentissage';
    return 'Continuez l\'effort';
  }

  factory Partie.fromJson(Map<String, dynamic> json) {
    return Partie(
      id:          json['id'],
      module:      json['module'],
      categorie:   json['categorie'],
      difficulte:  json['difficulte'],
      score:       json['score'],
      total:       json['total'],
      date:        DateTime.parse(json['date']),
      reponses:    Map<String, bool>.from(json['reponses']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id':         id,
    'module':     module,
    'categorie':  categorie,
    'difficulte': difficulte,
    'score':      score,
    'total':      total,
    'date':       date.toIso8601String(),
    'reponses':   reponses,
  };
}