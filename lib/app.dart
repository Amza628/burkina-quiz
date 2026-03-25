import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/theme.dart';
import 'providers/theme_provider.dart';
import 'features/onboarding/splash_screen.dart';
import 'features/onboarding/avant_propos_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/accueil/accueil_screen.dart';
import 'features/apprentissage/histoire_screen.dart' as histoire;
import 'features/apprentissage/apprentissage_screen.dart';
import 'features/stats/historique_screen.dart';
import 'features/stats/classement_screen.dart';
import 'features/quiz/parametres_quiz_screen.dart';
import 'features/quiz/quiz_screen.dart';
import 'features/quiz/resultats_screen.dart';
import 'features/profil/profil_screen.dart';

class BurkinaQuizApp extends ConsumerWidget {
  const BurkinaQuizApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Révolution Quiz',
      debugShowCheckedModeBanner: false,
      theme:      AppTheme.lightTheme,
      darkTheme:  AppTheme.darkTheme,
      themeMode:  themeMode,
      initialRoute: '/splash',
      onGenerateRoute: (settings) {
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        switch (settings.name) {
          case '/splash':         return _route(const SplashScreen());
          case '/avant-propos':   return _route(const AvantProposScreen());
          case '/onboarding':     return _route(const OnboardingScreen());
          case '/accueil':        return _route(const AccueilScreen());
          case '/apprentissage':  return _route(const ApprentissageScreen());
          case '/historique':     return _route(const HistoriqueScreen());
          case '/profil':         return _route(const ProfilScreen());
          case '/histoire':       return _route(const histoire.HistoireScreen());
          case '/classement':     return _route(const ClassementScreen());
          case '/quiz/parametres': return _route(const ParametresQuizScreen());
          case '/quiz/jouer':     return _route(QuizScreen(arguments: args));
          case '/quiz/resultats': return _route(ResultatsScreen(arguments: args));
          default:                return _route(const AccueilScreen());
        }
      },
    );
  }

  MaterialPageRoute _route(Widget w) =>
      MaterialPageRoute(builder: (_) => w);
}
