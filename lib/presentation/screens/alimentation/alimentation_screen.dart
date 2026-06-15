import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/alimentation_provider.dart';
import '../../../data/models/alimentation_models.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Écran principal Alimentation
// ─────────────────────────────────────────────────────────────────────────────

class AlimentationScreen extends StatefulWidget {
  const AlimentationScreen({super.key});

  @override
  State<AlimentationScreen> createState() =>
      _AlimentationScreenState();
}

class _AlimentationScreenState extends State<AlimentationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AlimentationProvider>().loadAll();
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
        title: const Text('Alimentation'),
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Historique', icon: Icon(Icons.history)),
            Tab(text: 'Ration référence', icon: Icon(Icons.book)),
            Tab(text: 'Calcul coût', icon: Icon(Icons.calculate)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: const [
          _HistoriqueTab(),
          _RationReferenceTab(), // StatefulWidget — pas besoin de const ici
          _CalculCoutTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Enregistrer ration'),
        backgroundColor: FarmColors.lightGreen,
      ),
    );
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _AddAlimentationSheet(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Onglet historique
// ─────────────────────────────────────────────────────────────────────────────

class _HistoriqueTab extends StatelessWidget {
  const _HistoriqueTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<AlimentationProvider>(builder: (_, provider, __) {
      if (provider.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (provider.alimentations.isEmpty) {
        return const _EmptyView(message: 'Aucune ration enregistrée');
      }

      return RefreshIndicator(
        onRefresh: () => provider.loadAlimentations(),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.alimentations.length,
          itemBuilder: (_, i) =>
              _AlimentationCard(alimentation: provider.alimentations[i]),
        ),
      );
    });
  }
}

class _AlimentationCard extends StatelessWidget {
  final Alimentation alimentation;
  const _AlimentationCard({required this.alimentation});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###', 'fr_FR');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(
              alimentation.mode == 'ACHAT'
                  ? Icons.shopping_cart
                  : Icons.precision_manufacturing,
              color: FarmColors.lightGreen,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(alimentation.mode,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            Text(alimentation.date,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ]),
          const SizedBox(height: 6),
          Text('${alimentation.ingredients.length} ingrédient(s)',
              style: const TextStyle(fontSize: 13)),
          if (alimentation.codeAnimal != null)
            Text('Animal : ${alimentation.codeAnimal}',
                style: const TextStyle(fontSize: 13)),
          if (alimentation.coutTotal != null)
            Text(
              'Coût total : ${fmt.format(alimentation.coutTotal!)} FCFA',
              style: TextStyle(
                  color: FarmColors.brownEarth,
                  fontWeight: FontWeight.w600),
            ),
          if (alimentation.sourceReference != null)
            Text(
              'Réf : ${alimentation.sourceReference}',
              style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  fontSize: 11,
                  color: Colors.grey),
            ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Onglet ration de référence
// ─────────────────────────────────────────────────────────────────────────────

class _RationReferenceTab extends StatefulWidget {
  const _RationReferenceTab();

  @override
  State<_RationReferenceTab> createState() =>
      _RationReferenceTabState();
}

class _RationReferenceTabState extends State<_RationReferenceTab> {
  final List<String> _stades = [
    'Porcelet',
    'Croissance',
    'Finition',
    'Truie gestante',
    'Truie allaitante',
    'Verrat',
  ];
  String _selectedStade = 'Croissance';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AlimentationProvider>().loadRationReference(_selectedStade);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AlimentationProvider>(builder: (_, provider, __) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Sélecteur de stade
          DropdownButtonFormField<String>(
            value: _selectedStade,
            decoration: const InputDecoration(
                labelText: 'Stade physiologique',
                border: OutlineInputBorder()),
            items: _stades
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (s) {
              if (s != null) {
                setState(() => _selectedStade = s);
                provider.loadRationReference(s);
              }
            },
          ),
          const SizedBox(height: 16),

          if (provider.isLoadingRation)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (provider.rationReference == null)
            // Afficher l'erreur API ou un message de chargement
            Padding(
              padding: const EdgeInsets.only(top: 32),
              child: Column(children: [
                const Icon(Icons.grass, size: 48, color: Colors.grey),
                const SizedBox(height: 12),
                Text(
                  provider.error != null
                      ? 'Erreur : ${provider.error}'
                      : 'Aucune donnée pour ce stade',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () =>
                      provider.loadRationReference(_selectedStade),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: FarmColors.lightGreen),
                ),
              ]),
            )
          else
            _RationCard(ration: provider.rationReference!),
        ]),
      );
    });
  }
}

