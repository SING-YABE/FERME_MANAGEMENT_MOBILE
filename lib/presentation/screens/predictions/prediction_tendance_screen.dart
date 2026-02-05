import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/predictions_provider.dart';
import '../../../data/models/prediction_models.dart';

/// Écran de prédiction d'évolution future
class PredictionTendanceScreen extends StatefulWidget {
  const PredictionTendanceScreen({super.key});

  @override
  State<PredictionTendanceScreen> createState() =>
      _PredictionTendanceScreenState();
}

class _PredictionTendanceScreenState extends State<PredictionTendanceScreen> {
  String? _selectedAnimalType;
  int _selectedMonths = 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PredictionsProvider>().clearFuture();
    });
  }

  Future<void> _calculerEvolution() async {
    if (_selectedAnimalType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez choisir un type d\'animal'),
          backgroundColor: FarmColors.error,
        ),
      );
      return;
    }

    final provider = context.read<PredictionsProvider>();

    await provider.loadPredictionFuture(
      animalType: _selectedAnimalType!,
      months: _selectedMonths,
    );

    if (!mounted) return;

    if (provider.errorFuture != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorFuture!),
          backgroundColor: FarmColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FarmColors.lightGrey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // GoRouter : navigation directe vers la route home ('/')
            context.go(AppRouter.home);
          },
        ),
        title: const Text('📈 Évolution Future'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            onPressed: () {
              Navigator.pushReplacementNamed(
                context,
                '/predictions/ponctuelle',
              );
            },
            tooltip: 'Basculer vers Ponctuelle',
          ),
        ],
      ),
      body: Consumer<PredictionsProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildFormCard(),
                const SizedBox(height: 20),
                if (provider.isLoadingFuture) _buildLoadingCard(),
                if (provider.predictionFuture != null) ...[
                  _buildChartCard(provider.predictionFuture!),
                  const SizedBox(height: 20),
                  _buildDetailsCard(provider.predictionFuture!),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Paramètres d\'évolution',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          _buildAnimalTypeDropdown(),
          const SizedBox(height: 20),
          _buildMonthsSlider(),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _calculerEvolution,
            style: ElevatedButton.styleFrom(
              backgroundColor: FarmColors.skyBlue,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.trending_up, size: 22),
                SizedBox(width: 12),
                Text(
                  'Voir l\'évolution',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimalTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Type d\'animal',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _selectedAnimalType,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.pets, color: FarmColors.skyBlue),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
          hint: const Text('Sélectionnez un type'),
          items: AnimalType.all.map((type) {
            return DropdownMenuItem(
              value: type.value,
              child: Row(
                children: [
                  Text(type.icon, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Text(type.label),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) => setState(() => _selectedAnimalType = value),
        ),
      ],
    );
  }

  Widget _buildMonthsSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Durée de prédiction',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: FarmColors.skyBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$_selectedMonths mois',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: FarmColors.skyBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Slider(
          value: _selectedMonths.toDouble(),
          min: 1,
          max: 12,
          divisions: 11,
          activeColor: FarmColors.skyBlue,
          label: '$_selectedMonths mois',
          onChanged: (value) {
            setState(() => _selectedMonths = value.toInt());
          },
        ),
      ],
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const CircularProgressIndicator(color: FarmColors.skyBlue),
          const SizedBox(height: 20),
          Text(
            'Analyse des tendances...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(PredictionFuture prediction) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Évolution des prix',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              _buildTendanceBadge(prediction),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(height: 250, child: _buildChart(prediction)),
        ],
      ),
    );
  }

  Widget _buildTendanceBadge(PredictionFuture prediction) {
    Color color;
    IconData icon;

    switch (prediction.tendance) {
      case 'hausse':
        color = FarmColors.success;
        icon = Icons.trending_up;
        break;
      case 'baisse':
        color = FarmColors.error;
        icon = Icons.trending_down;
        break;
      default:
        color = FarmColors.warning;
        icon = Icons.trending_flat;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            prediction.tendance.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(PredictionFuture prediction) {
    final spots = prediction.predictions
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.prixPredit))
        .toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 5000,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: Colors.grey.shade200, strokeWidth: 1);
          },
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 50,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${(value / 1000).toStringAsFixed(0)}k',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= prediction.predictions.length) {
                  return const SizedBox.shrink();
                }
                final date = DateFormat('MMM', 'fr').format(
                  DateTime.parse(prediction.predictions[value.toInt()].date),
                );
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    date,
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                  ),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: FarmColors.skyBlue,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: FarmColors.skyBlue.withOpacity(0.1),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final pred = prediction.predictions[spot.x.toInt()];
                return LineTooltipItem(
                  '${NumberFormat('#,###').format(pred.prixPredit)} F\n${pred.date}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsCard(PredictionFuture prediction) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Détails par mois',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...prediction.predictions.asMap().entries.map((e) {
            final pred = e.value;
            final isLast = e.key == prediction.predictions.length - 1;
            return _buildMonthDetail(pred, isLast);
          }),
        ],
      ),
    );
  }

  Widget _buildMonthDetail(PredictionPonctuelle pred, bool isLast) {
    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FarmColors.skyBlue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: FarmColors.skyBlue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: FarmColors.skyBlue.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.calendar_month,
              color: FarmColors.skyBlue,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat(
                    'MMMM yyyy',
                    'fr',
                  ).format(DateTime.parse(pred.date)),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${NumberFormat('#,###').format(pred.intervalleMin)} - ${NumberFormat('#,###').format(pred.intervalleMax)} F',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Text(
            '${NumberFormat('#,###').format(pred.prixPredit)} F',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: FarmColors.skyBlue,
            ),
          ),
        ],
      ),
    );
  }
}
