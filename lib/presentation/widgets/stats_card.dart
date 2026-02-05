import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/dashboard_provider.dart';
import '../../core/theme/app_theme.dart';

/// Carte affichant une statistique individuelle
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: FarmColors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget affichant toutes les statistiques de reproduction
class ReproductionStatsWidget extends StatelessWidget {
  const ReproductionStatsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        if (provider.isLoadingStats) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(FarmColors.primaryGreen),
            ),
          );
        }

        if (provider.statsError != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: FarmColors.error),
                const SizedBox(height: 16),
                Text(
                  provider.statsError!,
                  style: const TextStyle(color: FarmColors.error),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    provider.loadReproductionStats();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }

        if (provider.reproductionStats == null) {
          return const Center(
            child: Text('Aucune donnée disponible'),
          );
        }

        final stats = provider.reproductionStats!;

        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.1,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          padding: const EdgeInsets.all(16),
          children: [
            StatCard(
              title: 'Truies Gestantes',
              value: '${stats.truiesGestantes}',
              icon: Icons.pregnant_woman,
              color: FarmColors.primaryGreen,
            ),
            StatCard(
              title: 'Mises bas ce mois',
              value: '${stats.misesBasMois}',
              icon: Icons.family_restroom,
              color: FarmColors.brownEarth,
            ),
            StatCard(
              title: 'Porcelets Sevrés',
              value: '${stats.porceletsSevres}',
              icon: Icons.pets,
              color: FarmColors.skyBlue,
            ),
            StatCard(
              title: 'Total Saillies',
              value: '${stats.totalSaillies}',
              icon: Icons.analytics,
              color: FarmColors.warning,
            ),
          ],
        );
      },
    );
  }
}

/// Carte du taux de réussite (plus grande)
class TauxReussiteCard extends StatelessWidget {
  const TauxReussiteCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, child) {
        if (provider.reproductionStats == null) {
          return const SizedBox.shrink();
        }

        final stats = provider.reproductionStats!;

        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: FarmColors.success.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: FarmColors.success,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Taux de Réussite',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  '${stats.tauxReussite.toStringAsFixed(1)}%',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: FarmColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Performance globale',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: FarmColors.grey,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}