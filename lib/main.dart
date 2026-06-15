import 'package:farm_management_app/presentation/providers/batiment_provider.dart';
import 'package:farm_management_app/presentation/providers/depenses_provider.dart';
import 'package:farm_management_app/presentation/providers/taches_provider.dart';
import 'package:farm_management_app/presentation/providers/predictions_provider.dart';
import 'package:farm_management_app/presentation/providers/ventes_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'core/routes/app_router.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/dashboard_provider.dart';
import 'presentation/providers/animaux_provider.dart';
import 'presentation/providers/reproductions_provider.dart';
import 'presentation/providers/sante_provider.dart';
import 'presentation/providers/alimentation_provider.dart';
import 'presentation/providers/finance_provider.dart';
import 'presentation/providers/alertes_provider.dart';

/// Point d'entrée de l'application
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FarmManagementApp());
}

/// Application principale
///
/// Configure les providers et le routeur
class FarmManagementApp extends StatelessWidget {
  const FarmManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ── Auth ──────────────────────────────────────────────────────────
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),

        // ── Dashboard ─────────────────────────────────────────────────────
        ChangeNotifierProvider(create: (_) => DashboardProvider()),

        // ── Existants ─────────────────────────────────────────────────────
        ChangeNotifierProvider(create: (_) => DepensesProvider()),
        ChangeNotifierProvider(create: (_) => VentesProvider()),
        ChangeNotifierProvider(create: (_) => PredictionsProvider()),

        // ── Nouveaux modules intégrés ────────────────────────────────────
        ChangeNotifierProvider(create: (_) => AnimauxProvider()),
        ChangeNotifierProvider(create: (_) => ReproductionsProvider()),
        ChangeNotifierProvider(create: (_) => SanteProvider()),
        ChangeNotifierProvider(create: (_) => AlimentationProvider()),
        ChangeNotifierProvider(create: (_) => FinanceProvider()),
        ChangeNotifierProvider(create: (_) => AlertesProvider()),
        ChangeNotifierProvider(create: (_) => TachesProvider()),
        ChangeNotifierProvider(create: (_) => BatimentProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          final router = AppRouter(authProvider).router;

          return MaterialApp.router(
            title: 'Gestion de Ferme',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            routerConfig: router,
            locale: const Locale('fr', 'FR'),
            supportedLocales: const [Locale('fr', 'FR'), Locale('en', 'US')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          );
        },
      ),
    );
  }
}
