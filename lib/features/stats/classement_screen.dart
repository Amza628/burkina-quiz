import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/theme_helper.dart';
import '../../providers/historique_provider.dart';

class ClassementScreen extends ConsumerWidget {
  const ClassementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historique = ref.watch(historiqueProvider);
    final parties    = [...historique]
      ..sort((a, b) => b.pourcentage.compareTo(a.pourcentage));
    final top   = parties.take(10).toList();
    final fond  = TH.fond(context);
    final carte = TH.carte(context);
    final texte = TH.texte(context);
    final gris  = TH.gris(context);
    final second = TH.second(context);

    return Scaffold(
      backgroundColor: fond,
      appBar: AppBar(
        title: const Text('🏆 Classement'),
        backgroundColor: fond,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: texte),
          onPressed: () => Navigator.pop(context)),
      ),
      body: top.isEmpty
          ? _Vide()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: top.length,
              itemBuilder: (_, i) {
                final p    = top[i];
                final rang = i + 1;
                final emoji = rang == 1 ? '🥇' : rang == 2 ? '🥈'
                    : rang == 3 ? '🥉' : '$rang.';
                final couleur = p.pourcentage >= 80 ? AppColors.secondary
                    : p.pourcentage >= 60 ? AppColors.vert
                    : p.pourcentage >= 40 ? AppColors.moyen : AppColors.rouge;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: rang <= 3 ? couleur.withValues(alpha: 0.08) : carte,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: rang <= 3
                          ? couleur.withValues(alpha: 0.3) : second),
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 36,
                        child: Text(emoji.toString(),
                          style: const TextStyle(fontSize: 20),
                          textAlign: TextAlign.center)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${p.module.toUpperCase()} — ${p.categorie}',
                            style: TextStyle(color: texte,
                                fontWeight: FontWeight.w700, fontSize: 13)),
                          const SizedBox(height: 3),
                          Text(_formatDate(p.date),
                            style: TextStyle(color: gris, fontSize: 11)),
                        ],
                      )),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${p.pourcentage}%', style: TextStyle(
                              color: couleur, fontWeight: FontWeight.w900, fontSize: 20)),
                          Text('${p.score}/${p.total}',
                            style: TextStyle(color: gris, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                );
              }),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class _Vide extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🏆', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text('Aucune partie jouée', style: TextStyle(
              color: TH.texte(context), fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Jouez votre premier quiz !',
            style: TextStyle(color: TH.gris(context), fontSize: 13)),
        ],
      ),
    );
  }
}
