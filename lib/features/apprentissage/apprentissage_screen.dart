import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/theme_helper.dart';
import '../shared/main_scaffold.dart';

class ApprentissageScreen extends StatelessWidget {
  const ApprentissageScreen({super.key});

  static const _fiches = [
    _Fiche(emoji: '✊', titre: 'Les idéaux de la RDP',
      sousTitre: 'Souveraineté · Panafricanisme · Anti-impérialisme',
      couleur: AppColors.primary,
      contenu: '''La Révolution Démocratique et Populaire (RDP) repose sur trois idéaux fondamentaux :

1. LA SOUVERAINETÉ NATIONALE
Sankara refusait toute dépendance étrangère. Sa célèbre phrase : "La dette est une reconquête savamment organisée" résume sa vision. Il refusa de payer la dette coloniale africaine à l'OUA en 1987.

2. LE PANAFRICANISME
L'unité africaine était pour Sankara une nécessité vitale. Il défendait la solidarité entre peuples africains face au néocolonialisme occidental.

3. L'ANTI-IMPÉRIALISME
La RDP dénonçait fermement toute forme d'exploitation des ressources africaines par les puissances étrangères, notamment via les institutions de Bretton Woods (FMI, Banque Mondiale).''',
      citation: '« Notre patrie ou la mort, nous vaincrons ! »\n— Thomas Sankara'),
    _Fiche(emoji: '⚖️', titre: 'Les valeurs de la RDP',
      sousTitre: 'Intégrité · Égalité · Justice sociale',
      couleur: AppColors.primary,
      contenu: '''Les valeurs qui guidaient la RDP étaient incarnées dans le nom même du pays :

BURKINA FASO = "Pays des hommes intègres"

- INTÉGRITÉ : Lutte farouche contre la corruption. Sankara vivait modestement, refusait les privilèges du pouvoir.

- ÉGALITÉ FEMME-HOMME : Première révolution africaine à promouvoir activement les droits des femmes.

- JUSTICE SOCIALE : Réformes agraires, accès aux soins, vaccination de masse (2,5 millions d'enfants en une semaine).

- TRAVAIL COLLECTIF : Les CDR mobilisaient la population pour les projets communautaires.''',
      citation: '« Vous ne pouvez pas faire de révolution avec de la soie. »\n— Thomas Sankara'),
    _Fiche(emoji: '📜', titre: 'Les principes de la RDP',
      sousTitre: 'Autosuffisance · Écologie · Éducation',
      couleur: AppColors.primary,
      contenu: '''Les principes pratiques de la RDP transformèrent profondément le Burkina Faso :

AUTOSUFFISANCE ALIMENTAIRE
Le Burkina passa de pays importateur à pays exportateur de céréales en 4 ans.

ÉCOLOGIE RÉVOLUTIONNAIRE
10 millions d'arbres plantés pour lutter contre la désertification.

ÉDUCATION & ALPHABÉTISATION
Campagne nationale d'alphabétisation dans les langues nationales.

SANTÉ POUR TOUS
Vaccination de masse gratuite. Construction de dispensaires ruraux.''',
      citation: '« Il faut oser inventer l\'avenir. »\n— Thomas Sankara'),
    _Fiche(emoji: '🌟', titre: 'Les idéaux de la RPP',
      sousTitre: 'Continuité · Souveraineté · Résistance',
      couleur: AppColors.primaryLight,
      contenu: '''La Révolution Progressiste Populaire (RPP) du Capitaine Ibrahim Traoré s'inscrit dans l'héritage sankariste :

CONTINUITÉ IDÉOLOGIQUE
La RPP se présente comme la "Partie 2" de la RDP. Les mêmes idéaux guident l'action du MPSR-2.

RÉSISTANCE AU NÉOCOLONIALISME
Expulsion des forces Barkhane, fermeture des médias français, remise en question des accords de coopération.

SOUVERAINETÉ ÉCONOMIQUE
Volonté de contrôler les ressources minières au profit du peuple burkinabè.''',
      citation: '« Le peuple du Burkina est debout. »\n— Ibrahim Traoré'),
    _Fiche(emoji: '🤝', titre: 'Les valeurs de la RPP',
      sousTitre: 'Dignité · Solidarité · Courage',
      couleur: AppColors.primaryLight,
      contenu: '''La RPP porte des valeurs qui résonnent avec celles de la RDP :

DIGNITÉ NATIONALE
Refus de l'humiliation et de la domination étrangère.

SOLIDARITÉ SAHÉLIENNE
Formation de l'Alliance des États du Sahel (AES) avec le Mali et le Niger.

COURAGE RÉVOLUTIONNAIRE
La RPP a assumé des ruptures douloureuses au nom de la souveraineté.

VDP — Volontaires pour la Défense de la Patrie
Mobilisation citoyenne, écho aux CDR de Sankara.''',
      citation: '« Nous ne sommes pas contre la France, nous sommes pour le Burkina. »\n— Ibrahim Traoré'),
    _Fiche(emoji: '🌍', titre: 'RDP & RPP — Le lien',
      sousTitre: 'Une révolution en deux actes',
      couleur: AppColors.secondary,
      contenu: '''Comprendre le lien entre la RDP et la RPP est essentiel :

SIMILITUDES FONDAMENTALES
- Les deux révolutions sont menées par de jeunes officiers
- Les deux rejettent l'influence française et le néocolonialisme
- Les deux s'appuient sur la mobilisation populaire
- Les deux revendiquent le panafricanisme comme boussole

DIFFÉRENCES DE CONTEXTE
- La RDP (1983) : Guerre froide, contexte bipolaire
- La RPP (2022) : Monde multipolaire, crise sécuritaire jihadiste

LE FIL CONDUCTEUR
Traoré cite explicitement Sankara. Le portrait de Sankara orne les murs des institutions burkinabè.''',
      citation: '« Sankara ne nous a pas quittés, il vit dans nos actes. »'),
  ];

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      titre: 'Apprendre',
      routeActive: '/apprentissage',
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _fiches.length,
        itemBuilder: (_, i) => _FicheCard(fiche: _fiches[i]),
      ),
    );
  }
}

