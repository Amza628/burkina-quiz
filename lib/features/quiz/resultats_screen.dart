import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/colors.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/profil_provider.dart';
import '../../providers/historique_provider.dart';
import '../../providers/progression_provider.dart';
import '../../data/models/partie.dart';
import '../../data/models/badge.dart' as modeles;

class ResultatsScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> arguments;
  const ResultatsScreen({super.key, required this.arguments});

  @override
  ConsumerState<ResultatsScreen> createState() => _ResultatsScreenState();
}

class _ResultatsScreenState extends ConsumerState<ResultatsScreen> {
  bool _sauvegarde = false;
  List<modeles.Badge> _nouveauxBadges = [];
  late ConfettiController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = ConfettiController(duration: const Duration(seconds: 4));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sauvegarder();
      final args = widget.arguments;
      final score = args['score'] as int? ?? 0;
      final total = args['total'] as int? ?? 0;
      final pourcentage = total > 0 ? (score / total * 100).round() : 0;
      if (pourcentage >= 80) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) _confettiCtrl.play();
        });
      }
    });
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  Future<void> _partagerScore({
    required int score,
    required int total,
    required int pourcentage,
    required String mention,
    required String module,
  }) async {
    final texte = '''🇧🇫 Révolution Quiz — Burkina Faso

🏆 Module : $module
📊 Score : $score/$total ($pourcentage%)
🌟 Mention : $mention

Je teste mes connaissances sur la RDP et la RPP !
Rejoignez-moi sur Révolution Quiz 🎯''';

    await SharePlus.instance.share(ShareParams(text: texte));
  }

  Future<void> _sauvegarder() async {
    if (_sauvegarde) return;
    _sauvegarde = true;
    final args = widget.arguments;

    final score    = args['score']    as int?    ?? 0;
    final total    = args['total']    as int?    ?? 0;
    final duree    = args['duree']    as int?    ?? 0;
    final moduleId = args['moduleId'] as String? ?? 'rdp_ideaux';

    final partie = Partie(
      id:         DateTime.now().millisecondsSinceEpoch.toString(),
      module:     args['module']     ?? 'rdp',
      categorie:  args['categorie']  ?? 'toutes',
      difficulte: args['difficulte'] ?? 'toutes',
      score:      score,
      total:      total,
      date:       DateTime.now(),
      reponses:   {},
    );
    await ref.read(historiqueProvider.notifier).ajouterPartie(partie);

    await ref.read(profilProvider.notifier).mettreAJourStats(
      nouveauScore: score,
      total:        total,
    );

    final nouveauxBadges = await ref
        .read(progressionProvider.notifier)
        .enregistrerResultat(
          moduleId:      moduleId,
          score:         score,
          total:         total,
          dureeSecondes: duree,
        );

    if (mounted) setState(() => _nouveauxBadges = nouveauxBadges);
  }

  @override
  Widget build(BuildContext context) {
    final args        = widget.arguments;
    final score       = args['score']       as int?  ?? 0;
    final total       = args['total']       as int?  ?? 0;
    final duree       = args['duree']       as int?  ?? 0;
    final tempsEcoule = args['tempsEcoule'] as bool? ?? false;
    final pourcentage = total > 0 ? (score / total * 100).round() : 0;
    final progression = ref.watch(progressionProvider);

    final (mentionTexte, mentionCouleur) = pourcentage >= 80
        ? ('Revolutionnaire ! 🌟', AppColors.secondary)
        : pourcentage >= 60
            ? ('Patriote engagé ✊', AppColors.vert)
            : pourcentage >= 40
                ? ('En apprentissage 📚', AppColors.moyen)
                : ('Continuez l\'effort 💪', AppColors.rouge);

    final mm       = duree ~/ 60;
    final ss       = duree % 60;
    final dureeStr = '${mm}m ${ss.toString().padLeft(2, '0')}s';

    return Stack(
      children: [
        Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              const SizedBox(height: 12),

              // Avertissement temps écoulé
              if (tempsEcoule)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.moyen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.moyen.withValues(alpha: 0.4)),
                  ),
                  child: const Row(
                    children: [
                      Text('⏱️', style: TextStyle(fontSize: 18)),
                      SizedBox(width: 10),
                      Text(
                        'Temps écoulé — partie terminée automatiquement',
                        style: TextStyle(
                          color: AppColors.moyen,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

              // Mention
              Text(
                mentionTexte,
                style: TextStyle(
                  color: mentionCouleur,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Durée : $dureeStr',
                style: const TextStyle(
                    color: AppColors.texteGris, fontSize: 12),
              ),

              const SizedBox(height: 28),

              // Score circulaire
              _ScoreCirculaire(
                pourcentage: pourcentage,
                score: score,
                total: total,
                couleur: mentionCouleur,
              ),

              const SizedBox(height: 20),

              // XP
              _CarteXP(
                xp:         progression.xp,
                niveau:     progression.niveau,
                emoji:      progression.niveauEmoji,
                progNiveau: progression.progressionNiveau,
              ),

              // Nouveaux badges
              if (_nouveauxBadges.isNotEmpty) ...[
                const SizedBox(height: 16),
                _CarteBadges(badges: _nouveauxBadges),
              ],

              const SizedBox(height: 20),

              // Graphique barres
              _GraphiqueBarres(
                questions: args['questions'] ?? [],
                reponses:  args['reponses']  ?? {},
              ),

              const SizedBox(height: 28),

              // Conseil si score insuffisant
              if (pourcentage < 60)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: AppColors.moyen.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppColors.moyen.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    children: [
                      Text('💡', style: TextStyle(fontSize: 16)),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Obtenez ≥ 60% pour débloquer le module suivant. '
                          'Vous pouvez reprendre à tout moment !',
                          style: TextStyle(
                            color: AppColors.moyen,
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Boutons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    ref.read(quizProvider.notifier).reinitialiser();
                    Navigator.pushReplacementNamed(
                        context, '/quiz/parametres');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text(
                    'Rejouer',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final questions = args['questions'] ?? [];
                    final reponses  = args['reponses']  ?? {};
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => _RevueReponsesScreen(
                        questions: questions,
                        reponses:  reponses,
                      ),
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Revoir les réponses 📋',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: Colors.white,
                    )),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _partagerScore(
                    score:       score,
                    total:       total,
                    pourcentage: pourcentage,
                    mention:     mentionTexte,
                    module:      args['moduleId'] ?? 'rdp_ideaux',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.fondSecond,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.share, color: AppColors.primary, size: 18),
                      SizedBox(width: 8),
                      Text('Partager mon score',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: AppColors.primary,
                        )),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(quizProvider.notifier).reinitialiser();
                    Navigator.pushNamedAndRemoveUntil(
                        context, '/accueil', (_) => false);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.texteGris),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text(
                    'Accueil',
                    style: TextStyle(
                      color: AppColors.texteGris,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
        // Confetti en haut au centre
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiCtrl,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 30,
            maxBlastForce: 20,
            minBlastForce: 8,
            emissionFrequency: 0.08,
            gravity: 0.3,
            colors: const [
              Color(0xFFc9a227), // or
              Color(0xFF1a5f4a), // vert
              Color(0xFF2d8b6e), // vert clair
              Color(0xFFffffff), // blanc
              Color(0xFF0d3d2e), // vert fonce
            ],
          ),
        ),
      ],
    );
  }
}

// ── _ScoreCirculaire ─────────────────────────────────────────────────────────
class _ScoreCirculaire extends StatelessWidget {
  final int pourcentage;
  final int score;
  final int total;
  final Color couleur;

  const _ScoreCirculaire({
    required this.pourcentage,
    required this.score,
    required this.total,
    required this.couleur,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;

    return Container(
      width: 180, height: 180,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Cercle extérieur progress
          SizedBox(
            width: 180, height: 180,
            child: CircularProgressIndicator(
              value: pourcentage / 100,
              strokeWidth: 14,
              backgroundColor: AppColors.fondSecond,
              valueColor: AlwaysStoppedAnimation<Color>(couleur),
              strokeCap: StrokeCap.round,
            ),
          ),
          // Cercle intérieur blanc
          Container(
            width: 140, height: 140,
            decoration: BoxDecoration(
              color: cardColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: couleur.withValues(alpha: 0.15),
                  blurRadius: 12,
                  spreadRadius: 2),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$pourcentage%',
                  style: TextStyle(
                    color: couleur,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$score / $total',
                  style: const TextStyle(
                    color: AppColors.texteGris,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── _CarteXP ──────────────────────────────────────────────────────────────────
class _CarteXP extends StatelessWidget {
  final int xp;
  final String niveau;
  final String emoji;
  final double progNiveau;

  const _CarteXP({
    required this.xp,
    required this.niveau,
    required this.emoji,
    required this.progNiveau,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                'Niveau : $niveau',
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Text(
                '$xp XP total',
                style: const TextStyle(
                    color: AppColors.texteGris, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progNiveau,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.secondary),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

// ── _CarteBadges ──────────────────────────────────────────────────────────────
class _CarteBadges extends StatelessWidget {
  final List<modeles.Badge> badges;

  const _CarteBadges({required this.badges});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🏅 Nouveau(x) badge(s) !',
            style: TextStyle(
              color: AppColors.secondary,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          ...badges.map((modeles.Badge b) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Text(b.emoji,
                        style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.titre,
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyLarge!.color,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            b.description,
                            style: const TextStyle(
                              color: AppColors.texteGris,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ── _GraphiqueBarres ──────────────────────────────────────────────────────────
class _GraphiqueBarres extends StatelessWidget {
  final List<dynamic> questions;
  final Map<String, dynamic> reponses;

  const _GraphiqueBarres(
      {required this.questions, required this.reponses});

  @override
  Widget build(BuildContext context) {
    final Map<String, int> total =
        {'facile': 0, 'moyen': 0, 'difficile': 0};
    final Map<String, int> correct =
        {'facile': 0, 'moyen': 0, 'difficile': 0};

    for (final q in questions) {
      final diff = q.difficulte as String;
      if (!total.containsKey(diff)) continue;
      total[diff] = (total[diff] ?? 0) + 1;
      final rep = reponses[q.id];
      if (rep != null && rep == q.bonneReponse) {
        correct[diff] = (correct[diff] ?? 0) + 1;
      }
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.fondSecond),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resultats par difficulte',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge!.color,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 130,
            child: BarChart(BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: 10,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (v, _) {
                      const labels = ['Facile', 'Moyen', 'Difficile'];
                      const colors = [
                        AppColors.facile,
                        AppColors.moyen,
                        AppColors.difficile,
                      ];
                      final i = v.toInt();
                      if (i < 0 || i > 2) return const SizedBox();
                      return Text(
                        labels[i],
                        style: TextStyle(
                          color: colors[i],
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: [
                _barGroup(0, correct['facile']!.toDouble(),
                    total['facile']!.toDouble(), AppColors.facile),
                _barGroup(1, correct['moyen']!.toDouble(),
                    total['moyen']!.toDouble(), AppColors.moyen),
                _barGroup(2, correct['difficile']!.toDouble(),
                    total['difficile']!.toDouble(), AppColors.difficile),
              ],
            )),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _barGroup(
      int x, double correct, double total, Color color) {
    return BarChartGroupData(x: x, barRods: [
      BarChartRodData(
        toY: total == 0 ? 0.5 : total,
        color: color.withValues(alpha: 0.2),
        width: 26,
        borderRadius: BorderRadius.circular(6),
        rodStackItems: [
          BarChartRodStackItem(0, correct, color),
        ],
      ),
    ]);
  }
}

// ── Ecran Revue des Reponses ──────────────────────────────────────────────────
class _RevueReponsesScreen extends StatelessWidget {
  final List<dynamic> questions;
  final Map<dynamic, dynamic> reponses;

  const _RevueReponsesScreen({
    required this.questions,
    required this.reponses,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text('Revue des réponses',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: questions.length,
        itemBuilder: (context, i) {
          final q = questions[i];
          final reponseDonnee = reponses[q.id];
          final estCorrecte = reponseDonnee == q.bonneReponse;
          final couleur = reponseDonnee == null
              ? AppColors.texteGris
              : estCorrecte ? AppColors.facile : AppColors.difficile;
          final emoji = reponseDonnee == null ? '⏭' : estCorrecte ? '✅' : '❌';

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: couleur.withValues(alpha: 0.4), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text('Question ${i + 1}',
                      style: TextStyle(
                        color: couleur,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: couleur.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        reponseDonnee == null
                            ? 'Non répondue'
                            : estCorrecte ? 'Correcte' : 'Incorrecte',
                        style: TextStyle(
                          color: couleur,
                          fontSize: 10,
                          fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(q.enonce,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.5)),
                const SizedBox(height: 10),
                ...List.generate(q.options.length, (j) {
                  final estBonne   = j == q.bonneReponse;
                  final estChoisie = j == reponseDonnee;
                  Color bg  = Colors.transparent;
                  Color brd = AppColors.fondSecond;
                  Color txt = AppColors.texteGris;

                  if (estBonne) {
                    bg  = AppColors.facile.withValues(alpha: 0.1);
                    brd = AppColors.facile;
                    txt = AppColors.facile;
                  } else if (estChoisie && !estBonne) {
                    bg  = AppColors.difficile.withValues(alpha: 0.1);
                    brd = AppColors.difficile;
                    txt = AppColors.difficile;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: brd),
                    ),
                    child: Row(
                      children: [
                        Text(['A','B','C','D'][j],
                          style: TextStyle(
                            color: txt,
                            fontWeight: FontWeight.w700,
                            fontSize: 11)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(q.options[j],
                            style: TextStyle(
                              color: txt, fontSize: 12))),
                        if (estBonne)
                          const Text('✓',
                            style: TextStyle(
                              color: AppColors.facile,
                              fontWeight: FontWeight.w900)),
                        if (estChoisie && !estBonne)
                          const Text('✗',
                            style: TextStyle(
                              color: AppColors.difficile,
                              fontWeight: FontWeight.w900)),
                      ],
                    ),
                  );
                }),
                if (q.explication.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('💡 ',
                          style: TextStyle(fontSize: 12)),
                        Expanded(
                          child: Text(q.explication,
                            style: const TextStyle(
                              color: AppColors.texteGris,
                              fontSize: 11,
                              height: 1.5))),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
