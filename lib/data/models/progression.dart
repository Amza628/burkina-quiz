class ModuleProgression {
  final String id;           // ex: 'rdp_ideaux'
  final String nom;          // ex: 'RDP — Idéaux'
  final bool debloque;
  final int meilleurScore;   // pourcentage 0-100
  final int partiesJouees;
  final bool complete;       // meilleurScore >= 60

  const ModuleProgression({
    required this.id,
    required this.nom,
    required this.debloque,
    this.meilleurScore = 0,
    this.partiesJouees = 0,
    this.complete = false,
  });

  ModuleProgression copyWith({
    bool? debloque,
    int? meilleurScore,
    int? partiesJouees,
    bool? complete,
  }) {
    return ModuleProgression(
      id:            id,
      nom:           nom,
      debloque:      debloque      ?? this.debloque,
      meilleurScore: meilleurScore ?? this.meilleurScore,
      partiesJouees: partiesJouees ?? this.partiesJouees,
      complete:      complete      ?? this.complete,
    );
  }

  Map<String, dynamic> toJson() => {
    'id':            id,
    'nom':           nom,
    'debloque':      debloque,
    'meilleurScore': meilleurScore,
    'partiesJouees': partiesJouees,
    'complete':      complete,
  };

  factory ModuleProgression.fromJson(Map<String, dynamic> j) =>
      ModuleProgression(
        id:            j['id'],
        nom:           j['nom'],
        debloque:      j['debloque'],
        meilleurScore: j['meilleurScore'] ?? 0,
        partiesJouees: j['partiesJouees'] ?? 0,
        complete:      j['complete']      ?? false,
      );
}

// Définition statique de tous les modules dans l'ordre
class ModulesConfig {
  static const ordre = [
    'rdp_ideaux',
    'rdp_valeurs',
    'rdp_principes',
    'rpp_ideaux',
    'rpp_valeurs',
    'rpp_principes',
    'histoire_commune',
  ];

  static const noms = {
    'rdp_ideaux':       'RDP — Idéaux',
    'rdp_valeurs':      'RDP — Valeurs',
    'rdp_principes':    'RDP — Principes',
    'rpp_ideaux':       'RPP — Idéaux',
    'rpp_valeurs':      'RPP — Valeurs',
    'rpp_principes':    'RPP — Principes',
    'histoire_commune': 'Histoire commune',
  };

  static const emojis = {
    'rdp_ideaux':       '✊',
    'rdp_valeurs':      '⚖️',
    'rdp_principes':    '📜',
    'rpp_ideaux':       '🌟',
    'rpp_valeurs':      '🤝',
    'rpp_principes':    '🚀',
    'histoire_commune': '🌍',
  };

  static const couleurs = {
    'rdp_ideaux':       'rdp',
    'rdp_valeurs':      'rdp',
    'rdp_principes':    'rdp',
    'rpp_ideaux':       'rpp',
    'rpp_valeurs':      'rpp',
    'rpp_principes':    'rpp',
    'histoire_commune': 'jaune',
  };

  // Seuil pour débloquer le module suivant
  static const int seuilDeblocage = 60;

  static List<ModuleProgression> initial() {
    return ordre.map((id) => ModuleProgression(
      id:       id,
      nom:      noms[id]!,
      debloque: id == 'rdp_ideaux', // Seul le premier est débloqué
    )).toList();
  }
}