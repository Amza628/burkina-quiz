class AppStrings {
  static const Map<String, Map<String, String>> textes = {
    'fr': {
      'app_nom'             : 'Révolution Quiz',
      'avant_propos_titre'  : 'Avant de commencer...',
      'citation_ouverture'  : '« Osez inventer l\'avenir. »',
      'citation_auteur'     : '— Thomas Sankara',
      'lien_revolutions'    : 'La Révolution Démocratique et Populaire (1983) portée par le Capitaine Thomas Sankara est le socle sur lequel repose la Révolution Progressiste Populaire (2022) du Capitaine Ibrahim Traoré. Comprendre l\'une, c\'est éclairer l\'autre.',
      'but_quiz'            : 'Ce quiz vous invite à explorer, évaluer et renforcer vos connaissances sur ces deux révolutions qui ont façonné et continuent de façonner le Burkina Faso.',
      'commencer'           : 'Commencer l\'aventure',
      'quiz'                : 'Quiz',
      'apprentissage'       : 'Apprendre',
      'histoire'            : 'Histoire',
      'profil'              : 'Profil',
      'classement'          : 'Classement',
      'facile'              : 'Facile',
      'moyen'               : 'Moyen',
      'difficile'           : 'Difficile',
      'ideaux'              : 'Idéaux',
      'valeurs'             : 'Valeurs',
      'principes'           : 'Principes',
      'rdp'                 : 'Rév. Démocratique',
      'rpp'                 : 'Rév. Progressiste',
      'score'               : 'Score',
      'suivant'             : 'Suivant',
      'resultats'           : 'Résultats',
      'recommencer'         : 'Recommencer',
      'correct'             : 'Bonne réponse !',
      'incorrect'           : 'Mauvaise réponse',
    },
    'moore': {
      'app_nom'       : 'Révolution Quiz',
      'commencer'     : 'Tond ye',
      'quiz'          : 'Quiz',
      'apprentissage' : 'Zãmsg',
      'facile'        : 'Noog-biig',
      'moyen'         : 'Tɩtɩɩr',
      'difficile'     : 'Toog',
      'correct'       : 'Sɩd !',
      'incorrect'     : 'Wẽng',
    },
    'dioula': {
      'app_nom'       : 'Révolution Quiz',
      'commencer'     : 'A daminɛ',
      'quiz'          : 'Sɛbɛn',
      'apprentissage' : 'Kalanso',
      'facile'        : 'Nɔgɔya',
      'moyen'         : 'Cɛmancɛ',
      'difficile'     : 'Gɛlɛya',
      'correct'       : 'Tiɲɛ !',
      'incorrect'     : 'Tiɲɛ tɛ',
    },
  };

  static String get(String cle, String langue) {
    return textes[langue]?[cle] ?? textes['fr']?[cle] ?? cle;
  }
}