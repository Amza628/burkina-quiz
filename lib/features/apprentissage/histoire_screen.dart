import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/theme_helper.dart';
import '../shared/main_scaffold.dart';

class HistoireScreen extends ConsumerWidget {
  const HistoireScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carte = TH.carte(context);
    final texte = TH.texte(context);
    final gris  = TH.gris(context);

    return MainScaffold(
      titre: 'Histoire',
      routeActive: '/apprentissage',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  const Text('BF', style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 10),
                  Text('Chronologie des Revolutions du Burkina Faso',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: texte, fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text('De la RDP (1983) a la RPP (2022)',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: gris, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const _TitreSection(couleur: AppColors.rouge, emoji: 'RDP', titre: 'La RDP - Revolution Democratique et Populaire', sousTitre: '4 aout 1983 - 15 octobre 1987'),
            const SizedBox(height: 12),
            _EvenementCard(date: '4 aout 1983', titre: 'Proclamation de la RDP', description: 'Le Capitaine Thomas Sankara prend le pouvoir et proclame la Revolution Democratique et Populaire. Il devient President du Conseil National de la Revolution (CNR).', emoji: '✊', couleur: AppColors.rouge, carte: carte, texte: texte, gris: gris),
            _EvenementCard(date: '2 aout 1984', titre: 'Haute-Volta devient Burkina Faso', description: 'Sankara rebaptise le pays "Burkina Faso" signifiant "Pays des hommes integres". Le drapeau rouge et vert a etoile jaune est adopte.', emoji: '🌍', couleur: AppColors.rouge, carte: carte, texte: texte, gris: gris),
            _EvenementCard(date: '1983-1987', titre: 'Les grandes reformes de Sankara', description: 'Campagne alphabetisation massive, vaccination 2,5 millions enfants, reforestation 10 millions arbres, emancipation des femmes, lutte contre corruption.', emoji: '🌱', couleur: AppColors.vert, carte: carte, texte: texte, gris: gris),
            _EvenementCard(date: '1983-1987', titre: 'Les Comites de Defense de la Revolution (CDR)', description: 'Creation des CDR dans chaque quartier et village pour impliquer le peuple dans la gestion du pays. Pilier de la democratie participative sankariste.', emoji: '🏘️', couleur: AppColors.rouge, carte: carte, texte: texte, gris: gris),
            _EvenementCard(date: '15 octobre 1987', titre: 'Assassinat de Thomas Sankara', description: 'Thomas Sankara est assassine lors d un coup d etat mene par Blaise Compaore. La RDP prend fin apres 4 ans de transformation profonde du Burkina Faso.', emoji: '🕯️', couleur: AppColors.texteGris, carte: carte, texte: texte, gris: gris),
            const SizedBox(height: 24),
            const _TitreSection(couleur: AppColors.moyen, emoji: '⏳', titre: 'La Transition (1987-2022)', sousTitre: '35 ans entre les deux revolutions'),
            const SizedBox(height: 12),
            _EvenementCard(date: '1987-2014', titre: 'Regime de Blaise Compaore', description: 'Blaise Compaore gouverne pendant 27 ans, abandonnant les ideaux sankaristes et se rapprochant des puissances occidentales et des multinationales.', emoji: '🔄', couleur: AppColors.moyen, carte: carte, texte: texte, gris: gris),
            _EvenementCard(date: '30-31 octobre 2014', titre: 'Insurrection populaire', description: 'Le peuple burkinabe se souleve contre la tentative de Compaore de modifier la Constitution. Il est contraint a l exil.', emoji: '✊', couleur: AppColors.secondary, carte: carte, texte: texte, gris: gris),
            _EvenementCard(date: '24 janvier 2022', titre: 'MPSR-1 - Lieutenant-colonel Damiba', description: 'Le Mouvement Patriotique pour la Sauvegarde et la Restauration prend le pouvoir face a la degradation securitaire causee par les groupes armes terroristes.', emoji: '⚔️', couleur: AppColors.moyen, carte: carte, texte: texte, gris: gris),
            _EvenementCard(date: '30 septembre 2022', titre: 'MPSR-2 - Capitaine Ibrahim Traore', description: 'Le Capitaine Ibrahim Traore renverse Damiba et prend le pouvoir. Il sera le porteur de la RPP, officiellement proclamee le 1er avril 2025 a Ouagadougou, dans la continuite ideologique de Sankara.', emoji: '🦅', couleur: AppColors.rouge, carte: carte, texte: texte, gris: gris),
            const SizedBox(height: 24),
            const _TitreSection(couleur: AppColors.vert, emoji: '🟢', titre: 'La RPP - Revolution Progressiste Populaire', sousTitre: '30 septembre 2022 - aujourd hui'),
            const SizedBox(height: 12),
            _EvenementCard(date: '2022-2023', titre: 'Rupture avec la France', description: 'Expulsion de l ambassadeur francais, fin de l operation Barkhane et Sabre, fermeture de RFI et France 24. Le Burkina affirme sa souverainete.', emoji: '🚫', couleur: AppColors.rouge, carte: carte, texte: texte, gris: gris),
            _EvenementCard(date: '16 septembre 2023', titre: 'Alliance des Etats du Sahel (AES)', description: 'Le Burkina Faso, le Mali et le Niger creent l Alliance des Etats du Sahel, une organisation de defense collective et de cooperation panafricaine.', emoji: '🤝', couleur: AppColors.vert, carte: carte, texte: texte, gris: gris),
            _EvenementCard(date: '2023-2024', titre: 'Volontaires pour la Defense de la Patrie (VDP)', description: 'Mobilisation citoyenne a travers les VDP pour defendre le territoire national contre les groupes armes terroristes.', emoji: '🛡️', couleur: AppColors.vert, carte: carte, texte: texte, gris: gris),
            _EvenementCard(date: '2024-2025', titre: 'Souverainete economique et miniere', description: 'Renegociation des contrats miniers, creation de societes d Etat pour l exploitation des ressources naturelles. Rapatriement de l or burkinabe.', emoji: '⛏️', couleur: AppColors.secondary, carte: carte, texte: texte, gris: gris),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.rouge.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.rouge.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  const Text('💬', style: TextStyle(fontSize: 28)),
                  const SizedBox(height: 10),
                  const Text(
                    'La patrie ou la mort, nous vaincrons !',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.secondary, fontSize: 14, fontStyle: FontStyle.italic, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text('Thomas Sankara', style: TextStyle(color: gris, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _TitreSection extends StatelessWidget {
  final Color couleur;
  final String emoji;
  final String titre;
  final String sousTitre;
  const _TitreSection({required this.couleur, required this.emoji, required this.titre, required this.sousTitre});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 4, height: 48, decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(999))),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$emoji  $titre', style: TextStyle(color: couleur, fontSize: 13, fontWeight: FontWeight.w900)),
              Text(sousTitre, style: const TextStyle(color: AppColors.texteGris, fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }
}

class _EvenementCard extends StatelessWidget {
  final String date;
  final String titre;
  final String description;
  final String emoji;
  final Color couleur;
  final Color carte;
  final Color texte;
  final Color gris;
  const _EvenementCard({required this.date, required this.titre, required this.description, required this.emoji, required this.couleur, required this.carte, required this.texte, required this.gris});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: carte, borderRadius: BorderRadius.circular(14), border: Border.all(color: couleur.withValues(alpha: 0.25))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: couleur.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: TextStyle(color: couleur, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                const SizedBox(height: 2),
                Text(titre, style: TextStyle(color: texte, fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(description, style: TextStyle(color: gris, fontSize: 11, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}