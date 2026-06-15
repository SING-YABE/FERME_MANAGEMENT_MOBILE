import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/sante_provider.dart';
import '../../providers/animaux_provider.dart';
import '../../../data/models/sante_models.dart';
import '../../../data/models/animal_models.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Écran principal Santé
// ─────────────────────────────────────────────────────────────────────────────

class SanteScreen extends StatefulWidget {
  const SanteScreen({super.key});

  @override
  State<SanteScreen> createState() => _SanteScreenState();
}

class _SanteScreenState extends State<SanteScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() => setState(() {})); // reconstruire le FAB au changement d'onglet
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SanteProvider>().loadAllSoins();
      context.read<AnimauxProvider>().loadAnimaux();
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
        title: const Text('Santé & Suivi'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Soins', icon: Icon(Icons.medical_services)),
            Tab(text: 'Pesées', icon: Icon(Icons.monitor_weight)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: const [
          _SoinsTab(),
          _PeseesTab(),
        ],
      ),
      floatingActionButton: _tab.index == 0
          ? FloatingActionButton.extended(
              onPressed: () => _showAddSoinSheet(context),
              icon: const Icon(Icons.add),
              label: const Text('Nouveau soin'),
              backgroundColor: FarmColors.error,
            )
          : FloatingActionButton.extended(
              onPressed: () => _showAddPeseeSheet(context),
              icon: const Icon(Icons.add),
              label: const Text('Nouvelle pesée'),
              backgroundColor: FarmColors.brownEarth,
            ),
    );
  }

  void _showAddSoinSheet(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _AddSoinSheet(),
    );
  }

  void _showAddPeseeSheet(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _AddPeseeSheet(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Onglet soins
// ─────────────────────────────────────────────────────────────────────────────

class _SoinsTab extends StatelessWidget {
  const _SoinsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<SanteProvider>(builder: (_, provider, __) {
      if (provider.isLoadingSoins) {
        return const Center(child: CircularProgressIndicator());
      }
      if (provider.soins.isEmpty) {
        return const _EmptyView(message: 'Aucun soin enregistré');
      }

      return RefreshIndicator(
        onRefresh: () => provider.loadAllSoins(),
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.soins.length,
          itemBuilder: (_, i) => _SoinCard(soin: provider.soins[i]),
        ),
      );
    });
  }
}

class _SoinCard extends StatelessWidget {
  final SoinAnimal soin;
  const _SoinCard({required this.soin});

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
            const Icon(Icons.medical_services, size: 18, color: FarmColors.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(soin.motif,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Text(soin.dateSoin,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ]),
          const SizedBox(height: 6),
          if (soin.animalCode != null)
            Text('Animal : ${soin.animalCode}',
                style: const TextStyle(fontSize: 13)),
          Text('Traitement : ${soin.traitement}',
              style: const TextStyle(fontSize: 13)),
          Text('Vétérinaire : ${soin.veterinaire}',
              style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 6),
          Text('Coût total : ${fmt.format(soin.totalPrestation)} FCFA',
              style: TextStyle(
                  color: FarmColors.brownEarth, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Onglet pesées
// ─────────────────────────────────────────────────────────────────────────────

class _PeseesTab extends StatefulWidget {
  const _PeseesTab();

  @override
  State<_PeseesTab> createState() => _PeseesTabState();
}

class _PeseesTabState extends State<_PeseesTab> {
  Animal? _selectedAnimal;

  @override
  Widget build(BuildContext context) {
    final animauxProvider = context.watch<AnimauxProvider>();
    final santeProvider = context.watch<SanteProvider>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Sélection animal
        DropdownButtonFormField<Animal>(
          value: _selectedAnimal,
          hint: const Text('Sélectionner un animal'),
          decoration: const InputDecoration(
              border: OutlineInputBorder(), labelText: 'Animal'),
          items: animauxProvider.animauxDisponibles
              .map((a) => DropdownMenuItem(
                    value: a,
                    child: Text(a.displayName),
                  ))
              .toList(),
          onChanged: (a) {
            setState(() => _selectedAnimal = a);
            if (a != null) {
              santeProvider.loadPeseesByAnimal(a.id);
            }
          },
        ),
        const SizedBox(height: 16),

        if (santeProvider.isLoadingPesees)
          const Center(child: CircularProgressIndicator())
        else if (_selectedAnimal == null)
          const Center(
              child: Text('Sélectionnez un animal pour voir ses pesées'))
        else if (santeProvider.pesees.isEmpty)
          const _EmptyView(message: 'Aucune pesée pour cet animal')
        else
          Expanded(
            child: ListView.builder(
              itemCount: santeProvider.pesees.length,
              itemBuilder: (_, i) =>
                  _PeseeCard(pesee: santeProvider.pesees[i]),
            ),
          ),
      ]),
    );
  }
}

class _PeseeCard extends StatelessWidget {
  final Pesee pesee;
  const _PeseeCard({required this.pesee});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: FarmColors.brownEarth.withOpacity(0.15),
          child: const Icon(Icons.monitor_weight, color: FarmColors.brownEarth),
        ),
        title: Text('${pesee.poids.toStringAsFixed(1)} kg',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Text(pesee.datePesee),
        trailing: pesee.gmqDepuisPrecedente != null
            ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(
                  'GMQ',
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600]),
                ),
                Text(
                  '${pesee.gmqDepuisPrecedente!.toStringAsFixed(0)} g/j',
                  style: TextStyle(
                    color: pesee.gmqDepuisPrecedente! > 0
                        ? FarmColors.success
                        : FarmColors.error,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ])
            : null,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Formulaire soin
