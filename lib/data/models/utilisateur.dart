class Utilisateur {
  final String pseudo;
  final String avatar;    // 'avatar1', 'avatar2', 'avatar3'
  final String langue;    // 'fr', 'moore', 'dioula'
  final int totalParties;
  final int totalCorrect;
  final DateTime dateInscription;

  const Utilisateur({
    required this.pseudo,
    required this.avatar,
    required this.langue,
    this.totalParties = 0,
    this.totalCorrect = 0,
    required this.dateInscription,
  });

  // Calcul du pourcentage global
  double get pourcentageGlobal {
    if (totalParties == 0) return 0;
    return (totalCorrect / (totalParties * 10)) * 100;
  }

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      pseudo:           json['pseudo'],
      avatar:           json['avatar'],
      langue:           json['langue'],
      totalParties:     json['totalParties'] ?? 0,
      totalCorrect:     json['totalCorrect'] ?? 0,
      dateInscription:  DateTime.parse(json['dateInscription']),
    );
  }

  Map<String, dynamic> toJson() => {
    'pseudo':          pseudo,
    'avatar':          avatar,
    'langue':          langue,
    'totalParties':    totalParties,
    'totalCorrect':    totalCorrect,
    'dateInscription': dateInscription.toIso8601String(),
  };

  Utilisateur copyWith({
    String? pseudo,
    String? avatar,
    String? langue,
    int? totalParties,
    int? totalCorrect,
  }) {
    return Utilisateur(
      pseudo:          pseudo ?? this.pseudo,
      avatar:          avatar ?? this.avatar,
      langue:          langue ?? this.langue,
      totalParties:    totalParties ?? this.totalParties,
      totalCorrect:    totalCorrect ?? this.totalCorrect,
      dateInscription: dateInscription,
    );
  }
}