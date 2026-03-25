import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/utilisateur.dart';
import '../services/database_helper.dart';

class ProfilNotifier extends StateNotifier<Utilisateur?> {
  ProfilNotifier() : super(null) {
    _chargerProfil();
  }

  Future<void> _chargerProfil() async {
    final row = await DatabaseHelper.instance.getProfil();
    if (row != null) {
      state = Utilisateur(
        pseudo:          row['pseudo'],
        avatar:          row['avatar'],
        langue:          row['langue'] ?? 'fr',
        totalParties:    row['total_parties'] ?? 0,
        totalCorrect:    row['total_correct'] ?? 0,
        dateInscription: DateTime.parse(row['date_inscription']),
      );
    }
  }

  Future<void> sauvegarderProfil(Utilisateur u) async {
    final data = {
      'id':               1,
      'pseudo':           u.pseudo,
      'avatar':           u.avatar,
      'langue':           u.langue,
      'total_parties':    u.totalParties,
      'total_correct':    u.totalCorrect,
      'date_inscription': u.dateInscription.toIso8601String(),
      'theme':            'dark',
    };
    final existing = await DatabaseHelper.instance.getProfil();
    if (existing == null) {
      await DatabaseHelper.instance.saveProfil(data);
    } else {
      await DatabaseHelper.instance.updateProfil(data);
    }
    state = u;
  }

  Future<void> mettreAJourStats({
    required int nouveauScore,
    required int total,
  }) async {
    if (state == null) return;
    final mis = state!.copyWith(
      totalParties: state!.totalParties + 1,
      totalCorrect: state!.totalCorrect + nouveauScore,
    );
    await sauvegarderProfil(mis);
  }

  bool get estConnecte => state != null;
}

final profilProvider = StateNotifierProvider<ProfilNotifier, Utilisateur?>(
  (ref) => ProfilNotifier(),
);
