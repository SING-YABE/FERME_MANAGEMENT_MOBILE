import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

/// accueil du module prévisionnel
class PredictionsMainScreen extends StatelessWidget {
  const PredictionsMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FarmColors.lightGrey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        title: const Text('📊 Prévisions de Prix'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            const SizedBox(height: 32),

            // SECTION ANIMAUX
            _buildSectionTitle('🐷', 'ANIMAUX'),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildPredictionCard(
                    context: context,
                    title: 'Prédiction',
                    subtitle: 'Ponctuelle',
                    description: 'Prix à une date précise',
                    icon: Icons.calendar_today,
                    gradient: const LinearGradient(
                      colors: [FarmColors.success, Color(0xFF3D8B40)],
                    ),
                    route: '/predictions/ponctuelle',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildPredictionCard(
                    context: context,
                    title: 'Évolution',
                    subtitle: 'Future',
                    description: 'Tendance sur plusieurs mois',
                    icon: Icons.trending_up,
                    gradient: const LinearGradient(
                      colors: [FarmColors.skyBlue, Color(0xFF4A90E2)],
                    ),
                    route: '/predictions/tendance',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            //SECTION ALIMENTS
            _buildSectionTitle('🌾', 'ALIMENTS'),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildPredictionCard(
                    context: context,
                    title: 'Prédiction',
                    subtitle: 'Ponctuelle',
                    description: 'Prix à une date précise',
                    icon: Icons.calendar_today,
                    gradient: const LinearGradient(
                      colors: [FarmColors.warning, Color(0xFFE67E22)],
                    ),
                    route: '/predictions/aliments/ponctuelle',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildPredictionCard(
                    context: context,
                    title: 'Évolution',
                    subtitle: 'Future',
                    description: 'Tendance sur plusieurs mois',
                    icon: Icons.trending_up,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE67E22), Color(0xFFD35400)],
                    ),
                    route: '/predictions/aliments/tendance',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            FarmColors.primaryGreen.withOpacity(0.1),
            FarmColors.skyBlue.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FarmColors.primaryGreen.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(Icons.psychology, size: 48, color: FarmColors.primaryGreen),
          const SizedBox(height: 8),
          Text(
            'Consultez les prévisions de prix basées sur l\'analyse de données historiques',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // TITRE DE SECTION
  Widget _buildSectionTitle(String emoji, String title) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  // CARTE RÉUTILISABLE
  Widget _buildPredictionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required Gradient gradient,
    required String route,
  }) {
    return InkWell(
      onTap: () => context.go(route),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              subtitle,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }
}
