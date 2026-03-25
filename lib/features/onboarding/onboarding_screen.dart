import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../data/models/utilisateur.dart';
import '../../providers/profil_provider.dart';
import '../../providers/langue_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pseudoController = TextEditingController();
  String _avatarChoisi = 'avatar1';
  String _langueChoisie = 'fr';
  bool _chargement = false;

  final List<Map<String, String>> _avatars = [
    {'id': 'avatar1', 'emoji': '🦁'},
    {'id': 'avatar2', 'emoji': '🐘'},
    {'id': 'avatar3', 'emoji': '🦅'},
    {'id': 'avatar4', 'emoji': '🌍'},
    {'id': 'avatar5', 'emoji': '⭐'},
    {'id': 'avatar6', 'emoji': '🔥'},
  ];

  final List<Map<String, String>> _langues = [
    {'id': 'fr', 'label': 'Français', 'flag': '🇧🇫'},
  ];

  Future<void> _valider() async {
    if (_pseudoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer un pseudo')),
      );
      return;
    }
    setState(() => _chargement = true);

    final utilisateur = Utilisateur(
      pseudo:          _pseudoController.text.trim(),
      avatar:          _avatarChoisi,
      langue:          _langueChoisie,
      dateInscription: DateTime.now(),
    );

    await ref.read(profilProvider.notifier).sauvegarderProfil(utilisateur);
    await ref.read(langueProvider.notifier).changerLangue(_langueChoisie);

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/accueil');
  }

  @override
  void dispose() {
    _pseudoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Titre
              const Text(
                'Votre profil',
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                'Personnalisez votre expérience',
                style: TextStyle(color: AppColors.texteGris, fontSize: 14),
              ),
              const SizedBox(height: 40),

              // Pseudo
              Text('Votre pseudo',
                style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color,
                  fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 10),
              TextField(
                controller: _pseudoController,
                style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
                decoration: InputDecoration(
                  hintText: 'Ex: Sankara2024',
                  hintStyle: const TextStyle(color: AppColors.texteGris),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.secondary, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Choix avatar
              Text('Choisissez un avatar',
                style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color,
                  fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: _avatars.map((a) {
                  final selectionne = _avatarChoisi == a['id'];
                  return GestureDetector(
                    onTap: () => setState(() => _avatarChoisi = a['id']!),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: selectionne
                            ? AppColors.secondary.withValues(alpha: 0.15)
                            : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selectionne ? AppColors.secondary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(a['emoji']!,
                          style: const TextStyle(fontSize: 36)),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),

              // Choix langue
              Text('Langue préférée',
                style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color,
                  fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 12),
              Column(
                children: _langues.map((l) {
                  final selectionne = _langueChoisie == l['id'];
                  return GestureDetector(
                    onTap: () => setState(() => _langueChoisie = l['id']!),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: selectionne
                            ? AppColors.vert.withValues(alpha: 0.15)
                            : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selectionne ? AppColors.vert : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(l['flag']!,
                            style: const TextStyle(fontSize: 24)),
                          const SizedBox(width: 16),
                          Text(l['label']!,
                            style: TextStyle(
                              color: selectionne
                                  ? AppColors.vert
                                  : AppColors.texteClaire,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            )),
                          const Spacer(),
                          if (selectionne)
                            const Icon(Icons.check_circle,
                              color: AppColors.vert, size: 20),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 40),

              // Bouton valider
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _chargement ? null : _valider,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _chargement
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Commencer l\'aventure →',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}