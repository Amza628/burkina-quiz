import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/progression.dart';
import '../data/models/badge.dart';
import '../services/database_helper.dart';

class ProgressionState {
  final List<ModuleProgression> modules;
  final List<Badge> badges;
  final int xp;
  final String? partieEnCours;
  final int? questionSauvegardee;

  const ProgressionState({
    required this.modules,
    required this.badges,
    required this.xp,
    this.partieEnCours,
    this.questionSauvegardee,
  });

  ProgressionState copyWith({
    List<ModuleProgression>? modules,
    List<Badge>? badges,
    int? xp,
    String? partieEnCours,
    int? questionSauvegardee,
    bool clearPartie = false,
  }) {
    return ProgressionState(
      modules:             modules             ?? this.modules,
      badges:              badges              ?? this.badges,
      xp:                  xp                 ?? this.xp,
      partieEnCours:       clearPartie ? null : (partieEnCours ?? this.partieEnCours),
      questionSauvegardee: clearPartie ? null : (questionSauvegardee ?? this.questionSauvegardee),
    );
  }

  String get niveau {
    if (xp >= 2000) return 'Commandant';
    if (xp >= 1000) return 'Révolutionnaire';
    if (xp >= 500)  return 'Patriote';
    if (xp >= 200)  return 'Militant';
    return 'Recrue';
  }

  String get niveauEmoji {
    if (xp >= 2000) return '⭐';
    if (xp >= 1000) return '🌟';
    if (xp >= 500)  return '✊';
    if (xp >= 200)  return '🔥';
    return '🌱';
  }

  int get xpProchain {
    if (xp >= 2000) return 2000;
    if (xp >= 1000) return 2000;
    if (xp >= 500)  return 1000;
    if (xp >= 200)  return 500;
    return 200;
  }

  double get progressionNiveau {
    if (xp >= 2000) return 1.0;
    if (xp >= 1000) return (xp - 1000) / 1000;
    if (xp >= 500)  return (xp - 500)  / 500;
    if (xp >= 200)  return (xp - 200)  / 300;
    return xp / 200;
  }
}

class ProgressionNotifier extends StateNotifier<ProgressionState> {
  ProgressionNotifier() : super(ProgressionState(
    modules: ModulesConfig.initial(),
    badges:  BadgesConfig.tous,
    xp:      0,
  )) {
    _charger();
  }

  Future<void> _charger() async {
    final db = DatabaseHelper.instance;

    // Init modules si vide
    await db.initModulesSiVide(ModulesConfig.initial().map((m) => {
      'id':            m.id,
      'nom':           m.nom,
      'debloque':      m.debloque ? 1 : 0,
      'meilleur_score': m.meilleurScore,
      'parties_jouees': m.partiesJouees,
      'complete':      m.complete ? 1 : 0,
    }).toList());

    // Init badges si vide
    await db.initBadgesSiVide(BadgesConfig.tous.map((b) => b.id).toList());

    // Charger modules
    final modulesRows = await db.getModules();
    final savedModules = {for (var r in modulesRows) r['id'] as String: r};
    final modules = ModulesConfig.initial().map((m) {
      if (!savedModules.containsKey(m.id)) return m;
      final r = savedModules[m.id]!;
      return m.copyWith(
        debloque:      (r['debloque'] as int) == 1,
        meilleurScore: r['meilleur_score'] as int,
        partiesJouees: r['parties_jouees'] as int,
        complete:      (r['complete'] as int) == 1,
      );
    }).toList();

    // Charger badges
    final badgesRows = await db.getBadges();
    final savedBadges = {for (var r in badgesRows) r['id'] as String: r};
    final badges = BadgesConfig.tous.map((b) {
      if (!savedBadges.containsKey(b.id)) return b;
      final r = savedBadges[b.id]!;
      return b.copyWith(
        obtenu: (r['obtenu'] as int) == 1,
        dateObtention: r['date_obtention'] != null
            ? DateTime.parse(r['date_obtention'])
            : null,
      );
    }).toList();

    // Charger XP
    final xpStr = await db.getSetting('xp');
    final xp = int.tryParse(xpStr ?? '0') ?? 0;

    // Partie en cours
    final partieEnCours       = await db.getSetting('partie_en_cours');
    final qStr                = await db.getSetting('question_sauvegardee');
    final questionSauvegardee = int.tryParse(qStr ?? '');

    state = ProgressionState(
      modules:             modules,
      badges:              badges,
      xp:                  xp,
      partieEnCours:       partieEnCours,
      questionSauvegardee: questionSauvegardee,
    );
  }

