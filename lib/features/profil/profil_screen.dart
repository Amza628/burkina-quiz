import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/theme_helper.dart';
import '../../providers/profil_provider.dart';
import '../../providers/historique_provider.dart';
import '../../providers/progression_provider.dart';
import '../../providers/theme_provider.dart';
import '../../data/models/utilisateur.dart';
import '../../data/models/badge.dart' as modeles;
import '../shared/main_scaffold.dart';

class ProfilScreen extends ConsumerWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profil      = ref.watch(profilProvider);
    final historique  = ref.watch(historiqueProvider);
    final progression = ref.watch(progressionProvider);
    final themeMode   = ref.watch(themeProvider);
    final estSombre   = themeMode == ThemeMode.dark;

    final carte  = TH.carte(context);
    final texte  = TH.texte(context);
    final gris   = TH.gris(context);
    final second = TH.second(context);

    final totalParties  = historique.length;
    final meilleurScore = historique.isEmpty ? 0
        : historique.map((p) => p.pourcentage).reduce((a, b) => a > b ? a : b);
    final moyenneScore  = historique.isEmpty ? 0
        : (historique.map((p) => p.pourcentage).reduce((a, b) => a + b) /
            historique.length).round();
    final badgesObtenus = progression.badges.where((b) => b.obtenu).toList();

    return MainScaffold(
      titre: 'Profil',
      routeActive: '/profil',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // ── Carte profil ──────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: carte,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  Text(_avatarEmoji(profil?.avatar ?? 'avatar1'),
                      style: const TextStyle(fontSize: 56)),
                  const SizedBox(height: 12),
                  Text(profil?.pseudo ?? 'Patriote',
                    style: const TextStyle(color: AppColors.primary,
                        fontSize: 20, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('Membre depuis ${_formatDate(profil?.dateInscription)}',
                    style: TextStyle(color: gris, fontSize: 12)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(progression.niveauEmoji,
                            style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text('${progression.niveau} — ${progression.xp} XP',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.primary,
                                fontWeight: FontWeight.w800, fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Bouton modifier ──
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _ouvrirEdition(context, ref, profil),
                      icon: const Icon(Icons.edit_outlined,
                          color: AppColors.secondary, size: 18),
                      label: const Text('Modifier le profil',
                        style: TextStyle(color: AppColors.primary,
                            fontWeight: FontWeight.w700)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                            color: AppColors.primary.withValues(alpha: 0.4)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Stats ──────────────────────────────────────────────
            Row(
              children: [
                _StatCard(valeur: '$totalParties', label: 'Parties',
                    couleur: AppColors.vert),
                const SizedBox(width: 12),
                _StatCard(valeur: '$meilleurScore%', label: 'Meilleur',
                    couleur: AppColors.primary),
                const SizedBox(width: 12),
                _StatCard(valeur: '$moyenneScore%', label: 'Moyenne',
                    couleur: AppColors.rouge),
              ],
            ),

            const SizedBox(height: 20),

            // ── Progression modules ────────────────────────────────
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: carte, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('🗺️ Progression des modules',
                    style: TextStyle(color: texte,
                        fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 12),
                  Text(
                    '${progression.modules.where((m) => m.complete).length} / ${progression.modules.length} modules complétés',
                    style: TextStyle(color: gris, fontSize: 12)),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progression.modules.isEmpty ? 0
                          : progression.modules.where((m) => m.complete).length /
                              progression.modules.length,
                      backgroundColor: second,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.vert),
                      minHeight: 8),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Badges ─────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: carte, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text('🏅 Badges', style: TextStyle(color: texte,
                        fontWeight: FontWeight.w800, fontSize: 14)),
                    const Spacer(),
                    Text('${badgesObtenus.length}/${progression.badges.length}',
                      style: TextStyle(color: gris, fontSize: 12)),
                  ]),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10, runSpacing: 10,
                    children: progression.badges
                        .map((modeles.Badge b) =>
                            _BadgeTile(badge: b, isDark: estSombre))
                        .toList(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Thème ──────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: carte, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Icon(estSombre ? Icons.dark_mode : Icons.light_mode,
                      color: AppColors.secondary, size: 22),
                  const SizedBox(width: 14),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Apparence', style: TextStyle(color: texte,
                          fontWeight: FontWeight.w800, fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(estSombre ? 'Mode sombre' : 'Mode jour',
                        style: TextStyle(color: gris, fontSize: 12)),
                    ],
                  )),
                  Switch(
                    value: estSombre,
                    onChanged: (_) =>
                        ref.read(themeProvider.notifier).basculer(),
                    activeThumbColor: AppColors.primary,
                    inactiveThumbColor: AppColors.texteGrisClair,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Reset ──────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmerReset(context, ref),
                icon: const Icon(Icons.delete_outline, color: AppColors.rouge),
                label: const Text('Réinitialiser les données',
                  style: TextStyle(color: AppColors.rouge,
                      fontWeight: FontWeight.w700)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.rouge),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ── Bottom sheet édition ────────────────────────────────────────────────────
  void _ouvrirEdition(BuildContext context, WidgetRef ref, dynamic profil) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditProfilSheet(
        pseudoInitial: profil?.pseudo ?? '',
        avatarInitial: profil?.avatar ?? 'avatar1',
        onSauvegarder: (pseudo, avatar) async {
          if (profil == null) return;
          final mis = Utilisateur(
            pseudo:          pseudo,
            avatar:          avatar,
            langue:          profil.langue,
            totalParties:    profil.totalParties,
            totalCorrect:    profil.totalCorrect,
            dateInscription: profil.dateInscription,
          );
          await ref.read(profilProvider.notifier).sauvegarderProfil(mis);
        },
      ),
    );
  }

  void _confirmerReset(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Réinitialiser ?',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
            'Toutes vos parties seront supprimées. Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              ref.read(historiqueProvider.notifier).reinitialiser();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.rouge),
            child: const Text('Confirmer',
                style: TextStyle(color: Colors.white))),
        ],
      ),
    );
  }

  String _avatarEmoji(String id) {
    const map = {'avatar1': '🦁', 'avatar2': '🐘', 'avatar3': '🦅',
                 'avatar4': '🌍', 'avatar5': '⭐', 'avatar6': '🔥'};
    return map[id] ?? '🦁';
  }

  String _formatDate(DateTime? d) {
    if (d == null) return '—';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}

