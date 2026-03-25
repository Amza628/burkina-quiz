import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../services/database_helper.dart';

class AvantProposScreen extends StatefulWidget {
  const AvantProposScreen({super.key});

  @override
  State<AvantProposScreen> createState() => _AvantProposScreenState();
}

class _AvantProposScreenState extends State<AvantProposScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  int _page = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'couleur': AppColors.rouge,
      'icone': Icons.format_quote,
      'titre': '« Osez inventer l\'avenir. »',
      'sous_titre': '— Thomas Sankara, Capitaine, Président du Faso (1983–1987)',
      'contenu': null,
    },
    {
      'couleur': AppColors.secondary,
      'icone': Icons.menu_book,
      'titre': 'Deux révolutions, un seul peuple',
      'sous_titre': null,
      'contenu':
          'La Révolution Démocratique et Populaire (RDP), initiée le 4 août 1983 par le Capitaine Thomas Sankara, a posé les fondations idéologiques d\'un Burkina Faso souverain, intègre et panafricaniste.\n\nLa Révolution Progressiste Populaire (RPP), proclamée le 30 septembre 2022 par le Capitaine Ibrahim Traoré, s\'inscrit dans cette même lignée : elle en est la Partie 2, l\'actualisation au XXIe siècle.\n\nComprendre l\'une sans l\'autre, c\'est ouvrir un livre à la moitié.',
    },
    {
      'couleur': AppColors.vert,
      'icone': Icons.school,
      'titre': 'Le but de ce quiz',
      'sous_titre': null,
      'contenu':
          'Ce quiz interactif vous invite à :\n\n• Évaluer vos connaissances sur les idéaux, valeurs et principes des deux révolutions\n\n• Comprendre les liens profonds entre la RDP et la RPP\n\n• Renforcer votre conscience historique et panafricaniste\n\n• Progresser à votre rythme, à travers des questions de différents niveaux',
    },
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeIn),
    );
    _ctrl.forward();
  }

  void _pageSuivante() async {
    if (_page < _pages.length - 1) {
      await _ctrl.reverse();
      setState(() => _page++);
      _ctrl.forward();
    } else {
      await DatabaseHelper.instance.setSetting('avant_propos_vu', 'true');
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/onboarding');
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = _pages[_page];
    final couleur = p['couleur'] as Color;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: List.generate(_pages.length, (i) => Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: 3,
                      decoration: BoxDecoration(
                        color: i <= _page ? couleur : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  )),
                ),
                const SizedBox(height: 40),
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: couleur.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: couleur.withValues(alpha: 0.3)),
                  ),
                  child: Icon(p['icone'] as IconData, color: couleur, size: 32),
                ),
                const SizedBox(height: 28),
                Text(
                  p['titre'] as String,
                  style: TextStyle(
                    color: couleur,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    height: 1.3,
                    fontStyle: p['icone'] == Icons.format_quote
                        ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
                if (p['sous_titre'] != null) ...[
                  const SizedBox(height: 12),
                  Text(p['sous_titre'] as String,
                    style: const TextStyle(
                      color: AppColors.texteGris, fontSize: 13, fontStyle: FontStyle.italic)),
                ],
                if (p['contenu'] != null) ...[
                  const SizedBox(height: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(p['contenu'] as String,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge!.color, fontSize: 15, height: 1.8)),
                    ),
                  ),
                ] else
                  const Spacer(),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _pageSuivante,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: couleur,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      _page < _pages.length - 1
                          ? 'Continuer →' : 'Commencer l\'aventure →',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 0.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
