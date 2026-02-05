import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/predictions_provider.dart';
import '../../../data/models/prediction_models.dart';
import '../../widgets/predictions/prediction_result_card.dart';

/// Écran de prédiction ponctuelle
class PredictionPonctuelleScreen extends StatefulWidget {
  const PredictionPonctuelleScreen({super.key});

  @override
  State<PredictionPonctuelleScreen> createState() =>
      _PredictionPonctuelleScreenState();
}

class _PredictionPonctuelleScreenState
    extends State<PredictionPonctuelleScreen> {
  String? _selectedAnimalType;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 30));

  @override
  void initState() {
    super.initState();
    // Réinitialiser au chargement
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PredictionsProvider>().clearPonctuelle();
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: FarmColors.success,
              onPrimary: FarmColors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _calculerPrediction() async {
    if (_selectedAnimalType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez choisir un type d\'animal'),
          backgroundColor: FarmColors.error,
        ),
      );
      return;
    }

    final dateFormatted = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final provider = context.read<PredictionsProvider>();

    await provider.loadPredictionPonctuelle(
      animalType: _selectedAnimalType!,
      predictionDate: dateFormatted,
    );

    if (!mounted) return;

    if (provider.errorPonctuelle != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorPonctuelle!),
          backgroundColor: FarmColors.error,
        ),
      );
    }
  }

  void _nouvellePrediction() {
    context.read<PredictionsProvider>().clearPonctuelle();
    setState(() {
      _selectedAnimalType = null;
      _selectedDate = DateTime.now().add(const Duration(days: 30));
    });
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FarmColors.lightGrey,

      // ===== APP BAR =====
      appBar: AppBar(
        // ← Flèche retour qui ramène TOUJOURS à la page Home
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // GoRouter : navigation directe vers la route home ('/')
            context.go(AppRouter.home);
          },
        ),

        title: const Text('🎯 Prédiction Ponctuelle'),
        elevation: 0,

        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            onPressed: () {
              // Navigation vers la prédiction de tendance
              context.go(AppRouter.predictionTendance);
            },
            tooltip: 'Basculer vers Évolution',
          ),
        ],
      ),

      // ===== CONTENU =====
      body: Consumer<PredictionsProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildFormCard(),
                const SizedBox(height: 20),

                if (provider.isLoadingPonctuelle) _buildLoadingCard(),

                if (provider.predictionPonctuelle != null)
                  PredictionResultCard(
                    prediction: provider.predictionPonctuelle!,
                    onNouvelle: _nouvellePrediction,
                  ),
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
            'Paramètres de prédiction',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          _buildAnimalTypeDropdown(),
          const SizedBox(height: 20),
          _buildDateSelector(),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _calculerPrediction,
            style: ElevatedButton.styleFrom(
              backgroundColor: FarmColors.success,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calculate, size: 22),
                SizedBox(width: 12),
                Text(
                  'Calculer le prix',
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
            prefixIcon: const Icon(Icons.pets, color: FarmColors.success),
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

  Widget _buildDateSelector() {
    final daysUntil = _selectedDate.difference(DateTime.now()).inDays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Date de prédiction',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: _selectDate,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey.shade50,
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: FarmColors.success),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('dd/MM/yyyy').format(_selectedDate),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Dans $daysUntil jours',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),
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
          const CircularProgressIndicator(color: FarmColors.success),
          const SizedBox(height: 20),
          Text(
            'Analyse en cours...',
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
}
