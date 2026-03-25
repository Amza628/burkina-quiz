import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/partie.dart';
import '../services/database_helper.dart';

class HistoriqueNotifier extends StateNotifier<List<Partie>> {
  HistoriqueNotifier() : super([]) {
    _charger();
  }

  Future<void> _charger() async {
    final rows = await DatabaseHelper.instance.getHistorique();
    state = rows.map((r) => Partie(
      id:         r['id'],
      module:     r['module'],
      categorie:  r['categorie'],
      difficulte: r['difficulte'],
      score:      r['score'],
      total:      r['total'],
      date:       DateTime.parse(r['date']),
      reponses:   Map<String, bool>.from(jsonDecode(r['reponses'])),
    )).toList();
  }

  Future<void> ajouterPartie(Partie partie) async {
    await DatabaseHelper.instance.insertPartie({
      'id':         partie.id,
      'module':     partie.module,
      'categorie':  partie.categorie,
      'difficulte': partie.difficulte,
      'score':      partie.score,
      'total':      partie.total,
      'date':       partie.date.toIso8601String(),
      'reponses':   jsonEncode(partie.reponses),
    });
    state = [partie, ...state];
  }

  Future<void> reinitialiser() async {
    await DatabaseHelper.instance.clearHistorique();
    state = [];
  }

  List<Partie> get classement {
    final sorted = [...state]
      ..sort((a, b) => b.pourcentage.compareTo(a.pourcentage));
    return sorted.take(10).toList();
  }

  List<double> get progression {
    return state.reversed
        .take(10)
        .map((p) => p.pourcentage)
        .toList();
  }

  Map<String, double> get statsByCategorie {
    final Map<String, List<double>> data = {};
    for (final p in state) {
      data.putIfAbsent(p.categorie, () => []);
      data[p.categorie]!.add(p.pourcentage);
    }
    return data.map((k, v) =>
        MapEntry(k, v.reduce((a, b) => a + b) / v.length));
  }
}

final historiqueProvider =
    StateNotifierProvider<HistoriqueNotifier, List<Partie>>(
  (ref) => HistoriqueNotifier(),
);
