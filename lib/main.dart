import 'package:farm_management_app/presentation/providers/depenses_provider.dart';
import 'package:farm_management_app/presentation/providers/predictions_provider.dart';
import 'package:farm_management_app/presentation/providers/ventes_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'core/routes/app_router.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/dashboard_provider.dart';

/// Point d'entrée de l'application
void main() async {
  // Assure l'initialisation de Flutter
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
        // Provider d'authentification
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),

        // Provider du dashboard
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        // Provider des dépenses
        ChangeNotifierProvider(create: (_) => DepensesProvider()),
        ChangeNotifierProvider(create: (_) => VentesProvider()),
        ChangeNotifierProvider(create: (_) => PredictionsProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          // Création du routeur avec l'état d'authentification
          final router = AppRouter(authProvider).router;

          return MaterialApp.router(
            // Configuration générale
            title: 'Gestion de Ferme',
            debugShowCheckedModeBanner: false,

            // Thème
            theme: AppTheme.lightTheme,

            // Routeur GoRouter
            routerConfig: router,

            // 🌍 Localisation
            locale: const Locale('fr', 'FR'),
            supportedLocales: const [Locale('fr', 'FR'), Locale('en', 'US')],

            // ✅ OBLIGATOIRE pour éviter "No MaterialLocalizations found"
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