  Future<void> _sauvegarder() async {
    final db = DatabaseHelper.instance;
    for (final m in state.modules) {
      await db.upsertModule({
        'id':             m.id,
        'nom':            m.nom,
        'debloque':       m.debloque ? 1 : 0,
        'meilleur_score': m.meilleurScore,
        'parties_jouees': m.partiesJouees,
        'complete':       m.complete ? 1 : 0,
      });
    }
    for (final b in state.badges) {
      await db.upsertBadge({
        'id':             b.id,
        'obtenu':         b.obtenu ? 1 : 0,
        'date_obtention': b.dateObtention?.toIso8601String(),
      });
    }
    await db.setSetting('xp', state.xp.toString());
  }

  Future<List<Badge>> enregistrerResultat({
    required String moduleId,
    required int score,
    required int total,
    required int dureeSecondes,
  }) async {
    final pourcentage = total > 0 ? (score / total * 100).round() : 0;
    final nouveauxBadges = <Badge>[];

    final modules = state.modules.map((m) {
      if (m.id != moduleId) return m;
      return m.copyWith(
        meilleurScore: pourcentage > m.meilleurScore ? pourcentage : m.meilleurScore,
        partiesJouees: m.partiesJouees + 1,
        complete:      pourcentage >= ModulesConfig.seuilDeblocage,
      );
    }).toList();

    if (pourcentage >= ModulesConfig.seuilDeblocage) {
      final idx = ModulesConfig.ordre.indexOf(moduleId);
      if (idx >= 0 && idx < ModulesConfig.ordre.length - 1) {
        final prochainId = ModulesConfig.ordre[idx + 1];
        final i = modules.indexWhere((m) => m.id == prochainId);
        if (i >= 0 && !modules[i].debloque) {
          modules[i] = modules[i].copyWith(debloque: true);
        }
      }
    }

    int xpGagne = score * 10;
    if (pourcentage >= 60)   xpGagne += 50;
    if (dureeSecondes < 120) xpGagne += 20;
    final nouvelXp = state.xp + xpGagne;

    final totalParties = modules.fold(0, (s, m) => s + m.partiesJouees);
    final badges = state.badges.map((b) {
      if (b.obtenu) return b;
      bool gagne = false;
      switch (b.id) {
        case 'premier_pas':     gagne = totalParties >= 1; break;
        case 'patriote':        gagne = pourcentage >= 60; break;
        case 'revolutionnaire': gagne = pourcentage >= 80; break;
        case 'sankariste':
          gagne = modules.where((m) => m.id.startsWith('rdp_')).every((m) => m.complete);
          break;
        case 'panafricaniste':
          gagne = modules.every((m) => m.debloque);
          break;
        case 'eclair': gagne = dureeSecondes < 120; break;
      }
      if (gagne) {
        final nb = b.copyWith(obtenu: true, dateObtention: DateTime.now());
        nouveauxBadges.add(nb);
        return nb;
      }
      return b;
    }).toList();

    state = state.copyWith(modules: modules, badges: badges, xp: nouvelXp, clearPartie: true);
    await _sauvegarder();
    return nouveauxBadges;
  }

  Future<void> sauvegarderPartieEnCours({
    required String moduleId,
    required int indexQuestion,
  }) async {
    await DatabaseHelper.instance.setSetting('partie_en_cours', moduleId);
    await DatabaseHelper.instance.setSetting('question_sauvegardee', indexQuestion.toString());
    state = state.copyWith(partieEnCours: moduleId, questionSauvegardee: indexQuestion);
  }

  Future<void> effacerPartieEnCours() async {
    await DatabaseHelper.instance.setSetting('partie_en_cours', '');
    await DatabaseHelper.instance.setSetting('question_sauvegardee', '');
    state = state.copyWith(clearPartie: true);
  }

  ModuleProgression? getModule(String id) {
    try { return state.modules.firstWhere((m) => m.id == id); }
    catch (_) { return null; }
  }
}

final progressionProvider =
    StateNotifierProvider<ProgressionNotifier, ProgressionState>(
  (ref) => ProgressionNotifier(),
);
