class Fiche {
  final String id;
  final String module;      // 'rdp' ou 'rpp'
  final String categorie;   // 'ideaux', 'valeurs', 'principes'
  final String titre;
  final String contenu;
  final String? imageUrl;
  final List<String> citations;
  final List<String> motsGlossaire; // références vers le glossaire

  const Fiche({
    required this.id,
    required this.module,
    required this.categorie,
    required this.titre,
    required this.contenu,
    this.imageUrl,
    this.citations = const [],
    this.motsGlossaire = const [],
  });

  factory Fiche.fromJson(Map<String, dynamic> json) {
    return Fiche(
      id:             json['id'],
      module:         json['module'],
      categorie:      json['categorie'],
      titre:          json['titre'],
      contenu:        json['contenu'],
      imageUrl:       json['imageUrl'],
      citations:      List<String>.from(json['citations'] ?? []),
      motsGlossaire:  List<String>.from(json['motsGlossaire'] ?? []),
    );
  }
}