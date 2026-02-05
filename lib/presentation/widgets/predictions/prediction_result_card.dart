import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../data/models/prediction_models.dart';
import '../../../../core/theme/app_theme.dart';

/// Carte affichant le résultat d'une prédiction ponctuelle
class PredictionResultCard extends StatelessWidget {
  final PredictionPonctuelle prediction;
  final VoidCallback? onNouvelle;

  const PredictionResultCard({
    super.key,
    required this.prediction,
    this.onNouvelle,
  });

  Color _getConfianceColor() {
    switch (prediction.confianceNiveau) {
      case 'haute':
        return FarmColors.success;
      case 'faible':
        return FarmColors.error;
      default:
        return FarmColors.warning;
    }
  }

  IconData _getConfianceIcon() {
    switch (prediction.confianceNiveau) {
      case 'haute':
        return Icons.verified;
      case 'faible':
        return Icons.warning;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Résultat de la prédiction',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              _buildConfianceBadge(),
            ],
          ),
          const SizedBox(height: 24),
          _buildPrixPredit(),
          const SizedBox(height: 24),
          _buildIntervalleConfiance(),
          const SizedBox(height: 24),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildConfianceBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getConfianceColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getConfianceColor().withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getConfianceIcon(), size: 16, color: _getConfianceColor()),
          const SizedBox(width: 6),
          Text(
            prediction.confiance,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _getConfianceColor(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrixPredit() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            FarmColors.success.withOpacity(0.1),
            FarmColors.primaryGreen.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FarmColors.success.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            'Prix prédit',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${NumberFormat('#,###').format(prediction.prixPredit)} FCFA',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: FarmColors.success,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'pour le ${prediction.date}',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildIntervalleConfiance() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Intervalle de confiance',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${NumberFormat('#,###').format(prediction.intervalleMin)} F',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: FarmColors.error,
              ),
            ),
            Text(
              '${NumberFormat('#,###').format(prediction.intervalleMax)} F',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: FarmColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value:
                (prediction.prixPredit - prediction.intervalleMin) /
                (prediction.intervalleMax - prediction.intervalleMin),
            minHeight: 12,
            backgroundColor: FarmColors.error.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation(FarmColors.success),
          ),
        ),
        const SizedBox(height: 8),
        // Center(
        //   child: Text(
        //     'Marge d\'erreur : ±${prediction.margeErreur.toStringAsFixed(1)}%',
        //     style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        //   ),
        // ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onNouvelle,
            icon: const Icon(Icons.refresh),
            label: const Text('Nouvelle'),
            style: OutlinedButton.styleFrom(
              foregroundColor: FarmColors.success,
              side: const BorderSide(color: FarmColors.success),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/predictions/tendance');
            },
            icon: const Icon(Icons.trending_up),
            label: const Text('Évolution'),
            style: ElevatedButton.styleFrom(
              backgroundColor: FarmColors.skyBlue,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
