class Badge {
  final String id;
  final String emoji;
  final String titre;
  final String description;
  final bool obtenu;
  final DateTime? dateObtention;

  const Badge({
    required this.id,
    required this.emoji,
    required this.titre,
    required this.description,
    this.obtenu = false,
    this.dateObtention,
  });

  Badge copyWith({bool? obtenu, DateTime? dateObtention}) => Badge(
    id:             id,
    emoji:          emoji,
    titre:          titre,
    description:    description,
    obtenu:         obtenu          ?? this.obtenu,
    dateObtention:  dateObtention   ?? this.dateObtention,
  );

  Map<String, dynamic> toJson() => {
    'id':            id,
    'obtenu':        obtenu,
    'dateObtention': dateObtention?.toIso8601String(),
  };

  factory Badge.fromJson(Map<String, dynamic> j, Badge base) => base.copyWith(
    obtenu:        j['obtenu'] ?? false,
    dateObtention: j['dateObtention'] != null
        ? DateTime.parse(j['dateObtention'])
        : null,
  );
}

class BadgesConfig {
  static const List<Badge> tous = [
    Badge(
      id:          'premier_pas',
      emoji:       '🌱',
      titre:       'Premier Pas',
      description: 'Jouer sa première partie',
    ),
    Badge(
      id:          'patriote',
      emoji:       '✊',
      titre:       'Patriote',
      description: 'Obtenir ≥ 60% sur un module',
    ),
    Badge(
      id:          'revolutionnaire',
      emoji:       '🌟',
      titre:       'Révolutionnaire',
      description: 'Obtenir ≥ 80% sur un module',
    ),
    Badge(
      id:          'inébranlable',
      emoji:       '🔥',
      titre:       'Inébranlable',
      description: '5 parties consécutives ≥ 60%',
    ),
    Badge(
      id:          'sankariste',
      emoji:       '🦁',
      titre:       'Sankariste',
      description: 'Compléter tous les modules RDP',
    ),
    Badge(
      id:          'panafricaniste',
      emoji:       '🌍',
      titre:       'Panafricaniste',
      description: 'Débloquer tous les modules',
    ),
    Badge(
      id:          'eclair',
      emoji:       '⚡',
      titre:       'Éclair',
      description: 'Terminer une partie en moins de 2 minutes',
    ),
  ];
}