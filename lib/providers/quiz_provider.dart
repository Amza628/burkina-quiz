import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/question.dart';
import '../data/models/partie.dart';

// ── État du quiz ─────────────────────────────────────────────────────────────
class QuizState {
  final List<Question> questions;
  final int indexCourant;
  final Map<String, int> reponsesDonnees;
  final bool estTermine;
  final bool chargement;

  const QuizState({
    this.questions       = const [],
    this.indexCourant    = 0,
    this.reponsesDonnees = const {},
    this.estTermine      = false,
    this.chargement      = false,
  });

  Question? get questionCourante =>
      questions.isEmpty ? null : questions[indexCourant];

  int get score => reponsesDonnees.entries
      .where((e) {
        final q = questions.firstWhere((q) => q.id == e.key);
        return e.value == q.bonneReponse;
      })
      .length;

  double get pourcentage =>
      questions.isEmpty ? 0 : (score / questions.length) * 100;

  bool get estDerniereQuestion => indexCourant == questions.length - 1;

  QuizState copyWith({
    List<Question>?   questions,
    int?              indexCourant,
    Map<String, int>? reponsesDonnees,
    bool?             estTermine,
    bool?             chargement,
  }) {
    return QuizState(
      questions:       questions       ?? this.questions,
      indexCourant:    indexCourant    ?? this.indexCourant,
      reponsesDonnees: reponsesDonnees ?? this.reponsesDonnees,
      estTermine:      estTermine      ?? this.estTermine,
      chargement:      chargement      ?? this.chargement,
    );
  }
}

// ── Mélange des options d'une question ───────────────────────────────────────
Question _melangerOptions(Question q, Random rng) {
  final indices = [0, 1, 2, 3];
  indices.shuffle(rng);
  final nouvellesOptions = indices.map((i) => q.options[i]).toList();
  final nouvelIndex = indices.indexOf(q.bonneReponse);
  return q.copyWith(
    options:      nouvellesOptions,
    bonneReponse: nouvelIndex,
  );
}

// ── Mapping module → fichier(s) JSON ─────────────────────────────────────────
List<String> _fichiersParModule(String moduleId) {
  switch (moduleId) {
    case 'rdp_ideaux':
      return ['assets/data/questions_rdp.json'];
    case 'rdp_valeurs':
      return ['assets/data/questions_rdp_valeurs.json'];
    case 'rdp_principes':
      return ['assets/data/questions_rdp_principes.json'];
    case 'rpp_ideaux':
      return ['assets/data/questions_rpp.json'];
    case 'rpp_valeurs':
      return ['assets/data/questions_rpp_valeurs.json'];
    case 'rpp_principes':
      return ['assets/data/questions_rpp_principes.json'];
    case 'histoire_commune':
      return ['assets/data/questions_histoire_commune.json'];
    default:
      final parts = moduleId.split('_');
      if (parts.isNotEmpty) {
        final base = parts[0];
        if (base == 'rdp')      return ['assets/data/questions_rdp.json'];
        if (base == 'rpp')      return ['assets/data/questions_rpp.json'];
        if (base == 'histoire') return ['assets/data/questions_histoire_commune.json'];
      }
      return ['assets/data/questions_rdp.json'];
  }
}

// ── Notifier ─────────────────────────────────────────────────────────────────
class QuizNotifier extends StateNotifier<QuizState> {
  QuizNotifier() : super(const QuizState());

  Future<void> chargerQuestions({
    required String module,
    required String categorie,
    required String difficulte,
    required int nombre,
    String? moduleId,
  }) async {
    state = state.copyWith(chargement: true);

    try {
      final id = moduleId ?? '${module}_$categorie';
      final fichiers = _fichiersParModule(id);

      final List<Question> toutes = [];
      for (final chemin in fichiers) {
        try {
          final jsonStr  = await rootBundle.loadString(chemin);
          final jsonData = jsonDecode(jsonStr);
          final List<dynamic> liste = jsonData is List
              ? jsonData
              : (jsonData['questions'] as List? ?? []);
          toutes.addAll(liste.map((e) => Question.fromJson(e)));
        } catch (_) {
          // Fichier manquant, on continue
        }
      }

      // Filtrer par catégorie et difficulté
      var filtrees = toutes.where((q) {
        final catOk = categorie == 'toutes' || q.categorie == categorie;
        final difOk = difficulte == 'toutes' || q.difficulte == difficulte;
        return catOk && difOk;
      }).toList();

      // Mélanger l'ordre des questions
      final rng = Random();
      filtrees.shuffle(rng);
      if (filtrees.length > nombre) {
        filtrees = filtrees.sublist(0, nombre);
      }

      // Mélanger les options de chaque question
      filtrees = filtrees.map((q) => _melangerOptions(q, rng)).toList();

      state = state.copyWith(
        questions:       filtrees,
        indexCourant:    0,
        reponsesDonnees: {},
        estTermine:      false,
        chargement:      false,
      );
    } catch (e) {
      state = state.copyWith(chargement: false);
    }
  }

  void repondre(int indexReponse) {
    final q = state.questionCourante;
    if (q == null) return;
    if (state.reponsesDonnees.containsKey(q.id)) return;

    final nouvelles = Map<String, int>.from(state.reponsesDonnees);
    nouvelles[q.id] = indexReponse;
    state = state.copyWith(reponsesDonnees: nouvelles);
  }

  void questionSuivante() {
    if (state.estDerniereQuestion) {
      state = state.copyWith(estTermine: true);
    } else {
      state = state.copyWith(indexCourant: state.indexCourant + 1);
    }
  }

  Partie genererPartie({
    required String module,
    required String categorie,
    required String difficulte,
  }) {
    final reponses = <String, bool>{};
    for (final e in state.reponsesDonnees.entries) {
      final q = state.questions.firstWhere((q) => q.id == e.key);
      reponses[e.key] = e.value == q.bonneReponse;
    }
    return Partie(
      id:         DateTime.now().millisecondsSinceEpoch.toString(),
      module:     module,
      categorie:  categorie,
      difficulte: difficulte,
      score:      state.score,
      total:      state.questions.length,
      date:       DateTime.now(),
      reponses:   reponses,
    );
  }

  void reinitialiser() {
    state = const QuizState();
  }
}

final quizProvider = StateNotifierProvider<QuizNotifier, QuizState>(
  (ref) => QuizNotifier(),
);
