import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/theme_helper.dart';
import '../../providers/profil_provider.dart';
import '../../providers/progression_provider.dart';

class _Dest {
  final String emoji;
  final String label;
  final String route;
  final IconData icon;
  final IconData iconActif;
  const _Dest({required this.emoji, required this.label, required this.route,
      required this.icon, required this.iconActif});
}

const _destinations = [
  _Dest(emoji: '🏠', label: 'Accueil',   route: '/accueil',
      icon: Icons.home_outlined,           iconActif: Icons.home),
  _Dest(emoji: '📚', label: 'Apprendre', route: '/apprentissage',
      icon: Icons.menu_book_outlined,      iconActif: Icons.menu_book),
  _Dest(emoji: '🎯', label: 'Quiz',      route: '/quiz/parametres',
      icon: Icons.sports_esports_outlined, iconActif: Icons.sports_esports),
  _Dest(emoji: '📊', label: 'Stats',     route: '/historique',
      icon: Icons.bar_chart_outlined,      iconActif: Icons.bar_chart),
  _Dest(emoji: '👤', label: 'Profil',    route: '/profil',
      icon: Icons.person_outline,          iconActif: Icons.person),
];

class MainScaffold extends ConsumerWidget {
  final Widget child;
  final String titre;
  final String routeActive;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const MainScaffold({super.key, required this.child, required this.titre,
      required this.routeActive, this.actions, this.floatingActionButton});

  int get _indexActif {
    final i = _destinations.indexWhere((d) => d.route == routeActive);
    return i < 0 ? 0 : i;
  }

  void _naviguer(BuildContext context, int index) {
    final dest = _destinations[index];
    if (dest.route == routeActive) return;
    Navigator.pushNamedAndRemoveUntil(context, dest.route, (r) => false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final largeur    = MediaQuery.of(context).size.width;
    final estDesktop = largeur >= 600;
    if (estDesktop) {
      return _LayoutDesktop(titre: titre, routeActive: routeActive,
          indexActif: _indexActif, actions: actions,
          floatingActionButton: floatingActionButton,
          onNaviguer: (i) => _naviguer(context, i), ref: ref, child: child);
    }
    return _LayoutMobile(titre: titre, indexActif: _indexActif,
        routeActive: routeActive, actions: actions,
        floatingActionButton: floatingActionButton,
        onNaviguer: (i) => _naviguer(context, i), ref: ref, child: child);
  }
}

// ── Layout Mobile ────────
class _LayoutMobile extends ConsumerStatefulWidget {
  final Widget child;
  final String titre;
  final String routeActive;
  final int indexActif;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final void Function(int) onNaviguer;
  final WidgetRef ref;

  const _LayoutMobile({required this.child, required this.titre,
      required this.indexActif, required this.routeActive,
      required this.onNaviguer, required this.ref,
      this.actions, this.floatingActionButton});

