import 'package:farm_management_app/core/routes/app_router.dart';
import 'package:farm_management_app/data/models/auth_models.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/alertes_provider.dart';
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
      context.read<AlertesProvider>().loadAlertes();
    });
  }

  Future<void> _handleRefresh() async {
    await Future.wait([
      context.read<DashboardProvider>().refresh(),
      context.read<AlertesProvider>().loadAlertes(),
    ]);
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
        child: Consumer<AuthProvider>(
          builder: (context, auth, _) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                const _WelcomeSection(),
                const SizedBox(height: 16),
                const _AlertesBanner(),
                // Stats reproduction : visible si REPRODUCTION_STATS
                if (auth.hasPermission(Permissions.reproductionStats)) ...[
                  const SizedBox(height: 16),
                  const _QuickStatsSection(),
                ],
                // Effectif du troupeau : visible si ANIMAL_READ (tous)
                if (auth.hasPermission(Permissions.animalRead)) ...[
                  const SizedBox(height: 16),
                  const _AnimauxStatsSection(),
                ],
                const SizedBox(height: 24),
                const _ModulesGridSection(),
                const SizedBox(height: 32),
              ],
            ),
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
        // Badge alertes critiques
        Consumer<AlertesProvider>(
          builder: (_, alertes, __) => alertes.nbAlertsCritiques > 0
              ? Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications),
                      onPressed: () => context.push(AppRouter.alertes),
                    ),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: FarmColors.error,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${alertes.nbAlertsCritiques}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                )
              : IconButton(
                  icon: const Icon(Icons.notifications_none),
                  onPressed: () => context.push(AppRouter.alertes),
                ),
        ),
        Consumer<DashboardProvider>(
          builder: (_, provider, __) => IconButton(
            icon: provider.isLoadingAny
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.refresh),
            onPressed: provider.isLoadingAny ? null : _handleRefresh,
          ),
        ),
        IconButton(icon: const Icon(Icons.logout), onPressed: _handleLogout),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bannière d'alertes critiques
// ─────────────────────────────────────────────────────────────────────────────

class _AlertesBanner extends StatelessWidget {
  const _AlertesBanner();

  @override
  Widget build(BuildContext context) {
    return Consumer<AlertesProvider>(builder: (_, alertes, __) {
      if (alertes.isLoadingAlertes ||
          alertes.alertesSummary == null ||
          !alertes.alertesSummary!.hasCritical) {
        return const SizedBox.shrink();
      }

      return GestureDetector(
        onTap: () => context.push(AppRouter.alertes),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: FarmColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: FarmColors.error.withOpacity(0.4)),
          ),
          child: Row(children: [
            const Icon(Icons.warning_amber, color: FarmColors.error),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${alertes.nbAlertsCritiques} alerte(s) critique(s) — appuyez pour voir',
                style: const TextStyle(
                    color: FarmColors.error, fontWeight: FontWeight.w600),
              ),
            ),
            const Icon(Icons.chevron_right, color: FarmColors.error),
          ]),
        ),
      );
    });
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section de bienvenue
// ─────────────────────────────────────────────────────────────────────────────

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
          Text('Bienvenue 👋',
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: Colors.white70)),
          const SizedBox(height: 6),
          Text(
            auth.displayName ?? auth.profile?.email ?? '',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            _labelRole(auth.profile?.role ?? ''),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white60,
                ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stats reproduction
// ─────────────────────────────────────────────────────────────────────────────

class _QuickStatsSection extends StatelessWidget {
  const _QuickStatsSection();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();

    if (provider.isLoadingStats) {
      return const Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator());
    }

    final stats = provider.reproductionStats;
    if (stats == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(context, 'Reproduction'),
        const SizedBox(height: 12),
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

// ─────────────────────────────────────────────────────────────────────────────
// Effectif animaux par type (nouveau)
// ─────────────────────────────────────────────────────────────────────────────

class _AnimauxStatsSection extends StatelessWidget {
  const _AnimauxStatsSection();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();

    // Le provider a déjà filtré et fusionné les doublons
    final items = provider.countByType;
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            _sectionTitle(context, 'Effectif du troupeau'),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: FarmColors.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${provider.totalAnimaux} animaux',
                style: const TextStyle(
                    color: FarmColors.primaryGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
              ),
            ),
            const SizedBox(width: 16),
          ]),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 110,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: items.map((c) => _AnimalCountCard(item: c)).toList(),
          ),
        ),
      ],
    );
  }
}

