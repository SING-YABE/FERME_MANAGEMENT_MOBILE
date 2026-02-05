import 'package:farm_management_app/core/routes/app_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().loadAllData();
    });
  }

  Future<void> _handleRefresh() async {
    await context.read<DashboardProvider>().refresh();
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: FarmColors.error),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FarmColors.background,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        color: FarmColors.primaryGreen,
        onRefresh: _handleRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: const [
              _WelcomeSection(),
              SizedBox(height: 24),
              _QuickStatsSection(),
              SizedBox(height: 28),
              _ModulesGridSection(),
              SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      title: const Text('Gestion de Ferme'),
      actions: [
        Consumer<DashboardProvider>(
          builder: (_, provider, __) => IconButton(
            icon: provider.isLoadingAny
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            onPressed: provider.isLoadingAny ? null : _handleRefresh,
          ),
        ),
        IconButton(icon: const Icon(Icons.logout), onPressed: _handleLogout),
      ],
    );
  }
}

/* ========================= WELCOME ========================= */

class _WelcomeSection extends StatelessWidget {
  const _WelcomeSection();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [FarmColors.primaryGreen, FarmColors.darkGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bienvenue 👋',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Text(
            // auth.user?.username ?? 'Utilisateur',
            auth.user?.role ?? '',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

/* ========================= QUICK STATS ========================= */

class _QuickStatsSection extends StatelessWidget {
  const _QuickStatsSection();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();

    if (provider.isLoadingStats) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: CircularProgressIndicator(),
      );
    }

    final stats = provider.reproductionStats;
    if (stats == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Vue d’ensemble'),
        const SizedBox(height: 16),
        SizedBox(
          height: 150,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _StatCard(
                title: 'Truies gestantes',
                value: '${stats.truiesGestantes}',
                icon: Icons.pregnant_woman,
                color: FarmColors.primaryGreen,
              ),
              _StatCard(
                title: 'Total saillies',
                value: '${stats.totalSaillies}',
                icon: Icons.sync_alt,
                color: FarmColors.brownEarth,
              ),
              _StatCard(
                title: 'Mises-bas (mois)',
                value: '${stats.misesBasMois}',
                icon: Icons.calendar_month,
                color: FarmColors.lightGreen,
              ),
              _StatCard(
                title: 'Porcelets sevrés',
                value: '${stats.porceletsSevres}',
                icon: Icons.pets,
                color: FarmColors.skyBlue,
              ),
              _StatCard(
                title: 'Taux réussite',
                value: '${stats.tauxReussite.toStringAsFixed(1)}%',
                icon: Icons.check_circle,
                color: FarmColors.success,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconCircle(icon, color),
          const Spacer(),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(title, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

/* ========================= MODULES ========================= */

/* ========================= MODULES ========================= */

class _ModulesGridSection extends StatelessWidget {
  const _ModulesGridSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _sectionTitle(context, 'Modules'),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.count(
            crossAxisCount: 3,
            // 👈 3 colonnes au lieu de 2
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            // 👈 Réduit de 16 à 12
            crossAxisSpacing: 12,
            // 👈 Réduit de 16 à 12
            childAspectRatio: 0.85,
            // 👈 Ajusté pour un meilleur ratio hauteur/largeur
            children: [
              const _ModuleCard(
                title: 'Reproductions',
                icon: Icons.pregnant_woman,
                color: FarmColors.primaryGreen,
              ),
              const _ModuleCard(
                title: 'Animaux',
                icon: Icons.pets,
                color: FarmColors.brownEarth,
              ),
              _ModuleCard(
                title: 'Charges',
                icon: Icons.account_balance_wallet,
                color: FarmColors.warning,
                onTap: () => context.go(AppRouter.addDepense),
              ),
              _ModuleCard(
                title: 'Ventes',
                icon: Icons.pets_rounded,
                color: FarmColors.warning,
                onTap: () => context.go(AppRouter.addVente),
              ),
              const _ModuleCard(
                title: 'Aliments',
                icon: Icons.grass,
                color: FarmColors.lightGreen,
              ),
              const _ModuleCard(
                title: 'Santé',
                icon: Icons.medical_services,
                color: FarmColors.error,
              ),
              _ModuleCard(
                title: 'Prévisionnel',
                icon: Icons.trending_up,
                color: FarmColors.skyBlue,
                onTap: () => context.go(AppRouter.predictions),
              ),
              const _ModuleCard(
                title: 'Rapports',
                icon: Icons.bar_chart,
                color: FarmColors.darkGrey,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _ModuleCard({
    required this.title,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      // 👈 Réduit de 20 à 16
      elevation: 2,
      // 👈 Réduit de 4 à 2 pour plus de légèreté
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap:
            onTap ??
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$title à venir'),
                  behavior: SnackBarBehavior.floating,
                  margin: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              );
            },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          // 👈 Padding optimisé
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icône avec gradient
              Container(
                padding: const EdgeInsets.all(10), // 👈 Réduit de 14 à 10
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withOpacity(0.8), color],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 24,
                ), // 👈 Réduit de 28 à 24
              ),
              const SizedBox(height: 10), // 👈 Réduit de 12 à 10
              // Titre
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 13, // 👈 Taille réduite
                ),
                textAlign: TextAlign.center,
                maxLines: 2, // 👈 Permet 2 lignes si nécessaire
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ========================= HELPERS ========================= */

Widget _iconCircle(IconData icon, Color color, {double size = 28}) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [color.withOpacity(0.8), color],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      shape: BoxShape.circle,
    ),
    child: Icon(icon, color: Colors.white, size: size),
  );
}

Widget _sectionTitle(BuildContext context, String title) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    ),
  );
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.06),
        blurRadius: 12,
        offset: const Offset(0, 6),
      ),
    ],
  );
}
