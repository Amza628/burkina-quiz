import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/theme_helper.dart';
import '../../providers/historique_provider.dart';
import '../../providers/progression_provider.dart';
import '../shared/main_scaffold.dart';

class HistoriqueScreen extends ConsumerWidget {
  const HistoriqueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historique  = ref.watch(historiqueProvider);
    final progression = ref.watch(progressionProvider);
    final parties     = historique.reversed.toList();
    final carte       = TH.carte(context);
    final texte       = TH.texte(context);
    final gris        = TH.gris(context);
    final fond        = TH.fond(context);

    final scoreMoyen = parties.isEmpty ? 0 :
        (parties.map((p) => p.pourcentage).reduce((a, b) => a + b) / parties.length).round();
    final tempsTotal = parties.fold(0, (sum, p) => sum + (p.total * 30));
    final heures     = tempsTotal ~/ 3600;
    final minutes    = (tempsTotal % 3600) ~/ 60;
    final tempsStr   = heures > 0 ? "${heures}h ${minutes}m" : "${minutes}m";

    return MainScaffold(
      titre: 'Historique',
      routeActive: '/historique',
      child: parties.isEmpty
          ? _Vide(fond: fond, texte: texte, gris: gris)
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ── 4 metriques ──────────────────────────────
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _MetriqueCard(
                            valeur: '${parties.length}',
                            label: 'Quiz completes',
                            couleur: AppColors.primary,
                            carte: carte, texte: texte, gris: gris)),
                          const SizedBox(width: 12),
                          Expanded(child: _MetriqueCard(
                            valeur: '$scoreMoyen%',
                            label: 'Score moyen',
                            couleur: AppColors.success,
                            carte: carte, texte: texte, gris: gris)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _MetriqueCard(
                            valeur: tempsStr,
                            label: 'Temps total',
                            couleur: AppColors.secondary,
                            carte: carte, texte: texte, gris: gris)),
                          const SizedBox(width: 12),
                          Expanded(child: _MetriqueCard(
                            valeur: progression.niveauEmoji,
                            label: progression.niveau,
                            couleur: AppColors.rpp,
                            carte: carte, texte: texte, gris: gris)),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ── Tableau ───────────────────────────────────
                  Text('Toutes les parties',
                    style: TextStyle(
                      color: texte,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: carte,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.fondSecond.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      children: [
                        // En-tete tableau
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16)),
                          ),
                          child: Row(
                            children: [
                              Expanded(flex: 3, child: Text('Module',
                                style: TextStyle(color: gris,
                                  fontSize: 11, fontWeight: FontWeight.w700))),
                              Expanded(flex: 2, child: Text('Questions',
                                style: TextStyle(color: gris,
                                  fontSize: 11, fontWeight: FontWeight.w700),
                                textAlign: TextAlign.center)),
                              Expanded(flex: 1, child: Text('Score',
                                style: TextStyle(color: gris,
                                  fontSize: 11, fontWeight: FontWeight.w700),
                                textAlign: TextAlign.right)),
                            ],
                          ),
                        ),

                        // Lignes
                        ...parties.asMap().entries.map((entry) {
                          final i = entry.key;
                          final p = entry.value;
                          final couleur = p.pourcentage >= 80
                              ? AppColors.success
                              : p.pourcentage >= 60
                                  ? AppColors.secondary
                                  : AppColors.error;
                          final isLast = i == parties.length - 1;

                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: i.isEven
                                  ? Colors.transparent
                                  : AppColors.primary.withValues(alpha: 0.03),
                              borderRadius: isLast
                                  ? const BorderRadius.only(
                                      bottomLeft: Radius.circular(16),
                                      bottomRight: Radius.circular(16))
                                  : null,
                              border: !isLast ? Border(
                                bottom: BorderSide(
                                  color: AppColors.fondSecond.withValues(alpha: 0.4)),
                              ) : null,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${p.module.toUpperCase()} · ${p.categorie}',
                                        style: TextStyle(
                                          color: texte,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700)),
                                      Text(
                                        '${p.difficulte} · ${_formatDate(p.date)}',
                                        style: TextStyle(
                                          color: gris, fontSize: 10)),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    '${p.score}/${p.total}',
                                    style: TextStyle(
                                      color: gris, fontSize: 12),
                                    textAlign: TextAlign.center),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: couleur.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8)),
                                    child: Text(
                                      '${p.pourcentage}%',
                                      style: TextStyle(
                                        color: couleur,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700),
                                      textAlign: TextAlign.center),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, "0")}/${d.month.toString().padLeft(2, "0")}';
}

class _MetriqueCard extends StatelessWidget {
  final String valeur;
  final String label;
  final Color couleur;
  final Color carte;
  final Color texte;
  final Color gris;

  const _MetriqueCard({
    required this.valeur, required this.label, required this.couleur,
    required this.carte, required this.texte, required this.gris,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: carte,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: couleur.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(valeur,
            style: TextStyle(
              color: couleur,
              fontSize: 20,
              fontWeight: FontWeight.w800)),
          Text(label,
            style: TextStyle(
              color: gris, fontSize: 11)),
        ],
      ),
    );
  }
}

class _Vide extends StatelessWidget {
  final Color fond;
  final Color texte;
  final Color gris;
  const _Vide({required this.fond, required this.texte, required this.gris});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("📊", style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text("Aucune partie jouee",
            style: TextStyle(
              color: texte, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text("Lancez votre premier quiz !",
            style: TextStyle(color: gris, fontSize: 13)),
        ],
      ),
    );
  }
}