class _RationCard extends StatelessWidget {
  final RationReference ration;
  const _RationCard({required this.ration});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###.##', 'fr_FR');

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Entête
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: FarmColors.lightGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: FarmColors.lightGreen.withOpacity(0.3)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(ration.stadePhysiologique,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          Text(ration.sourceReference,
              style: const TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey)),
        ]),
      ),
      const SizedBox(height: 16),

      // Proportions
      const Text('Composition (% MS)',
          style:
              TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      const SizedBox(height: 8),
      _RationRow('Son de maïs', ration.sonMaisPct),
      _RationRow('Drèche brasserie', ration.drecheBrasseriePct),
      _RationRow('Drèche dolo', ration.drecheDoloPct),
      _RationRow('Tourteau coton', ration.tourteauCotonPct),
      _RationRow('Farine de poisson', ration.farinePoissonPct),
      _RationRow('Coquillage', ration.coquillagePct),
      _RationRow('Sel', ration.selPct),
      const SizedBox(height: 16),

      // Quantités journalières
      const Text('Quantités journalières',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      const SizedBox(height: 8),
      Text(
          '${fmt.format(ration.quantiteJournaliereMinKg)} – ${fmt.format(ration.quantiteJournaliereMaxKg)} kg/j'),
      Text('Eau : ${fmt.format(ration.eauJournaliereLitres)} L/j'),
      const SizedBox(height: 16),

      // Coût estimé
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: (ration.coutConformeRegleEconomique
                  ? FarmColors.success
                  : FarmColors.warning)
              .withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Icon(
            ration.coutConformeRegleEconomique
                ? Icons.check_circle
                : Icons.warning,
            color: ration.coutConformeRegleEconomique
                ? FarmColors.success
                : FarmColors.warning,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      'Coût estimé : ${fmt.format(ration.coutEstimeParKgFcfa)} FCFA/kg',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(ration.noteEconomique,
                      style:
                          const TextStyle(fontSize: 11, color: Colors.grey)),
                ]),
          ),
        ]),
      ),
    ]);
  }
}

class _RationRow extends StatelessWidget {
  final String label;
  final double pct;
  const _RationRow(this.label, this.pct);

  @override
  Widget build(BuildContext context) {
    if (pct == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        Expanded(
            child: Text(label, style: const TextStyle(fontSize: 13))),
        Text('${pct.toStringAsFixed(1)} %',
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 13)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Onglet calcul coût ration
// ─────────────────────────────────────────────────────────────────────────────

class _CalculCoutTab extends StatefulWidget {
  const _CalculCoutTab();

  @override
  State<_CalculCoutTab> createState() => _CalculCoutTabState();
}

class _CalculCoutTabState extends State<_CalculCoutTab> {
  // Liste d'ingrédients saisis par l'utilisateur
  final List<_IngredientEntry> _entries = [];

  void _addEntry() {
    setState(() => _entries.add(_IngredientEntry()));
  }

  Future<void> _calculate() async {
    final ingredients = _entries
        .where((e) => e.ingredientId != null && e.quantiteKg > 0)
        .map((e) => IngredientAlimentation(
              ingredientId: e.ingredientId!,
              quantiteKg: e.quantiteKg,
              prixUnitaire: e.prixUnitaire,
            ))
        .toList();

    if (ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Ajoutez au moins un ingrédient'),
      ));
      return;
    }

    await context.read<AlimentationProvider>().calculerCout(ingredients);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AlimentationProvider>(builder: (_, provider, __) {
      final fmt = NumberFormat('#,###.##', 'fr_FR');
      final cout = provider.coutRation;

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Composez votre ration',
              style:
                  TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),

          // Lignes d'ingrédients
          ..._entries.asMap().entries.map((entry) => _IngredientRow(
                index: entry.key,
                data: entry.value,
                ingredients: provider.ingredients,
                onRemove: () => setState(() => _entries.removeAt(entry.key)),
              )),

          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addEntry,
            icon: const Icon(Icons.add),
            label: const Text('Ajouter un ingrédient'),
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: provider.isCalculating ? null : _calculate,
              icon: provider.isCalculating
                  ? const SizedBox(
                      height: 18, width: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.calculate),
              label: const Text('Calculer le coût'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: FarmColors.primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),

          if (cout != null) ...[
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            const Text('Résultat',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            _ResultRow('Coût total',
                '${fmt.format(cout.coutTotalFcfa)} FCFA'),
            _ResultRow('Quantité totale',
                '${fmt.format(cout.quantiteTotaleKg)} kg'),
            _ResultRow('Coût par kg',
                '${fmt.format(cout.coutParKgFcfa)} FCFA/kg'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (cout.conformeRegleEconomique
                        ? FarmColors.success
                        : FarmColors.error)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                Icon(
                  cout.conformeRegleEconomique
                      ? Icons.check_circle
                      : Icons.warning,
                  color: cout.conformeRegleEconomique
                      ? FarmColors.success
                      : FarmColors.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    cout.conformeRegleEconomique
                        ? 'Conforme (≤ ${fmt.format(cout.seuilCoutMaxFcfa)} FCFA/kg — règle Thamani)'
                        : cout.alerte ??
                            'Coût élevé (> ${fmt.format(cout.seuilCoutMaxFcfa)} FCFA/kg)',
                    style: TextStyle(
                      color: cout.conformeRegleEconomique
                          ? FarmColors.success
                          : FarmColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ]),
            ),
          ],
        ]),
      );
    });
  }
}

