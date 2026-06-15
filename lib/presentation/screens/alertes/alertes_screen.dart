import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/alertes_provider.dart';
import '../../../data/models/alerte_models.dart';

class AlertesScreen extends StatefulWidget {
  const AlertesScreen({super.key});

  @override
  State<AlertesScreen> createState() => _AlertesScreenState();
}

class _AlertesScreenState extends State<AlertesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AlertesProvider>().loadAlertes();
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FarmColors.background,
      appBar: AppBar(
        title: Row(children: [
          const Text('Alertes & IA'),
          const SizedBox(width: 8),
          Consumer<AlertesProvider>(
            builder: (_, p, __) => p.nbAlertsCritiques > 0
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: FarmColors.error,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${p.nbAlertsCritiques}',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ]),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Alertes élevage', icon: Icon(Icons.notifications_active)),
            Tab(text: 'Prix aliments', icon: Icon(Icons.grass)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: const [
          _AlertesElevageTab(),
          _PrixAlimentsTab(),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Onglet alertes élevage
// ─────────────────────────────────────────────────────────────────────────────

class _AlertesElevageTab extends StatelessWidget {
  const _AlertesElevageTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<AlertesProvider>(builder: (_, provider, __) {
      if (provider.isLoadingAlertes) {
        return const Center(child: CircularProgressIndicator());
      }

      final summary = provider.alertesSummary;

      if (summary == null || !summary.hasAlerts) {
        return RefreshIndicator(
          onRefresh: () => provider.loadAlertes(),
          child: ListView(
            children: const [
              SizedBox(height: 80),
              Center(
                child: Column(children: [
                  Icon(Icons.check_circle_outline,
                      size: 64, color: FarmColors.success),
                  SizedBox(height: 16),
                  Text('Aucune alerte active',
                      style:
                          TextStyle(color: Colors.grey, fontSize: 16)),
                ]),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: () => provider.loadAlertes(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Résumé
            _SummaryBanner(
              total: summary.totalAlerts,
              critical: summary.criticalCount,
              warning: summary.warningCount,
            ),
            const SizedBox(height: 16),
            // Liste des alertes
            ...summary.alerts.map((a) => _AlerteCard(alerte: a)),
          ],
        ),
      );
    });
  }
}

class _SummaryBanner extends StatelessWidget {
  final int total;
  final int critical;
  final int warning;

  const _SummaryBanner({
    required this.total,
    required this.critical,
    required this.warning,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: critical > 0
              ? [FarmColors.error.withOpacity(0.8), FarmColors.error]
              : [FarmColors.warning.withOpacity(0.8), FarmColors.warning],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        Icon(
          critical > 0 ? Icons.warning_amber : Icons.info_outline,
          color: Colors.white,
          size: 32,
        ),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$total alerte(s) active(s)',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
          Text('$critical critique(s) · $warning avertissement(s)',
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ]),
      ]),
    );
  }
}

class _AlerteCard extends StatelessWidget {
  final AlerteIA alerte;
  const _AlerteCard({required this.alerte});

  @override
  Widget build(BuildContext context) {
    final color =
        alerte.isCritical ? FarmColors.error : FarmColors.warning;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.withOpacity(0.4)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(
            alerte.isCritical ? Icons.error_outline : Icons.warning_amber,
            color: color,
          ),
        ),
        title: Text(alerte.message,
            style: const TextStyle(fontSize: 13)),
        subtitle: alerte.type != null ? Text(alerte.type!) : null,
        trailing: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            alerte.isCritical ? 'CRITIQUE' : 'AVERT.',
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 11),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Onglet prédictions prix aliments
// ─────────────────────────────────────────────────────────────────────────────

class _PrixAlimentsTab extends StatefulWidget {
  const _PrixAlimentsTab();

  @override
  State<_PrixAlimentsTab> createState() => _PrixAlimentsTabState();
}

class _PrixAlimentsTabState extends State<_PrixAlimentsTab> {
  final _alimentCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  int _months = 3;
  bool _isFuture = false;

  final List<String> _alimentsSuggeres = [
    'maïs', 'mil', 'sorgho', 'soja', 'tourteau soja',
    'son de maïs', 'drèche', 'farine de poisson',
  ];

  @override
  void initState() {
    super.initState();
    _dateCtrl.text = DateFormat('yyyy-MM-dd').format(
      DateTime.now().add(const Duration(days: 30)),
    );
  }

  @override
  void dispose() {
    _alimentCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  Future<void> _predict() async {
    if (_alimentCtrl.text.isEmpty) return;
    final provider = context.read<AlertesProvider>();

    if (_isFuture) {
      await provider.predictAlimentFuture(
        alimentType: _alimentCtrl.text.trim(),
        months: _months,
      );
    } else {
      await provider.predictAliment(
        alimentType: _alimentCtrl.text.trim(),
        predictionDate: _dateCtrl.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AlertesProvider>(builder: (_, provider, __) {
      final fmt = NumberFormat('#,###', 'fr_FR');

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Toggle ponctuelle / future
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Date précise')),
              ButtonSegment(value: true, label: Text('Tendance future')),
            ],
            selected: {_isFuture},
            onSelectionChanged: (s) {
              setState(() => _isFuture = s.first);
              provider.clearPredictions();
            },
          ),
          const SizedBox(height: 16),

          // Sélection aliment
          Autocomplete<String>(
            optionsBuilder: (v) => _alimentsSuggeres
                .where((s) => s
                    .toLowerCase()
                    .contains(v.text.toLowerCase()))
                .toList(),
            onSelected: (s) => _alimentCtrl.text = s,
            fieldViewBuilder: (_, ctrl, focus, _onEditDone) {
              _alimentCtrl.addListener(() {
                if (ctrl.text != _alimentCtrl.text) {
                  ctrl.text = _alimentCtrl.text;
                }
              });
              return TextFormField(
                controller: ctrl,
                focusNode: focus,
                decoration: const InputDecoration(
                  labelText: 'Type d\'aliment',
                  hintText: 'Ex: maïs, soja, son de maïs…',
                  prefixIcon: Icon(Icons.grass),
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => _alimentCtrl.text = v,
              );
            },
          ),
          const SizedBox(height: 12),

          if (!_isFuture) ...[
            // Date cible
            TextFormField(
              controller: _dateCtrl,
              decoration: const InputDecoration(
                labelText: 'Date de prédiction (yyyy-MM-dd)',
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
            ),
          ] else ...[
            // Nombre de mois
            Row(children: [
              const Text('Horizon : '),
              Slider(
                value: _months.toDouble(),
                min: 1,
                max: 6,
                divisions: 5,
                label: '$_months mois',
                activeColor: FarmColors.lightGreen,
                onChanged: (v) => setState(() => _months = v.toInt()),
              ),
              Text('$_months mois'),
            ]),
          ],

          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: (provider.isLoadingPrediction ||
                      provider.isLoadingFuture)
                  ? null
                  : _predict,
              icon: (provider.isLoadingPrediction || provider.isLoadingFuture)
                  ? const SizedBox(
                      height: 18, width: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.auto_graph),
              label: const Text('Prédire le prix'),
              style: ElevatedButton.styleFrom(
                backgroundColor: FarmColors.lightGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          // Erreur
          if (provider.predictionError != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: FarmColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(provider.predictionError!,
                    style: const TextStyle(color: FarmColors.error)),
              ),
            ),

          // Résultat ponctuel
          if (provider.predictionAliment != null) ...[
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            _PredictionResult(prediction: provider.predictionAliment!),
          ],

          // Résultat futur
          if (provider.predictionFuture != null) ...[
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            _PredictionFutureResult(future: provider.predictionFuture!),
          ],
        ]),
      );
    });
  }
}

class _PredictionResult extends StatelessWidget {
  final PredictionAliment prediction;
  const _PredictionResult({required this.prediction});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'fr_FR');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FarmColors.lightGreen.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: FarmColors.lightGreen.withOpacity(0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${prediction.alimentType} — ${prediction.date}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Prix prédit'),
          Text('${fmt.format(prediction.prixPredit)} FCFA/kg',
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: FarmColors.primaryGreen)),
        ]),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Intervalle', style: TextStyle(color: Colors.grey)),
          Text(
              '${fmt.format(prediction.intervalleMin)} – ${fmt.format(prediction.intervalleMax)} FCFA/kg',
              style: const TextStyle(color: Colors.grey)),
        ]),
        if (prediction.categorie != null) ...[
          const SizedBox(height: 6),
          Text('Catégorie : ${prediction.categorie}',
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ]),
    );
  }
}

