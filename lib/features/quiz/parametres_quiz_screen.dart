import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/progression_provider.dart';
import '../../data/models/progression.dart';
import '../shared/main_scaffold.dart';

class ParametresQuizScreen extends ConsumerStatefulWidget {
  const ParametresQuizScreen({super.key});

  @override
  ConsumerState<ParametresQuizScreen> createState() =>
      _ParametresQuizScreenState();
}

class _ParametresQuizScreenState
    extends ConsumerState<ParametresQuizScreen> {
  String? _moduleSelectionne;
  String  _difficulte = 'toutes';
  int     _nombre     = 10;

  final _difficultes = [
    {'id': 'toutes',    'label': 'Toutes',    'couleur': AppColors.texteGris},
    {'id': 'facile',    'label': 'Facile',    'couleur': AppColors.facile},
    {'id': 'moyen',     'label': 'Moyen',     'couleur': AppColors.moyen},
    {'id': 'difficile', 'label': 'Difficile', 'couleur': AppColors.difficile},
  ];

  Color _couleurModule(String id) {
    final c = ModulesConfig.couleurs[id] ?? 'jaune';
    if (c == 'rdp')   return AppColors.primary;
    if (c == 'rpp')   return AppColors.primaryLight;
    return AppColors.secondary;
  }

  Future<void> _demarrer() async {
    if (_moduleSelectionne == null) return;
    final progression = ref.read(progressionProvider);
    final partieEnCours = progression.partieEnCours;

    if (partieEnCours == _moduleSelectionne &&
        progression.questionSauvegardee != null) {
      final reprendre = await _dialogReprendre();
      if (!mounted) return;
      if (reprendre == false) {
        await ref.read(progressionProvider.notifier).effacerPartieEnCours();
      }
    }

    await ref.read(quizProvider.notifier).chargerQuestions(
      module:     _moduleSelectionne!.split('_')[0],
      categorie:  _moduleSelectionne!.split('_').length > 1
          ? _moduleSelectionne!.split('_')[1]
          : 'toutes',
      difficulte: _difficulte,
      nombre:     _nombre,
    );

    if (!mounted) return;
    Navigator.pushNamed(context, '/quiz/jouer', arguments: {
      'moduleId':   _moduleSelectionne,
      'module':     _moduleSelectionne!.split('_')[0],
      'categorie':  _moduleSelectionne!.split('_').length > 1
          ? _moduleSelectionne!.split('_')[1]
          : 'toutes',
      'difficulte': _difficulte,
      'nombre':     _nombre,
    });
  }

  Future<bool?> _dialogReprendre() => showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: AppColors.fondCarte,
      title: const Text('Partie en cours',
        style: TextStyle(
          color: AppColors.texteClaire, fontWeight: FontWeight.w800)),
      content: const Text(
        'Vous avez une partie sauvegardée.\nVoulez-vous reprendre où vous vous étiez arrêté ?',
        style: TextStyle(color: AppColors.texteGris, height: 1.5)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Nouvelle partie',
            style: TextStyle(color: AppColors.texteGris))),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.vert),
          child: const Text('Reprendre',
            style: TextStyle(color: Colors.white))),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final progression   = ref.watch(progressionProvider);
    final modules       = progression.modules;
    final partieEnCours = progression.partieEnCours;

    return MainScaffold(
      titre: 'Quiz',
      routeActive: '/quiz/parametres',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CarteNiveau(progression: progression),
            const SizedBox(height: 24),

            const _SectionTitre(titre: 'Modules', emoji: '🏴'),
            const SizedBox(height: 12),
            ...modules.map((m) => _ModuleTile(
              module:         m,
              couleur:        _couleurModule(m.id),
              selectionne:    _moduleSelectionne == m.id,
              aPartieEnCours: partieEnCours == m.id,
              onTap: m.debloque
                  ? () => setState(() => _moduleSelectionne = m.id)
                  : null,
            )),

            const SizedBox(height: 24),

            const _SectionTitre(titre: 'Difficulté', emoji: '⚡'),
            const SizedBox(height: 12),
            Column(
              children: _difficultes.where((d) => d['id'] != 'toutes').map((d) {
                final sel     = _difficulte == d['id'];
                final couleur = d['couleur'] as Color;
                final emoji   = d['id'] == 'facile' ? '🌱'
                    : d['id'] == 'moyen' ? '⚡' : '🔥';
                final desc    = d['id'] == 'facile' ? 'Parfait pour débuter'
                    : d['id'] == 'moyen' ? 'Pour les connaisseurs' : 'Expert requis';
                return GestureDetector(
                  onTap: () => setState(() => _difficulte = d['id'] as String),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: sel
                          ? couleur.withValues(alpha: 0.08)
                          : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: sel ? couleur : AppColors.fondSecond,
                        width: sel ? 2 : 1),
                    ),
                    child: Row(
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d['label'] as String,
                                style: TextStyle(
                                  color: sel ? couleur : Theme.of(context).textTheme.bodyLarge!.color,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15)),
                              Text(desc,
                                style: TextStyle(
                                  color: sel ? couleur : AppColors.texteGris,
                                  fontSize: 11)),
                            ],
                          ),
                        ),
                        if (sel)
                          Icon(Icons.check_circle, color: couleur, size: 22)
                        else
                          const Icon(Icons.radio_button_unchecked,
                            color: AppColors.texteGris, size: 22),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            // Option toutes
            GestureDetector(
              onTap: () => setState(() => _difficulte = 'toutes'),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: _difficulte == 'toutes'
                      ? AppColors.texteGris.withValues(alpha: 0.08)
                      : Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _difficulte == 'toutes'
                        ? AppColors.texteGris : AppColors.fondSecond,
                    width: _difficulte == 'toutes' ? 2 : 1),
                ),
                child: Row(
                  children: [
                    const Text('🎯', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text('Toutes les difficultés',
                        style: TextStyle(
                          color: _difficulte == 'toutes'
                              ? AppColors.texteGris
                              : Theme.of(context).textTheme.bodyLarge!.color,
                          fontWeight: FontWeight.w700,
                          fontSize: 15)),
                    ),
                    if (_difficulte == 'toutes')
                      const Icon(Icons.check_circle,
                        color: AppColors.texteGris, size: 22)
                    else
                      const Icon(Icons.radio_button_unchecked,
                        color: AppColors.texteGris, size: 22),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            const _SectionTitre(titre: 'Questions', emoji: '🔢'),
            const SizedBox(height: 12),
            Row(
              children: [5, 10, 15, 18].map((n) {
                final sel = _nombre == n;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _nombre = n),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: sel
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sel ? AppColors.primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text('$n',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: sel ? AppColors.primary : AppColors.texteGris,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        )),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _moduleSelectionne != null ? _demarrer : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _moduleSelectionne != null
                      ? AppColors.primary
                      : AppColors.fondCarte,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  _moduleSelectionne != null
                      ? 'Lancer le Quiz →'
                      : 'Sélectionnez un module',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: _moduleSelectionne != null
                        ? Colors.white
                        : AppColors.texteGris,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ── Widgets ───────────────────────────────────────────────────────────────────

class _CarteNiveau extends StatelessWidget {
  final ProgressionState progression;
  const _CarteNiveau({required this.progression});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(progression.niveauEmoji,
                style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(progression.niveau,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w900,
                        fontSize: 16)),
                    Text('${progression.xp} XP',
                      style: const TextStyle(
                        color: AppColors.texteGris, fontSize: 12)),
                  ],
                ),
              ),
              Text('→ ${progression.xpProchain} XP',
                style: const TextStyle(
                  color: AppColors.texteGris, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progression.progressionNiveau,
              backgroundColor: AppColors.fondSombre,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  final ModuleProgression module;
  final Color couleur;
  final bool selectionne;
  final bool aPartieEnCours;
  final VoidCallback? onTap;

  const _ModuleTile({
    required this.module,
    required this.couleur,
    required this.selectionne,
    required this.aPartieEnCours,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final verrou = !module.debloque;
    final emoji  = ModulesConfig.emojis[module.id] ?? '📚';

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selectionne
              ? couleur.withValues(alpha: 0.1)
              : verrou
                  ? Theme.of(context).scaffoldBackgroundColor
                  : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selectionne
                ? couleur
                : AppColors.fondSecond,
            width: selectionne ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: verrou
                    ? AppColors.fondCarte
                    : couleur.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(verrou ? '🔒' : emoji,
                  style: const TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(module.nom,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: verrou
                              ? AppColors.texteGris
                              : selectionne
                                  ? couleur
                                  : Theme.of(context).textTheme.bodyLarge!.color,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        )),
                      ),
                      if (aPartieEnCours) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.moyen.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text('En cours',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.moyen,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            )),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (!verrou) ...[
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: module.meilleurScore / 100,
                              backgroundColor: AppColors.fondSombre,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                module.complete ? AppColors.vert : couleur),
                              minHeight: 4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${module.meilleurScore}%',
                          style: TextStyle(
                            color: module.complete
                                ? AppColors.vert : AppColors.texteGris,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          )),
                      ],
                    ),
                    if (module.partiesJouees > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text('${module.partiesJouees} partie(s)',
                          style: const TextStyle(
                            color: AppColors.texteGris, fontSize: 10)),
                      ),
                  ] else ...[
                    const Text(
                      'Obtenez ≥ 60% sur le module précédent',
                      style: TextStyle(
                        color: AppColors.texteGris, fontSize: 10)),
                  ],
                ],
              ),
            ),
            if (module.complete)
              const Icon(Icons.check_circle, color: AppColors.vert, size: 18)
            else if (selectionne)
              Icon(Icons.radio_button_checked, color: couleur, size: 18)
            else if (!verrou)
              const Icon(Icons.radio_button_unchecked,
                color: AppColors.texteGris, size: 18),
          ],
        ),
      ),
    );
  }
}

class _SectionTitre extends StatelessWidget {
  final String titre;
  final String emoji;
  const _SectionTitre({required this.titre, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Text(titre,
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge!.color,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          )),
      ],
    );
  }
}