// ─────────────────────────────────────────────────────────────────────────────

class _AddSoinSheet extends StatefulWidget {
  const _AddSoinSheet();

  @override
  State<_AddSoinSheet> createState() => _AddSoinSheetState();
}

class _AddSoinSheetState extends State<_AddSoinSheet> {
  final _formKey = GlobalKey<FormState>();
  final _dateCtrl = TextEditingController();
  final _motifCtrl = TextEditingController();
  final _traitementCtrl = TextEditingController();
  final _traitementApporteCtrl = TextEditingController();
  final _vetCtrl = TextEditingController();
  final _coutCtrl = TextEditingController(text: '0');
  final _coutMedCtrl = TextEditingController(text: '0');
  final _obsCtrl = TextEditingController();

  // Soin collectif ou individuel
  bool _soinCollectif = false;
  Animal? _selectedAnimal;

  @override
  void initState() {
    super.initState();
    _dateCtrl.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    // Charger la liste des animaux
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnimauxProvider>().loadAnimaux();
    });
  }

  @override
  void dispose() {
    for (final c in [
      _dateCtrl, _motifCtrl, _traitementCtrl, _traitementApporteCtrl,
      _vetCtrl, _coutCtrl, _coutMedCtrl, _obsCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime.now());
    if (d != null) _dateCtrl.text = DateFormat('dd/MM/yyyy').format(d);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_soinCollectif && _selectedAnimal == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Sélectionnez un animal ou activez le soin collectif'),
        backgroundColor: FarmColors.warning,
      ));
      return;
    }

    final data = SoinCreate(
      codeAnimal: _soinCollectif ? null : _selectedAnimal?.codeAnimal,
      applyToAll: _soinCollectif,
      dateSoin: _dateCtrl.text.trim(),
      motif: _motifCtrl.text.trim(),
      traitement: _traitementCtrl.text.trim(),
      traitementApporte: _traitementApporteCtrl.text.trim().isEmpty
          ? null
          : _traitementApporteCtrl.text.trim(),
      veterinaire: _vetCtrl.text.trim(),
      cout: double.tryParse(_coutCtrl.text) ?? 0,
      coutMedicament: double.tryParse(_coutMedCtrl.text) ?? 0,
      observations: _obsCtrl.text.trim().isEmpty ? null : _obsCtrl.text.trim(),
    );

    final ok = await context.read<SanteProvider>().createSoin(data);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? 'Soin enregistré' : 'Erreur lors de l\'enregistrement'),
        backgroundColor: ok ? FarmColors.success : FarmColors.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SanteProvider>();
    final animauxProvider = context.watch<AnimauxProvider>();

    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // En-tête
            Row(children: [
              const Icon(Icons.medical_services, color: FarmColors.error),
              const SizedBox(width: 8),
              Text('Nouveau soin',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const Spacer(),
              IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context)),
            ]),
            const Divider(),
            const SizedBox(height: 8),

            // ── Toggle soin collectif ──────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: _soinCollectif
                    ? FarmColors.warning.withOpacity(0.1)
                    : FarmColors.primaryGreen.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _soinCollectif
                      ? FarmColors.warning.withOpacity(0.4)
                      : Colors.grey.withOpacity(0.2),
                ),
              ),
              child: SwitchListTile(
                title: Text(
                  _soinCollectif
                      ? 'Soin collectif (tous les animaux)'
                      : 'Soin individuel',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _soinCollectif
                        ? FarmColors.warning
                        : FarmColors.primaryGreen,
                  ),
                ),
                subtitle: Text(
                  _soinCollectif
                      ? 'Le soin sera appliqué à l\'ensemble du troupeau'
                      : 'Sélectionnez un animal ci-dessous',
                  style: const TextStyle(fontSize: 12),
                ),
                value: _soinCollectif,
                activeColor: FarmColors.warning,
                onChanged: (v) => setState(() {
                  _soinCollectif = v;
                  if (v) _selectedAnimal = null;
                }),
              ),
            ),
            const SizedBox(height: 12),

            // ── Sélection animal (si soin individuel) ─────────────────
            if (!_soinCollectif) ...[
              animauxProvider.isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: CircularProgressIndicator(),
                      ))
                  : DropdownButtonFormField<Animal>(
                      value: _selectedAnimal,
                      hint: const Text('Sélectionner un animal *'),
                      decoration: const InputDecoration(
                        labelText: 'Animal concerné',
                        prefixIcon: Icon(Icons.pets),
                        border: OutlineInputBorder(),
                      ),
                      items: animauxProvider.animauxDisponibles
                          .map((a) => DropdownMenuItem(
                                value: a,
                                child: Text(
                                  '${a.codeAnimal} — ${a.typeAnimalNom}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (a) => setState(() => _selectedAnimal = a),
                      validator: (_) => !_soinCollectif && _selectedAnimal == null
                          ? 'Sélectionnez un animal'
                          : null,
                    ),
              const SizedBox(height: 12),
            ],

            // ── Date ──────────────────────────────────────────────────
            TextFormField(
              controller: _dateCtrl,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(
                labelText: 'Date du soin *',
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 12),

            // ── Motif ─────────────────────────────────────────────────
            TextFormField(
              controller: _motifCtrl,
              decoration: const InputDecoration(
                labelText: 'Motif *',
                hintText: 'Ex: Vaccination, Maladie, Blessure…',
                prefixIcon: Icon(Icons.assignment),
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 12),

            // ── Traitement ────────────────────────────────────────────
            TextFormField(
              controller: _traitementCtrl,
              decoration: const InputDecoration(
                labelText: 'Traitement prescrit *',
                hintText: 'Ex: Antibiotique, Vaccin…',
                prefixIcon: Icon(Icons.medication),
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _traitementApporteCtrl,
              decoration: const InputDecoration(
                labelText: 'Traitement apporté (optionnel)',
                hintText: 'Détail du produit utilisé…',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // ── Vétérinaire ───────────────────────────────────────────
            TextFormField(
              controller: _vetCtrl,
              decoration: const InputDecoration(
                labelText: 'Vétérinaire *',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: (v) => v!.isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 12),

            // ── Coûts ─────────────────────────────────────────────────
            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _coutCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Coût prestation (FCFA)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _coutMedCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Coût médicaments (FCFA)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 12),

            // ── Observations ──────────────────────────────────────────
            TextFormField(
              controller: _obsCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Observations (optionnel)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // ── Bouton soumettre ──────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: provider.isSaving ? null : _submit,
                icon: provider.isSaving
                    ? const SizedBox(
                        height: 18, width: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Icon(_soinCollectif
                        ? Icons.group
                        : Icons.medical_services),
                label: Text(
                  _soinCollectif
                      ? 'Enregistrer le soin collectif'
                      : 'Enregistrer le soin',
                  style: const TextStyle(fontSize: 15),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _soinCollectif ? FarmColors.warning : FarmColors.error,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Formulaire pesée
// ─────────────────────────────────────────────────────────────────────────────

class _AddPeseeSheet extends StatefulWidget {
  const _AddPeseeSheet();

  @override
  State<_AddPeseeSheet> createState() => _AddPeseeSheetState();
}

class _AddPeseeSheetState extends State<_AddPeseeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _dateCtrl = TextEditingController();
  final _poidsCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();
  Animal? _selectedAnimal;

  @override
  void initState() {
    super.initState();
    _dateCtrl.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _poidsCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime.now());
    if (d != null) _dateCtrl.text = DateFormat('dd/MM/yyyy').format(d);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedAnimal == null) return;

    final data = PeseeCreate(
      animalId: _selectedAnimal!.id,
      poids: double.parse(_poidsCtrl.text),
      datePesee: _dateCtrl.text.trim(),
      observations:
          _obsCtrl.text.isEmpty ? null : _obsCtrl.text.trim(),
    );

    final ok = await context.read<SanteProvider>().createPesee(data);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? 'Pesée enregistrée' : 'Erreur'),
        backgroundColor: ok ? FarmColors.success : FarmColors.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final animauxProvider = context.watch<AnimauxProvider>();
    final santeProvider = context.watch<SanteProvider>();

    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Nouvelle pesée',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          DropdownButtonFormField<Animal>(
            value: _selectedAnimal,
            hint: const Text('Sélectionner un animal'),
            decoration: const InputDecoration(
                labelText: 'Animal', border: OutlineInputBorder()),
            items: animauxProvider.animauxDisponibles
                .map((a) => DropdownMenuItem(
                      value: a,
                      child: Text(a.displayName),
                    ))
                .toList(),
            onChanged: (a) => setState(() => _selectedAnimal = a),
            validator: (v) => v == null ? 'Requis' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _poidsCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'Poids (kg) *',
                prefixIcon: Icon(Icons.monitor_weight),
                border: OutlineInputBorder()),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Requis';
              if (double.tryParse(v) == null) return 'Nombre invalide';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _dateCtrl,
            readOnly: true,
            onTap: _pickDate,
            decoration: const InputDecoration(
                labelText: 'Date pesée',
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _obsCtrl,
            decoration: const InputDecoration(
                labelText: 'Observations (optionnel)',
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: santeProvider.isSaving ? null : _submit,
              style: ElevatedButton.styleFrom(
                  backgroundColor: FarmColors.brownEarth,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              child: santeProvider.isSaving
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Enregistrer',
                      style: TextStyle(fontSize: 16)),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widgets communs
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyView extends StatelessWidget {
  final String message;
  const _EmptyView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.inbox, size: 64, color: Colors.grey),
        const SizedBox(height: 16),
        Text(message, style: const TextStyle(color: Colors.grey, fontSize: 16)),
      ]),
    );
  }
}
