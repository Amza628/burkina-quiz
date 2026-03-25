class Question {
  final String id;
  final String module;
  final String categorie;
  final String difficulte;
  final String enonce;
  final List<String> options;
  final int bonneReponse;
  final String explication;
  final String? citation;

  const Question({
    required this.id,
    required this.module,
    required this.categorie,
    required this.difficulte,
    required this.enonce,
    required this.options,
    required this.bonneReponse,
    required this.explication,
    this.citation,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id:           json['id'],
      module:       json['module'],
      categorie:    json['categorie'],
      difficulte:   json['difficulte'],
      enonce:       json['enonce'],
      options:      List<String>.from(json['options']),
      bonneReponse: json['bonneReponse'],
      explication:  json['explication'],
      citation:     json['citation'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id':           id,
    'module':       module,
    'categorie':    categorie,
    'difficulte':   difficulte,
    'enonce':       enonce,
    'options':      options,
    'bonneReponse': bonneReponse,
    'explication':  explication,
    'citation':     citation,
  };

  // ── copyWith pour le mélange des options ──────────────────────────
  Question copyWith({
    List<String>? options,
    int?          bonneReponse,
  }) {
    return Question(
      id:           id,
      module:       module,
      categorie:    categorie,
      difficulte:   difficulte,
      enonce:       enonce,
      options:      options      ?? this.options,
      bonneReponse: bonneReponse ?? this.bonneReponse,
      explication:  explication,
      citation:     citation,
    );
  }
}
