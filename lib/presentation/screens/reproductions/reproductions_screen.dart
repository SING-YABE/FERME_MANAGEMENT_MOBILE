import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/reproductions_provider.dart';
import '../../providers/animaux_provider.dart';
import '../../../data/models/reproduction_models.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Écran principal Reproductions
// ─────────────────────────────────────────────────────────────────────────────

class ReproductionsScreen extends StatefulWidget {
  const ReproductionsScreen({super.key});

  @override
  State<ReproductionsScreen> createState() => _ReproductionsScreenState();
}

class _ReproductionsScreenState extends State<ReproductionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReproductionsProvider>().loadAll();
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
        title: const Text('Reproductions'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Liste', icon: Icon(Icons.list)),
            Tab(text: 'Alertes', icon: Icon(Icons.notifications_active)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: const [
          _ReproductionsListTab(),
          _AlertesTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle saillie'),
        backgroundColor: FarmColors.primaryGreen,
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _AddReproductionSheet(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Onglet liste
// ─────────────────────────────────────────────────────────────────────────────

class _ReproductionsListTab extends StatelessWidget {
  const _ReproductionsListTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<ReproductionsProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.error != null) {
          return _ErrorView(message: provider.error!,
              onRetry: () => provider.loadReproductions());
        }
        if (provider.reproductions.isEmpty) {
          return const _EmptyView(message: 'Aucune reproduction enregistrée');
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadAll(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.reproductions.length,
            itemBuilder: (_, i) =>
                _ReproductionCard(reproduction: provider.reproductions[i]),
          ),
        );
      },
    );
  }
}

class _ReproductionCard extends StatelessWidget {
  final Reproduction reproduction;
  const _ReproductionCard({required this.reproduction});

  @override
  Widget build(BuildContext context) {
    final estTerminee = reproduction.dateMiseBasReelle != null;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(
                '${reproduction.truie.codeAnimal} × ${reproduction.verrat.codeAnimal}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            _StatusBadge(termine: estTerminee),
          ]),
          const SizedBox(height: 8),
          _InfoRow(
              icon: Icons.calendar_today,
              label: 'Saillie',
              value: reproduction.dateSaillie),
          _InfoRow(
              icon: Icons.pregnant_woman,
              label: 'Mise-bas prévue',
              value: reproduction.dateMiseBasPrevue),
          if (estTerminee) ...[
            _InfoRow(
                icon: Icons.check_circle,
                label: 'Mise-bas réelle',
                value: reproduction.dateMiseBasReelle!),
            Row(children: [
              _Chip(
                  label: '${reproduction.nbNesVivants ?? 0} vivants',
                  color: FarmColors.success),
              const SizedBox(width: 8),
              _Chip(
                  label: '${reproduction.nbSevres ?? 0} sevrés',
                  color: FarmColors.skyBlue),
            ]),
          ],
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Onglet alertes
// ─────────────────────────────────────────────────────────────────────────────

class _AlertesTab extends StatelessWidget {
  const _AlertesTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<ReproductionsProvider>(
      builder: (_, provider, __) {
        if (provider.isLoadingAlertes) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.alertes.isEmpty) {
          return const _EmptyView(
              message: 'Aucune alerte de mise-bas imminente');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.alertes.length,
          itemBuilder: (_, i) => _AlerteCard(alerte: provider.alertes[i]),
        );
      },
    );
  }
}

class _AlerteCard extends StatelessWidget {
  final AlerteMiseBas alerte;
  const _AlerteCard({required this.alerte});