  @override
  ConsumerState<_LayoutMobile> createState() => _LayoutMobileState();
}

class _LayoutMobileState extends ConsumerState<_LayoutMobile>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _slideAnim;
  late Animation<double> _fadeAnim;
  bool _ouvert = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 300));
    _slideAnim = Tween<double>(begin: -280, end: 0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _fadeAnim = Tween<double>(begin: 0, end: 0.55).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _ouvrir() { setState(() => _ouvert = true); _ctrl.forward(); }
  void _fermer() {
    _ctrl.reverse().then((_) {
      if (mounted) setState(() => _ouvert = false);
    });
  }
  void _toggle() => _ouvert ? _fermer() : _ouvrir();

  @override
  Widget build(BuildContext context) {
    final profil      = ref.watch(profilProvider);
    final progression = ref.watch(progressionProvider);
    final fond  = TH.fond(context);
    final carte = TH.carte(context);
    final texte = TH.texte(context);
    final second = TH.second(context);

    return Scaffold(
      backgroundColor: fond,
      appBar: AppBar(
        backgroundColor: fond,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: GestureDetector(
          onTap: _toggle,
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _ouvert ? AppColors.secondary.withValues(alpha: 0.12) : carte,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _ouvert ? AppColors.secondary.withValues(alpha: 0.4) : second),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, anim) => RotationTransition(
                  turns: Tween(begin: 0.0, end: 0.125).animate(anim),
                  child: FadeTransition(opacity: anim, child: child)),
                child: Icon(_ouvert ? Icons.close : Icons.menu,
                  key: ValueKey(_ouvert),
                  color: _ouvert ? AppColors.secondary : texte, size: 20),
              ),
            ),
          ),
        ),
        title: Text(widget.titre, style: TextStyle(
            color: texte, fontWeight: FontWeight.w800, fontSize: 17)),
        actions: widget.actions,
      ),
      body: Stack(
        children: [
          widget.child,
          AnimatedBuilder(
            animation: _fadeAnim,
            builder: (_, __) {
              if (_fadeAnim.value == 0) return const SizedBox.shrink();
              return GestureDetector(
                onTap: _fermer,
                child: Container(
                    color: Colors.black.withValues(alpha: _fadeAnim.value)));
            },
          ),
          AnimatedBuilder(
            animation: _slideAnim,
            builder: (_, __) {
              if (!_ouvert && _slideAnim.value <= -279) return const SizedBox.shrink();
              return Transform.translate(
                offset: Offset(_slideAnim.value, 0),
                child: _DrawerContent(profil: profil, progression: progression,
                    indexActif: widget.indexActif,
                    onNaviguer: (i) {
                      _fermer();
                      Future.delayed(const Duration(milliseconds: 250),
                          () => widget.onNaviguer(i));
                    }),
              );
            },
          ),
        ],
      ),
      floatingActionButton: widget.floatingActionButton,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: carte,
          border: Border(top: BorderSide(color: second, width: 0.5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12, offset: const Offset(0, -4)),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 65,
            child: Row(
              children: List.generate(_destinations.length, (i) {
                final dest  = _destinations[i];
                final actif = i == widget.indexActif;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => widget.onNaviguer(i),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: EdgeInsets.symmetric(
                            horizontal: actif ? 8 : 0,
                            vertical: actif ? 4 : 0),
                          decoration: BoxDecoration(
                            color: actif
                                ? AppColors.primary.withValues(alpha: 0.12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(actif ? dest.iconActif : dest.icon,
                            color: actif
                                ? AppColors.primary
                                : TH.gris(context),
                            size: 22),
                        ),
                        if (!actif) ...[
                          const SizedBox(height: 2),
                          Text(dest.label, style: TextStyle(
                            color: TH.gris(context),
                            fontSize: 9,
                            fontWeight: FontWeight.w400)),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Drawer ────────────────────────────────────────────────────────────────────
class _DrawerContent extends StatelessWidget {
  final dynamic profil;
  final ProgressionState progression;
  final int indexActif;
  final void Function(int) onNaviguer;

  const _DrawerContent({required this.profil, required this.progression,
      required this.indexActif, required this.onNaviguer});

  @override
  Widget build(BuildContext context) {
    final second = TH.second(context);

    return Container(
      width: 270, height: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 20, offset: Offset(6, 0))],
      ),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              decoration: BoxDecoration(
                color: AppColors.primaryDark,
                border: Border(bottom: BorderSide(color: AppColors.primaryLight.withValues(alpha: 0.3))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: AppColors.secondary.withValues(alpha: 0.8), width: 2),
                        ),
                        child: Center(child: Text(profil?.avatar ?? '👤',
                            style: const TextStyle(fontSize: 24))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(profil?.pseudo ?? 'Joueur',
                              style: const TextStyle(color: Colors.white,
                                  fontWeight: FontWeight.w800, fontSize: 15),
                              overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 3),
                            Row(children: [
                              Text(progression.niveauEmoji,
                                  style: const TextStyle(fontSize: 12)),
                              const SizedBox(width: 5),
                              Text(progression.niveau,
                                style: const TextStyle(color: AppColors.secondary,
                                    fontSize: 12, fontWeight: FontWeight.w700)),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progression.progressionNiveau,
                            backgroundColor: second,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                            minHeight: 5),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text('${progression.xp} XP',
                        style: const TextStyle(color: Colors.white70, fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                children: List.generate(_destinations.length, (i) {
                  final dest  = _destinations[i];
                  final actif = i == indexActif;
                  return GestureDetector(
                    onTap: () => onNaviguer(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      decoration: BoxDecoration(
                        color: actif ? Colors.white.withValues(alpha: 0.18) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: actif ? Colors.white.withValues(alpha: 0.3) : Colors.transparent),
                      ),
                      child: Row(
                        children: [
                          Text(dest.emoji, style: const TextStyle(fontSize: 19)),
                          const SizedBox(width: 14),
                          Text(dest.label, style: TextStyle(
                            color: Colors.white,
                            fontWeight: actif ? FontWeight.w800 : FontWeight.w500,
                            fontSize: 15)),
                          if (actif) ...[
                            const Spacer(),
                            Container(width: 7, height: 7,
                              decoration: const BoxDecoration(
                                  color: Colors.white, shape: BoxShape.circle)),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.primaryLight.withValues(alpha: 0.3)))),
              child: const Row(
                children: [
                  Text('🇧🇫', style: TextStyle(fontSize: 16)),
                  SizedBox(width: 10),
                  Text('Révolution Quiz — v1.0.0',
                    style: TextStyle(color: Colors.white60, fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Layout Desktop ────────────────────────────────────────────────────────────
class _LayoutDesktop extends StatelessWidget {
  final Widget child;
  final String titre;
  final String routeActive;
  final int indexActif;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final void Function(int) onNaviguer;
  final WidgetRef ref;

  const _LayoutDesktop({required this.child, required this.titre,
      required this.routeActive, required this.indexActif,
      required this.onNaviguer, required this.ref,
      this.actions, this.floatingActionButton});

  @override
  Widget build(BuildContext context) {
    final profil      = ref.watch(profilProvider);
    final progression = ref.watch(progressionProvider);
    final fond   = TH.fond(context);
    final texte  = TH.texte(context);
    final gris   = TH.gris(context);
    final second = TH.second(context);

    return Scaffold(
      backgroundColor: fond,
      floatingActionButton: floatingActionButton,
      body: Row(
        children: [
          Container(
            width: 220, color: AppColors.primary,
            child: SafeArea(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                    child: Column(
                      children: [
                        const Row(children: [
                          Text('🇧🇫', style: TextStyle(fontSize: 22)),
                          SizedBox(width: 10),
                          Expanded(child: Text('Révolution\nQuiz',
                            style: TextStyle(color: AppColors.secondary,
                                fontWeight: FontWeight.w900, fontSize: 13, height: 1.2))),
                        ]),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              width: 36, height: 36,
                              decoration: BoxDecoration(
                                color: fond,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: AppColors.secondary.withValues(alpha: 0.3)),
                              ),
                              child: Center(child: Text(profil?.avatar ?? '👤',
                                  style: const TextStyle(fontSize: 18))),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(profil?.pseudo ?? 'Joueur',
                                  style: const TextStyle(color: Colors.white,
                                      fontWeight: FontWeight.w700, fontSize: 12),
                                  overflow: TextOverflow.ellipsis),
                                Text('${progression.niveauEmoji} ${progression.niveau}',
                                  style: const TextStyle(
                                      color: AppColors.secondary, fontSize: 10)),
                              ],
                            )),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progression.progressionNiveau,
                            backgroundColor: fond,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                            minHeight: 4),
                        ),
                        const SizedBox(height: 4),
                        Align(alignment: Alignment.centerRight,
                          child: Text('${progression.xp} XP',
                            style: const TextStyle(color: Colors.white70, fontSize: 10))),
                      ],
                    ),
                  ),
                  Divider(color: AppColors.primaryLight.withValues(alpha: 0.3), height: 1),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      children: List.generate(_destinations.length, (i) {
                        final dest  = _destinations[i];
                        final actif = i == indexActif;
                        return GestureDetector(
                          onTap: () => onNaviguer(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(vertical: 3),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                            decoration: BoxDecoration(
                              color: actif ? AppColors.secondary.withValues(alpha: 0.12) : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: actif ? AppColors.secondary.withValues(alpha: 0.3) : Colors.transparent),
                            ),
                            child: Row(
                              children: [
                                Icon(actif ? dest.iconActif : dest.icon,
                                  color: actif ? AppColors.secondary : Colors.white70, size: 20),
                                const SizedBox(width: 12),
                                Text(dest.label, style: TextStyle(
                                  color: actif ? AppColors.secondary : Colors.white,
                                  fontWeight: actif ? FontWeight.w800 : FontWeight.w500,
                                  fontSize: 14)),
                                if (actif) ...[
                                  const Spacer(),
                                  Container(width: 6, height: 6,
                                    decoration: const BoxDecoration(
                                        color: AppColors.secondary, shape: BoxShape.circle)),
                                ],
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  Divider(color: AppColors.primaryLight.withValues(alpha: 0.3), height: 1),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text('v1.0.0 — Burkina Faso 🇧🇫',
                      style: TextStyle(color: gris, fontSize: 10)),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  color: fond,
                  padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
                    child: Row(
                      children: [
                        Text(titre, style: TextStyle(color: texte,
                            fontWeight: FontWeight.w800, fontSize: 20)),
                        const Spacer(),
                        if (actions != null) ...actions!,
                      ],
                    ),
                  ),
                ),
                Divider(color: second, height: 1),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