class _IngredientEntry {
  int? ingredientId;
  double quantiteKg = 0;
  double prixUnitaire = 0;
}

class _IngredientRow extends StatelessWidget {
  final int index;
  final _IngredientEntry data;
  final List<Ingredient> ingredients;
  final VoidCallback onRemove;

  const _IngredientRow({
    required this.index,
    required this.data,
    required this.ingredients,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Ligne 1 : dropdown + bouton supprimer
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                value: data.ingredientId,
                hint: const Text('Sélectionner ingrédient',
                    style: TextStyle(fontSize: 13)),
                isExpanded: true, // évite le overflow horizontal
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  border: OutlineInputBorder(),
                ),
                items: ingredients
                    .map((i) => DropdownMenuItem(
                          value: i.id,
                          child: Text(i.nom,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13)),
                        ))
                    .toList(),
                onChanged: (v) => data.ingredientId = v,
              ),
            ),
            const SizedBox(width: 4),
            InkWell(
              onTap: onRemove,
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.remove_circle_outline,
                    color: Colors.red, size: 22),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          // Ligne 2 : quantité et prix côte-à-côte
          Row(children: [
            Expanded(
              child: TextFormField(
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Qté (kg)',
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => data.quantiteKg = double.tryParse(v) ?? 0,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Prix FCFA/kg',
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) =>
                    data.prixUnitaire = double.tryParse(v) ?? 0,
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final String value;
  const _ResultRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        Expanded(
            child: Text(label, style: const TextStyle(color: Colors.grey))),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Formulaire ajout ration
// ─────────────────────────────────────────────────────────────────────────────

class _AddAlimentationSheet extends StatefulWidget {
  const _AddAlimentationSheet();

  @override
  State<_AddAlimentationSheet> createState() =>
      _AddAlimentationSheetState();
}

class _AddAlimentationSheetState extends State<_AddAlimentationSheet> {
  final _dateCtrl = TextEditingController();
  String _mode = 'ACHAT';
  final List<_IngredientEntry> _entries = [_IngredientEntry()];

  @override
  void initState() {
    super.initState();
    _dateCtrl.text =
        DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ingredients = _entries
        .where((e) => e.ingredientId != null && e.quantiteKg > 0)
        .map((e) => IngredientAlimentation(
              ingredientId: e.ingredientId!,
              quantiteKg: e.quantiteKg,
              prixUnitaire: e.prixUnitaire,
            ))
        .toList();

    if (ingredients.isEmpty) return;

    final data = AlimentationCreate(
      date: _dateCtrl.text,
      mode: _mode,
      ingredients: ingredients,
    );

    final ok =
        await context.read<AlimentationProvider>().createAlimentation(data);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? 'Ration enregistrée' : 'Erreur'),
        backgroundColor: ok ? FarmColors.success : FarmColors.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AlimentationProvider>();
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Enregistrer une ration',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            value: _mode,
            decoration: const InputDecoration(
                labelText: 'Mode', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'ACHAT', child: Text('Achat')),
              DropdownMenuItem(
                  value: 'FABRICATION', child: Text('Fabrication')),
            ],
            onChanged: (v) => setState(() => _mode = v ?? 'ACHAT'),
          ),
          const SizedBox(height: 12),

          TextFormField(
            controller: _dateCtrl,
            decoration: const InputDecoration(
                labelText: 'Date (yyyy-MM-dd)',
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),

          ..._entries.asMap().entries.map((entry) => _IngredientRow(
                index: entry.key,
                data: entry.value,
                ingredients: provider.ingredients,
                onRemove: () =>
                    setState(() => _entries.removeAt(entry.key)),
              )),

          OutlinedButton.icon(
            onPressed: () =>
                setState(() => _entries.add(_IngredientEntry())),
            icon: const Icon(Icons.add),
            label: const Text('Ingrédient'),
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: provider.isSaving ? null : _submit,
              style: ElevatedButton.styleFrom(
                  backgroundColor: FarmColors.lightGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              child: const Text('Enregistrer',
                  style: TextStyle(fontSize: 16)),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widget commun
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyView extends StatelessWidget {
  final String message;
  const _EmptyView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.grass, size: 64, color: Colors.grey),
        const SizedBox(height: 16),
        Text(message,
            style: const TextStyle(color: Colors.grey, fontSize: 16)),
      ]),
    );
  }
}