class _PredictionFutureResult extends StatelessWidget {
  final PredictionAlimentFuture future;
  const _PredictionFutureResult({required this.future});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'fr_FR');
    final tendanceColor = future.tendance == 'hausse'
        ? FarmColors.error
        : future.tendance == 'baisse'
            ? FarmColors.success
            : FarmColors.warning;
    final tendanceIcon = future.tendance == 'hausse'
        ? Icons.trending_up
        : future.tendance == 'baisse'
            ? Icons.trending_down
            : Icons.trending_flat;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text('${future.alimentType} — ${future.months} mois',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const Spacer(),
        Icon(tendanceIcon, color: tendanceColor),
        const SizedBox(width: 4),
        Text(future.tendance,
            style: TextStyle(
                color: tendanceColor, fontWeight: FontWeight.bold)),
      ]),
      const SizedBox(height: 8),
      Text('Prix moyen prédit : ${fmt.format(future.prixMoyen)} FCFA/kg',
          style: const TextStyle(
              fontWeight: FontWeight.w600, fontSize: 14)),
      const SizedBox(height: 12),

      // Liste mensuelle
      ...future.predictions.map((p) => ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.circle, size: 10, color: FarmColors.lightGreen),
            title: Text(p.date),
            trailing: Text('${fmt.format(p.prixPredit)} FCFA/kg',
                style: const TextStyle(fontWeight: FontWeight.w600)),
          )),
    ]);
  }
}