class _Fiche {
  final String emoji, titre, sousTitre, contenu, citation;
  final Color couleur;
  const _Fiche({required this.emoji, required this.titre,
      required this.sousTitre, required this.couleur,
      required this.contenu, required this.citation});
}

class _FicheCard extends StatefulWidget {
  final _Fiche fiche;
  const _FicheCard({required this.fiche});

  @override
  State<_FicheCard> createState() => _FicheCardState();
}

class _FicheCardState extends State<_FicheCard> {
  bool _ouvert = false;

  @override
  Widget build(BuildContext context) {
    final f      = widget.fiche;
    final carte  = TH.carte(context);
    final texte  = TH.texte(context);
    final gris   = TH.gris(context);
    final second = TH.second(context);

    return GestureDetector(
      onTap: () => setState(() => _ouvert = !_ouvert),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: _ouvert ? f.couleur.withValues(alpha: 0.07) : carte,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _ouvert ? f.couleur.withValues(alpha: 0.4) : second,
            width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      color: f.couleur.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12)),
                    child: Center(child: Text(f.emoji,
                        style: const TextStyle(fontSize: 22))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.titre, style: TextStyle(
                        color: _ouvert ? f.couleur : texte,
                        fontWeight: FontWeight.w800, fontSize: 14)),
                      const SizedBox(height: 3),
                      Text(f.sousTitre, style: TextStyle(
                          color: gris, fontSize: 11)),
                    ],
                  )),
                  Icon(_ouvert ? Icons.expand_less : Icons.expand_more,
                      color: f.couleur, size: 22),
                ],
              ),
            ),
            if (_ouvert) ...[
              Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 18),
                  color: f.couleur.withValues(alpha: 0.2)),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.contenu, style: TextStyle(
                        color: texte, fontSize: 13, height: 1.8)),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: f.couleur.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: f.couleur.withValues(alpha: 0.3))),
                      child: Row(
                        children: [
                          Icon(Icons.format_quote, color: f.couleur, size: 18),
                          const SizedBox(width: 10),
                          Expanded(child: Text(f.citation, style: TextStyle(
                            color: f.couleur, fontSize: 12,
                            fontStyle: FontStyle.italic, height: 1.5))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
