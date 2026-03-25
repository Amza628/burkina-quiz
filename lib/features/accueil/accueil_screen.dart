import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/theme_helper.dart';
import '../../providers/profil_provider.dart';
import '../../providers/progression_provider.dart';
import '../shared/main_scaffold.dart';

class AccueilScreen extends ConsumerWidget {
  const AccueilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profil     = ref.watch(profilProvider);
    final progression = ref.watch(progressionProvider);
    final isDark     = TH.isDark(context);
    final texte      = TH.texte(context);
    final gris       = TH.gris(context);
    final carte      = TH.carte(context);

    return MainScaffold(
      titre: 'Accueil',
      routeActive: '/accueil',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Hero Section ─────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? AppColors.fondCarte : AppColors.primary,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Bienvenue,',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 14)),
                            Text(profil?.pseudo ?? 'Patriote',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${progression.niveauEmoji} ${progression.niveau} · ${progression.xp} XP',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 52, height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.4)),
                        ),
                        child: Center(
                          child: Text(profil?.avatar ?? '👤',
                            style: const TextStyle(fontSize: 26))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('Prêt à apprendre ?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(
                    'Testez vos connaissances sur la revolution du Burkina Faso et devenez un expert de l\'histoire.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                      height: 1.5)),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pushNamed(
                        context, '/quiz/parametres'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('▶  Commencer le Quiz',
                        style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),

            // ── Feature Grid ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Que voulez-vous faire ?',
                    style: TextStyle(
                      color: texte,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _FeatureCard(
                            emoji: '📖', titre: 'Apprentissage',
                            desc: 'Ideaux & valeurs',
                            couleur: AppColors.primary,
                            carte: carte, texte: texte, gris: gris,
                            onTap: () => Navigator.pushNamed(context, '/apprentissage'),
                          )),
                          const SizedBox(width: 14),
                          Expanded(child: _FeatureCard(
                            emoji: '📊', titre: 'Statistiques',
                            desc: 'Suivi progression',
                            couleur: AppColors.secondary,
                            carte: carte, texte: texte, gris: gris,
                            onTap: () => Navigator.pushNamed(context, '/historique'),
                          )),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _FeatureCard(
                            emoji: '📜', titre: 'Histoire',
                            desc: 'RDP → RPP',
                            couleur: AppColors.rdp,
                            carte: carte, texte: texte, gris: gris,
                            onTap: () => Navigator.pushNamed(context, '/histoire'),
                          )),
                          const SizedBox(width: 14),
                          Expanded(child: _FeatureCard(
                            emoji: '🏆', titre: 'Classement',
                            desc: 'Meilleurs scores',
                            couleur: AppColors.rpp,
                            carte: carte, texte: texte, gris: gris,
                            onTap: () => Navigator.pushNamed(context, '/classement'),
                          )),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Boutons secondaires ───────────────────────
                  _OutlineButton(
                    emoji: '👤',
                    label: 'Mon Profil',
                    couleur: AppColors.primary,
                    carte: carte,
                    onTap: () => Navigator.pushNamed(context, '/profil'),
                  ),
                  const SizedBox(height: 10),

                  // ── Citation ─────────────────────────────────
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: carte,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.secondary.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Text('💬',
                          style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            "Osez inventer l'avenir. - Thomas Sankara",
                            style: TextStyle(
                              color: gris,
                              fontSize: 12,
                              fontStyle: FontStyle.italic)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String emoji;
  final String titre;
  final String desc;
  final Color couleur;
  final Color carte;
  final Color texte;
  final Color gris;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.emoji, required this.titre, required this.desc,
    required this.couleur, required this.carte, required this.texte,
    required this.gris, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 90,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: carte,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: couleur.withValues(alpha: 0.25), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: couleur.withValues(alpha: 0.08),
              blurRadius: 8, spreadRadius: 1),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: couleur.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10)),
              child: Center(
                child: Text(emoji,
                  style: const TextStyle(fontSize: 18))),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(titre,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: texte,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
                  Text(desc,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: couleur,
                      fontSize: 10,
                      fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  final String emoji;
  final String label;
  final Color couleur;
  final Color carte;
  final VoidCallback onTap;

  const _OutlineButton({
    required this.emoji, required this.label,
    required this.couleur, required this.carte, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        decoration: BoxDecoration(
          color: carte,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: couleur, width: 1.5),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 12),
            Text(label,
              style: TextStyle(
                color: couleur,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios,
              color: couleur, size: 14),
          ],
        ),
      ),
    );
  }
}
