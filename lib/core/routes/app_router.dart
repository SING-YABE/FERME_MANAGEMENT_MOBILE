import 'package:farm_management_app/data/models/auth_models.dart';
import 'package:farm_management_app/presentation/screens/animaux/animaux_screen.dart';
import 'package:farm_management_app/presentation/screens/assistant/assistant_ia_screen.dart';
import 'package:farm_management_app/presentation/screens/batiment/batiment_screen.dart';
import 'package:farm_management_app/presentation/screens/taches/taches_screen.dart';
import 'package:farm_management_app/presentation/screens/taches/taches_admin_screen.dart';
import 'package:farm_management_app/presentation/screens/parametres/parametres_screen.dart';
import 'package:farm_management_app/presentation/screens/utilisateurs/utilisateurs_screen.dart';
import 'package:farm_management_app/presentation/providers/auth_provider.dart';
import 'package:farm_management_app/presentation/screens/auth/login_screen.dart';
import 'package:farm_management_app/presentation/screens/depenses/add_depense_screen.dart';
import 'package:farm_management_app/presentation/screens/ventes/add_vente_screen.dart';
import 'package:farm_management_app/presentation/screens/reproductions/reproductions_screen.dart';
import 'package:farm_management_app/presentation/screens/sante/sante_screen.dart';
import 'package:farm_management_app/presentation/screens/alimentation/alimentation_screen.dart';
import 'package:farm_management_app/presentation/screens/finances/finances_screen.dart';
import 'package:farm_management_app/presentation/screens/alertes/alertes_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/predictions/prediction_ponctuelle_screen.dart';
import '../../presentation/screens/predictions/prediction_tendance_screen.dart';
import '../../presentation/screens/predictions/predictions_main_screen.dart';

/// Configuration du routeur avec guards basés sur les permissions.
class AppRouter {
  final AuthProvider authProvider;

  AppRouter(this.authProvider);

  // ── Noms des routes ───────────────────────────────────────────────────────
  static const String login            = '/login';
  static const String unauthorized     = '/unauthorized';
  static const String home             = '/';
  static const String addDepense       = '/add-depense';
  static const String addVente         = '/add-vente';
  static const String predictions      = '/predictions';
  static const String predictionPonct  = '/predictions/ponctuelle';
  static const String predictionTend   = '/predictions/tendance';
  static const String reproductions    = '/reproductions';
  static const String sante            = '/sante';
  static const String alimentation     = '/alimentation';
  static const String finances         = '/finances';
  static const String alertes          = '/alertes';
  static const String taches           = '/taches';
  static const String tachesAdmin     = '/taches-admin';
  static const String parametres      = '/parametres';
  static const String utilisateurs    = '/utilisateurs';
  static const String animaux         = '/animaux';
  static const String batiments       = '/batiments';
  static const String assistantIa    = '/assistant';

  // ── Permissions requises par route ───────────────────────────────────────
  static const Map<String, String> _routePermissions = {
    taches        : Permissions.tacheReadOwn,
    tachesAdmin   : Permissions.tacheReadAll,
    parametres    : Permissions.settingsWrite,
    utilisateurs  : Permissions.utilisateurRead,
    addDepense    : Permissions.depenseWrite,
    addVente      : Permissions.venteWrite,
    reproductions : Permissions.reproductionRead,
    sante         : Permissions.soinRead,
    alimentation  : Permissions.alimentationRead,
    finances      : Permissions.syntheseRead,
    alertes       : Permissions.reproductionAlertes,
    predictions   : Permissions.reproductionStats,
    predictionPonct : Permissions.reproductionStats,
    predictionTend  : Permissions.reproductionStats,
    animaux       : Permissions.animalRead,
    batiments     : Permissions.batimentRead,
  };

  /// Routeur principal
  late final GoRouter router = GoRouter(
    debugLogDiagnostics: true,
    refreshListenable: authProvider,

    redirect: (context, state) {
      final isAuthenticated = authProvider.isAuthenticated;
      final isLoggingIn     = state.matchedLocation == login;
      final isUnauthorized  = state.matchedLocation == unauthorized;

      // Non connecté → login
      if (!isAuthenticated && !isLoggingIn) return login;
      // Déjà connecté → pas besoin du login
      if (isAuthenticated && isLoggingIn) return home;
      // Page unauthorized : pas de redirect supplémentaire
      if (isUnauthorized) return null;

      // Vérification des permissions par route
      final requiredPermission = _routePermissions[state.matchedLocation];
      if (requiredPermission != null &&
          !authProvider.hasPermission(requiredPermission)) {
        return unauthorized;
      }

      return null;
    },

    routes: [
      // ── Publiques ──────────────────────────────────────────────────────
      GoRoute(
        path: login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: unauthorized,
        name: 'unauthorized',
        builder: (context, state) => const _UnauthorizedScreen(),
      ),

      // ── Protégées ─────────────────────────────────────────────────────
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
        path: predictionPonct,
        name: 'prediction-ponctuelle',
        builder: (context, state) => const PredictionPonctuelleScreen(),
      ),
      GoRoute(
        path: predictionTend,
        name: 'prediction-tendance',
        builder: (context, state) => const PredictionTendanceScreen(),
      ),
      GoRoute(
        path: reproductions,
        name: 'reproductions',
        builder: (context, state) => const ReproductionsScreen(),
      ),
      GoRoute(
        path: sante,
        name: 'sante',
        builder: (context, state) => const SanteScreen(),
      ),
      GoRoute(
        path: alimentation,
        name: 'alimentation',
        builder: (context, state) => const AlimentationScreen(),
      ),
      GoRoute(
        path: finances,
        name: 'finances',
        builder: (context, state) => const FinancesScreen(),
      ),
      GoRoute(
        path: alertes,
        name: 'alertes',
        builder: (context, state) => const AlertesScreen(),
      ),
      GoRoute(
        path: taches,
        name: 'taches',
        builder: (context, state) => const TachesScreen(),
      ),
      GoRoute(
        path: tachesAdmin,
        name: 'taches-admin',
        builder: (context, state) => const TachesAdminScreen(),
      ),
      GoRoute(
        path: parametres,
        name: 'parametres',
        builder: (context, state) => const ParametresScreen(),
      ),
      GoRoute(
        path: utilisateurs,
        name: 'utilisateurs',
        builder: (context, state) => const UtilisateursScreen(),
      ),
      GoRoute(
        path: animaux,
        name: 'animaux',
        builder: (context, state) => const AnimauxScreen(),
      ),
      GoRoute(
        path: batiments,
        name: 'batiments',
        builder: (context, state) => const BatimentScreen(),
      ),
      GoRoute(
        path: assistantIa,
        name: 'assistant-ia',
        builder: (context, state) => const AssistantIaScreen(),
      ),
    ],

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

/// Écran affiché quand l'accès est refusé
class _UnauthorizedScreen extends StatelessWidget {
  const _UnauthorizedScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accès refusé')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 64, color: Colors.orange),
            const SizedBox(height: 16),
            const Text(
              'Vous n\'avez pas les droits\npour accéder à cette page.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRouter.home),
              child: const Text('Retour à l\'accueil'),
            ),
          ],
        ),
      ),
    );
  }
}