  @override
  Widget build(BuildContext context) {
    final color = alerte.estImminente
        ? FarmColors.error
        : alerte.estCetteSemaine
            ? FarmColors.warning
            : FarmColors.primaryGreen;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: color.withOpacity(0.5))),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(Icons.notifications_active, color: color),
        ),
        title: Text(alerte.truieCode,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Mise-bas prévue : ${alerte.dateMiseBasPrevue}'),
        trailing: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12)),
          child: Text(
            '${alerte.joursRestants} j',
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Formulaire ajout saillie (bottom sheet)
// ─────────────────────────────────────────────────────────────────────────────

class _AddReproductionSheet extends StatefulWidget {
  const _AddReproductionSheet();

  @override
  State<_AddReproductionSheet> createState() =>
      _AddReproductionSheetState();
}

class _AddReproductionSheetState extends State<_AddReproductionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _truieCtrl = TextEditingController();
  final _verratCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _dateCtrl.text =
        DateFormat('dd/MM/yyyy').format(DateTime.now());
    // Charger les animaux disponibles si pas encore chargé
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnimauxProvider>().loadAnimaux();
    });
  }

  @override
  void dispose() {
    _truieCtrl.dispose();
    _verratCtrl.dispose();
    _dateCtrl.dispose();
    _obsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      _dateCtrl.text = DateFormat('dd/MM/yyyy').format(date);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = ReproductionCreate(
      truieCode: _truieCtrl.text.trim(),
      verratCode: _verratCtrl.text.trim(),
      dateSaillie: _dateCtrl.text.trim(),
      observations:
          _obsCtrl.text.isEmpty ? null : _obsCtrl.text.trim(),
    );

    final success =
        await context.read<ReproductionsProvider>().createReproduction(data);

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saillie enregistrée'),
            backgroundColor: FarmColors.success,
          ),
        );
      } else {
        final error =
            context.read<ReproductionsProvider>().saveError;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error ?? 'Erreur'),
            backgroundColor: FarmColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReproductionsProvider>();
    final animauxProvider = context.watch<AnimauxProvider>();
    final truies = animauxProvider.animaux
        .where((a) =>
            a.typeAnimalNom.toLowerCase().contains('truie') && !a.vendu)
        .toList();
    final verrats = animauxProvider.animaux
        .where((a) =>
            a.typeAnimalNom.toLowerCase().contains('verrat') && !a.vendu)
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Nouvelle saillie',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),

          // Sélection truie
          _AnimalDropdown(
            label: 'Truie',
            animaux: truies,
            controller: _truieCtrl,
            validator: (v) =>
                v == null || v.isEmpty ? 'Sélectionnez une truie' : null,
          ),
          const SizedBox(height: 12),

          // Sélection verrat
          _AnimalDropdown(
            label: 'Verrat',
            animaux: verrats,
            controller: _verratCtrl,
            validator: (v) =>
                v == null || v.isEmpty ? 'Sélectionnez un verrat' : null,
          ),
          const SizedBox(height: 12),

          // Date saillie
          TextFormField(
            controller: _dateCtrl,
            readOnly: true,
            onTap: _pickDate,
            decoration: const InputDecoration(
              labelText: 'Date de saillie',
              prefixIcon: Icon(Icons.calendar_today),
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                v == null || v.isEmpty ? 'Date requise' : null,
          ),
          const SizedBox(height: 12),

          TextFormField(
            controller: _obsCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Observations (optionnel)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: provider.isSaving ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: FarmColors.primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: provider.isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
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
// Widgets utilitaires
// ─────────────────────────────────────────────────────────────────────────────

class _AnimalDropdown extends StatelessWidget {
  final String label;
  final List<dynamic> animaux;
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const _AnimalDropdown({
    required this.label,
    required this.animaux,
    required this.controller,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: controller.text.isEmpty ? null : controller.text,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: animaux
          .map((a) => DropdownMenuItem(
                value: a.codeAnimal as String,
                child: Text(a.displayName as String),
              ))
          .toList(),
      onChanged: (v) => controller.text = v ?? '',
      validator: validator,
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool termine;
  const _StatusBadge({required this.termine});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (termine ? FarmColors.success : FarmColors.warning)
            .withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        termine ? 'Terminée' : 'En cours',
        style: TextStyle(
          color: termine ? FarmColors.success : FarmColors.warning,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        Icon(icon, size: 14, color: FarmColors.darkGrey),
        const SizedBox(width: 6),
        Text('$label : ',
            style: TextStyle(
                color: FarmColors.darkGrey, fontSize: 13)),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 13)),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8)),
      child: Text(label,
          style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600)),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final String message;
  const _EmptyView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.inbox, size: 64, color: Colors.grey),
        const SizedBox(height: 16),
        Text(message,
            style: const TextStyle(color: Colors.grey, fontSize: 16)),
      ]),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.error_outline, size: 64, color: FarmColors.error),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: onRetry, child: const Text('Réessayer')),
      ]),
    );
  }
}
