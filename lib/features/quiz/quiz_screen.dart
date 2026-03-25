import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';
import '../../core/constants/colors.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/progression_provider.dart';

class QuizScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> arguments;
  const QuizScreen({super.key, required this.arguments});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late int _dureeMax;
  late int _secondesRestants;
  Timer? _timer;
  final _debut = DateTime.now();
  final _audio = AudioPlayer();
  bool _enPause = false;

  int _calculerDuree(int n) {
    if (n <= 5)  return 90;   // 5q  = 1min30
    if (n <= 10) return 150;  // 10q = 2min30
    if (n <= 15) return 210;  // 15q = 3min30
    return 270;               // 18q = 4min30
  }

  @override
  void initState() {
    super.initState();
    final nombre = widget.arguments['nombre'] as int? ?? 10;
    _dureeMax = _calculerDuree(nombre);
    _secondesRestants = _dureeMax;
    _demarrerChrono();
  }

  void _togglePause() {
    setState(() => _enPause = !_enPause);
    if (_enPause) {
      _timer?.cancel();
    } else {
      _demarrerChrono();
    }
  }

  void _demarrerChrono() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondesRestants--);
      if (_secondesRestants <= 0) _tempsEcoule();
    });
  }

  void _tempsEcoule() {
    _timer?.cancel();
    final state = ref.read(quizProvider);
    final moduleId = widget.arguments['moduleId'] ?? 'rdp_ideaux';
    ref.read(progressionProvider.notifier).sauvegarderPartieEnCours(
      moduleId:      moduleId,
      indexQuestion: state.indexCourant,
    );
    if (!mounted) return;
    _allerResultats(tempsEcoule: true);
  }

  void _allerResultats({bool tempsEcoule = false}) {
    final state  = ref.read(quizProvider);
    final duree  = DateTime.now().difference(_debut).inSeconds;
    final args   = widget.arguments;
    Navigator.pushReplacementNamed(
      context, '/quiz/resultats',
      arguments: {
        ...args,
        'score':       state.score,
        'total':       state.questions.length,
        'pourcentage': state.pourcentage,
        'reponses':    state.reponsesDonnees,
        'questions':   state.questions,
        'duree':       duree,
        'tempsEcoule': tempsEcoule,
      },
    );
  }

  // ── Vibration ──────────────────────────────────────────────────────────────
  Future<void> _vibrerBonne() async {
    _audio.play(AssetSource('sounds/bonne_reponse.wav'));
    final peut = await Vibration.hasVibrator();
    if (!peut) return;
    Vibration.vibrate(duration: 80, amplitude: 80);
  }

  Future<void> _vibrerMauvaise() async {
    _audio.play(AssetSource('sounds/mauvaise_reponse.wav'));
    final peut = await Vibration.hasVibrator();
    if (!peut) return;
    Vibration.vibrate(pattern: [0, 120, 80, 120]);
  }

  void _repondre(int index) {
    final state = ref.read(quizProvider);
    final q     = state.questionCourante!;
    ref.read(quizProvider.notifier).repondre(index);
    if (index == q.bonneReponse) {
      _vibrerBonne();
    } else {
      _vibrerMauvaise();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audio.dispose();
    Vibration.cancel();
    super.dispose();
  }

  String get _chronoFormate {
    final m = _secondesRestants ~/ 60;
    final s = _secondesRestants % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Color get _chronoCouleur {
    if (_secondesRestants <= 30) return AppColors.difficile;
    if (_secondesRestants <= 60) return AppColors.moyen;
    return AppColors.vert;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(quizProvider);

    if (state.chargement) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.secondary)),
      );
    }

    if (state.questions.isEmpty) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('😕', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 16),
              const Text('Aucune question disponible',
                style: TextStyle(color: AppColors.texteClaire, fontSize: 16)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context, '/accueil', (r) => false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary),
                child: const Text('Retour au menu',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      );
    }

    if (state.estTermine) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _timer?.cancel();
        _allerResultats();
      });
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.secondary)),
      );
    }

    final q              = state.questionCourante!;
    final reponseChoisie = state.reponsesDonnees[q.id];
    final numero         = state.indexCourant + 1;
    final total          = state.questions.length;
    final progression    = numero / total;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => _confirmerQuitter(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.close,
                            color: AppColors.texteGris, size: 18),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _togglePause,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _enPause
                                ? AppColors.primary.withValues(alpha: 0.15)
                                : Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(10),
                            border: _enPause
                                ? Border.all(color: AppColors.primary.withValues(alpha: 0.5))
                                : null,
                          ),
                          child: Icon(
                            _enPause ? Icons.play_arrow : Icons.pause,
                            color: _enPause ? AppColors.primary : AppColors.texteGris,
                            size: 18),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progression,
                            backgroundColor: AppColors.fondSecond,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text('$numero/$total',
                        style: const TextStyle(
                          color: AppColors.texteGris,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        )),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: _chronoCouleur.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _chronoCouleur.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.timer_outlined,
                              color: _chronoCouleur, size: 14),
                            const SizedBox(width: 4),
                            Text(_chronoFormate,
                              style: TextStyle(
                                color: _chronoCouleur,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()],
                              )),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      _BadgeCategorie(
                        categorie:  q.categorie,
                        difficulte: q.difficulte,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Overlay Pause ───────────────────────────────────────
            if (_enPause)
              Expanded(
                child: Container(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('⏸', style: TextStyle(fontSize: 64)),
                        const SizedBox(height: 16),
                        Text('Quiz en pause',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyLarge!.color,
                            fontSize: 20,
                            fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        const Text('Appuyez sur ▶ pour reprendre',
                          style: TextStyle(
                            color: AppColors.texteGris, fontSize: 13)),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _togglePause,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 14)),
                          child: const Text('Reprendre →',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700))),
                      ],
                    ),
                  ),
                ),
              ),
            if (!_enPause)
            // ── Corps ───────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Text(q.enonce,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.6,
                        )),
                    ),
                    const SizedBox(height: 20),

                    ...List.generate(q.options.length, (i) {
                      Color bordure = AppColors.fondSecond;
                      Color fond    = Theme.of(context).cardColor;
                      Color texte   = (Theme.of(context).textTheme.bodyLarge!.color)!;
                      Widget? icone;

                      if (reponseChoisie != null) {
                        if (i == q.bonneReponse) {
                          bordure = AppColors.facile;
                          fond    = AppColors.facile.withValues(alpha: 0.12);
                          texte   = AppColors.facile;
                          icone   = const Icon(Icons.check_circle,
                            color: AppColors.facile, size: 20);
                        } else if (i == reponseChoisie) {
                          bordure = AppColors.difficile;
                          fond    = AppColors.difficile.withValues(alpha: 0.12);
                          texte   = AppColors.difficile;
                          icone   = const Icon(Icons.cancel,
                            color: AppColors.difficile, size: 20);
                        } else {
                          texte = AppColors.texteSombre;
                        }
                      }

                      return GestureDetector(
                        onTap: reponseChoisie == null && !_enPause
                            ? () => _repondre(i)
                            : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: fond,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: bordure, width: 2),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 30, height: 30,
                                decoration: BoxDecoration(
                                  color: bordure.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: bordure),
                                ),
                                child: Center(
                                  child: Text(['A','B','C','D'][i],
                                    style: TextStyle(
                                      color: texte,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    )),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(q.options[i],
                                  style: TextStyle(
                                    color: texte,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    height: 1.4,
                                  )),
                              ),
                              if (icone != null) ...[
                                const SizedBox(width: 8),
                                icone,
                              ],
                            ],
                          ),
                        ),
                      );
                    }),

                    if (reponseChoisie != null) ...[
                      const SizedBox(height: 6),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: reponseChoisie == q.bonneReponse
                              ? AppColors.facile.withValues(alpha: 0.08)
                              : AppColors.difficile.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: reponseChoisie == q.bonneReponse
                                ? AppColors.facile : AppColors.difficile),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reponseChoisie == q.bonneReponse
                                  ? '✓ Bonne réponse !'
                                  : '✗ Mauvaise réponse',
                              style: TextStyle(
                                color: reponseChoisie == q.bonneReponse
                                    ? AppColors.facile : AppColors.difficile,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              )),
                            const SizedBox(height: 6),
                            Text(q.explication,
                              style: TextStyle(
                                color: Theme.of(context).textTheme.bodyLarge!.color,
                                fontSize: 12,
                                height: 1.6,
                              )),
                            if (q.citation != null) ...[
                              const SizedBox(height: 8),
                              Text(q.citation!,
                                style: const TextStyle(
                                  color: AppColors.secondary,
                                  fontSize: 11,
                                  fontStyle: FontStyle.italic,
                                )),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // ── Bouton suivant ───────────────────────────────────────
            if (reponseChoisie != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () =>
                        ref.read(quizProvider.notifier).questionSuivante(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      state.estDerniereQuestion
                          ? 'Voir les résultats →'
                          : 'Question suivante →',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _confirmerQuitter(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text('Quitter le quiz ?',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge!.color, fontWeight: FontWeight.w800)),
        content: const Text(
          'Votre progression sera sauvegardee. Vous pourrez reprendre plus tard.',
          style: TextStyle(color: AppColors.texteGris)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continuer',
              style: TextStyle(color: AppColors.primary))),
          ElevatedButton(
            onPressed: () {
              _timer?.cancel();
              final state  = ref.read(quizProvider);
              final module = widget.arguments['moduleId'] ?? 'rdp_ideaux';
              ref.read(progressionProvider.notifier).sauvegarderPartieEnCours(
                moduleId:      module,
                indexQuestion: state.indexCourant,
              );
              ref.read(quizProvider.notifier).reinitialiser();
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context, '/accueil', (r) => false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.rouge),
            child: const Text('Quitter',
              style: TextStyle(color: Colors.white))),
        ],
      ),
    );
  }
}

// ── Widgets utilitaires ───────────────────────────────────────────────────────
class _BadgeCategorie extends StatelessWidget {
  final String categorie;
  final String difficulte;
  const _BadgeCategorie(
      {required this.categorie, required this.difficulte});

  @override
  Widget build(BuildContext context) {
    final couleur = difficulte == 'facile'
        ? AppColors.facile
        : difficulte == 'moyen'
            ? AppColors.moyen
            : AppColors.difficile;
    return Row(
      children: [
        _chip(categorie.toUpperCase(), AppColors.secondary),
        const SizedBox(width: 6),
        _chip(difficulte.toUpperCase(), couleur),
      ],
    );
  }

  Widget _chip(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: color.withValues(alpha: 0.4)),
    ),
    child: Text(label,
      style: TextStyle(
        color: color,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      )),
  );
}