class _AnimalCountCard extends StatelessWidget {
  final dynamic item;
  const _AnimalCountCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${item.count}',
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 28,
                color: FarmColors.primaryGreen),
          ),
          const SizedBox(height: 4),
          Text(
            item.typeAnimal as String,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Grille des modules (tous câblés)
// ─────────────────────────────────────────────────────────────────────────────

class _ModulesGridSection extends StatelessWidget {
  const _ModulesGridSection();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // Définition de tous les modules avec leur permission requise.
    // Si permission == null → visible par tous les rôles connectés.
    final allModules = [
      _ModuleDef(
        title: 'Animaux',
        icon: Icons.pets,                        // pattes d'animal ✓
        color: FarmColors.primaryGreen,
        route: AppRouter.animaux,
        permission: Permissions.animalRead,
      ),
      _ModuleDef(
        title: 'Bâtiments',
        icon: Icons.warehouse_outlined,          // entrepôt/bâtiment agricole
        color: FarmColors.brownEarth,
        route: AppRouter.batiments,
        permission: Permissions.batimentRead,
      ),
      _ModuleDef(
        title: 'Reproductions',
        icon: Icons.favorite,                    // cœur = vie/naissance
        color: const Color(0xFFE91E8C),
        route: AppRouter.reproductions,
        permission: Permissions.reproductionRead,
      ),
      _ModuleDef(
        title: 'Santé & Pesées',
        icon: Icons.health_and_safety,           // bouclier santé
        color: FarmColors.error,
        route: AppRouter.sante,
        permission: Permissions.soinRead,
      ),
      _ModuleDef(
        title: 'Alimentation',
        icon: Icons.set_meal,                    // assiette repas = nourriture
        color: const Color(0xFF6B8F2A),
        route: AppRouter.alimentation,
        permission: Permissions.alimentationRead,
      ),
      _ModuleDef(
        title: 'Charges',
        icon: Icons.receipt_long,                // reçu/facture = dépenses
        color: FarmColors.warning,
        route: AppRouter.addDepense,
        permission: Permissions.depenseWrite,
      ),
      _ModuleDef(
        title: 'Alertes IA',
        icon: Icons.notification_important,      // alerte importante
        color: const Color(0xFFE65100),
        route: AppRouter.alertes,
        permission: Permissions.reproductionAlertes,
        hasBadge: true,
      ),
      _ModuleDef(
        title: 'Assistant IA',
        icon: Icons.smart_toy_outlined,          // robot IA ✓
        color: const Color(0xFF2D5A27),
        route: AppRouter.assistantIa,
      ),
      _ModuleDef(
        title: 'Ventes',
        icon: Icons.storefront,                  // vitrine/marché = commerce
        color: const Color(0xFF8B4513),
        route: AppRouter.addVente,
        permission: Permissions.venteWrite,
      ),
      _ModuleDef(
        title: 'Finances',
        icon: Icons.account_balance,             // banque/finances
        color: FarmColors.skyBlue,
        route: AppRouter.finances,
        permission: Permissions.syntheseRead,
      ),
      _ModuleDef(
        title: 'Prévisionnel',
        icon: Icons.insights,                    // courbe analytique
        color: FarmColors.darkGreen,
        route: AppRouter.predictions,
        permission: Permissions.reproductionStats,
      ),
      _ModuleDef(
        title: 'Mes tâches',
        icon: Icons.checklist,                   // checklist tâches
        color: const Color(0xFF6366f1),
        route: AppRouter.taches,
        permission: Permissions.tacheReadOwn,
      ),
      // ── Modules Responsable / Admin uniquement ──────────────────────────
      _ModuleDef(
        title: 'Gestion tâches',
        icon: Icons.assignment_turned_in_outlined, // tâche validée
        color: const Color(0xFF4f46e5),
        route: AppRouter.tachesAdmin,
        permission: Permissions.tacheReadAll,
      ),
      _ModuleDef(
        title: 'Utilisateurs',
        icon: Icons.group_outlined,              // groupe de personnes
        color: const Color(0xFF0891b2),
        route: AppRouter.utilisateurs,
        permission: Permissions.utilisateurRead,
        requiredRoles: [Roles.administrateur],   // Seul l'admin gère les utilisateurs
      ),
      _ModuleDef(
        title: 'Paramètres',
        icon: Icons.tune,                        // réglages précis
        color: const Color(0xFF475569),
        route: AppRouter.parametres,
        permission: Permissions.settingsWrite,
      ),
    ];

    // Filtrer selon les permissions ET les rôles de l'utilisateur connecté
    final visibleModules = allModules.where((m) {
      // 1. Vérification permission
      if (m.permission != null && !auth.hasPermission(m.permission!)) return false;
      // 2. Vérification rôle (si une liste de rôles est définie)
      if (m.requiredRoles != null && !m.requiredRoles!.contains(auth.role)) return false;
      return true;
    }).toList();

    return Column(
      children: [
        _sectionTitle(context, 'Modules'),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.05,
            children: visibleModules.map((m) => _ModuleCard(
              title: m.title,
              icon: m.icon,
              color: m.color,
              onTap: () => context.push(m.route),
              badge: m.hasBadge
                  ? Consumer<AlertesProvider>(
                      builder: (_, p, __) => p.nbAlertsCritiques > 0
                          ? Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: FarmColors.error,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${p.nbAlertsCritiques}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold),
                              ),
                            )
                          : const SizedBox.shrink(),
                    )
                  : null,
            )).toList(),
          ),
        ),
      ],
    );
  }
}

// Modèle interne pour définir un module
class _ModuleDef {
  final String title;
  final IconData icon;
  final Color color;
  final String route;
  final String? permission;
  /// Si défini, seuls ces rôles voient le module (en plus du filtre permission)
  final List<String>? requiredRoles;
  final bool hasBadge;

  const _ModuleDef({
    required this.title,
    required this.icon,
    required this.color,
    required this.route,
    this.permission,
    this.requiredRoles,
    this.hasBadge = false,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Widgets réutilisables
// ─────────────────────────────────────────────────────────────────────────────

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

class _ModuleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final Widget? badge;

  const _ModuleCard({
    required this.title,
    required this.icon,
    required this.color,
    this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      shadowColor: Colors.black12,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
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
                    child: Icon(icon, color: Colors.white, size: 24),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              if (badge != null)
                Positioned(top: 0, right: 0, child: badge!),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────────────────────

/// Traduit le nom technique du rôle en libellé lisible
String _labelRole(String role) {
  switch (role) {
    case Roles.administrateur: return 'Administrateur';
    case Roles.gerant:         return 'Gérant';
    case Roles.responsable:    return 'Responsable';
    case Roles.ouvrier:        return 'Ouvrier';
    default:                   return role.replaceAll('ROLE_', '');
  }
}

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
      style: Theme.of(context)
          .textTheme
          .titleLarge
          ?.copyWith(fontWeight: FontWeight.bold),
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