// ── Bottom sheet d'édition ────────────────────────────────────────────────────
class _EditProfilSheet extends StatefulWidget {
  final String pseudoInitial;
  final String avatarInitial;
  final Future<void> Function(String pseudo, String avatar) onSauvegarder;

  const _EditProfilSheet({
    required this.pseudoInitial,
    required this.avatarInitial,
    required this.onSauvegarder,
  });

  @override
  State<_EditProfilSheet> createState() => _EditProfilSheetState();
}

class _EditProfilSheetState extends State<_EditProfilSheet> {
  late TextEditingController _ctrl;
  late String _avatar;
  bool _chargement = false;

  final _avatars = [
    {'id': 'avatar1', 'emoji': '🦁'},
    {'id': 'avatar2', 'emoji': '🐘'},
    {'id': 'avatar3', 'emoji': '🦅'},
    {'id': 'avatar4', 'emoji': '🌍'},
    {'id': 'avatar5', 'emoji': '⭐'},
    {'id': 'avatar6', 'emoji': '🔥'},
  ];

  @override
  void initState() {
    super.initState();
    _ctrl   = TextEditingController(text: widget.pseudoInitial);
    _avatar = widget.avatarInitial;
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _sauvegarder() async {
    final pseudo = _ctrl.text.trim();
    if (pseudo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le pseudo ne peut pas être vide')));
      return;
    }
    setState(() => _chargement = true);
    await widget.onSauvegarder(pseudo, _avatar);
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Profil mis à jour !'),
        backgroundColor: AppColors.vert,
        duration: Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context) {
    final carte  = TH.carte(context);
    final texte  = TH.texte(context);
    final gris   = TH.gris(context);
    final second = TH.second(context);

    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: carte,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poignée
            Center(
              child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: second,
                    borderRadius: BorderRadius.circular(999))),
            ),
            const SizedBox(height: 20),

            Text('Modifier le profil', style: TextStyle(color: texte,
                fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 24),

            // Pseudo
            Text('Pseudo', style: TextStyle(color: texte,
                fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            TextField(
              controller: _ctrl,
              style: TextStyle(color: texte),
              decoration: InputDecoration(
                hintText: 'Votre pseudo',
                hintStyle: TextStyle(color: gris),
                filled: true,
                fillColor: TH.fond(context),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: AppColors.primary, width: 2)),
              ),
            ),
            const SizedBox(height: 24),

            // Avatar
            Text('Avatar', style: TextStyle(color: texte,
                fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 6,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: _avatars.map((a) {
                final sel = _avatar == a['id'];
                return GestureDetector(
                  onTap: () => setState(() => _avatar = a['id']!),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : TH.fond(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: sel ? AppColors.primary : Colors.transparent,
                        width: 2),
                    ),
                    child: Center(child: Text(a['emoji']!,
                        style: const TextStyle(fontSize: 28))),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            // Bouton sauvegarder
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _chargement ? null : _sauvegarder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _chargement
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.black))
                    : const Text('Sauvegarder',
                        style: TextStyle(fontWeight: FontWeight.w800,
                            fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Widgets ───────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String valeur;
  final String label;
  final Color couleur;
  const _StatCard({required this.valeur, required this.label,
      required this.couleur});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: couleur.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: couleur.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(valeur, style: TextStyle(color: couleur,
                fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(
                color: TH.gris(context), fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final modeles.Badge badge;
  final bool isDark;
  const _BadgeTile({required this.badge, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final second = TH.second(context);
    return Tooltip(
      message: '${badge.titre}\n${badge.description}',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 54, height: 54,
        decoration: BoxDecoration(
          color: badge.obtenu
              ? AppColors.primary.withValues(alpha: 0.12) : TH.fond(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: badge.obtenu
                ? AppColors.primary.withValues(alpha: 0.4) : second,
            width: 1.5),
        ),
        child: Center(child: Text(badge.emoji,
          style: TextStyle(fontSize: 24,
            color: badge.obtenu ? null : const Color(0x44000000)))),
      ),
    );
  }
}
