import 'package:farm_management_app/presentation/providers/auth_provider.dart';
import 'package:farm_management_app/presentation/screens/auth/login_screen.dart';
import 'package:farm_management_app/presentation/screens/depenses/add_depense_screen.dart';
import 'package:farm_management_app/presentation/screens/ventes/add_vente_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/predictions/prediction_ponctuelle_screen.dart';
import '../../presentation/screens/predictions/prediction_tendance_screen.dart';
import '../../presentation/screens/predictions/predictions_main_screen.dart';

/// Configuration du routeur de l'application
class AppRouter {
  final AuthProvider authProvider;

  AppRouter(this.authProvider);

  /// Routes de l'application
  static const String login = '/login';
  static const String home = '/';
  static const String addDepense = '/add-depense';
  static const String addVente = '/add-vente';
  static const String predictions = '/predictions';
  static const String predictionPonctuelle = '/predictions/ponctuelle';
  static const String predictionTendance = '/predictions/tendance';

  /// Configuration du routeur
  late final GoRouter router = GoRouter(
    debugLogDiagnostics: true,
    refreshListenable: authProvider,

    // Redirection selon l'état d'authentification
    redirect: (context, state) {
      final isAuthenticated = authProvider.isAuthenticated;
      final isLoggingIn = state.matchedLocation == login;

      if (!isAuthenticated && !isLoggingIn) {
        return login;
      }

      if (isAuthenticated && isLoggingIn) {
        return home;
      }

      return null;
    },

    // Définition des routes
    routes: [
      GoRoute(
        path: login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: addDepense,
        name: 'add-depense',
        builder: (context, state) => const AddDepenseScreen(),
      ),
      GoRoute(
        path: addVente,
        name: 'add-vente',
        builder: (context, state) => const AddVenteScreen(),
      ),

      GoRoute(
        path: predictions,
        name: 'predictions',
        builder: (context, state) => const PredictionsMainScreen(),
      ),
      GoRoute(
        path: predictionPonctuelle,
        name: 'prediction-ponctuelle',
        builder: (context, state) => const PredictionPonctuelleScreen(),
      ),
      GoRoute(
        path: predictionTendance,
        name: 'prediction-tendance',
        builder: (context, state) => const PredictionTendanceScreen(),
      ),
    ],

    // Page d'erreur
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Erreur: ${state.error}', textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}
