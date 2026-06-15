import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/batiment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../data/models/batiment_models.dart';
import '../../../data/models/auth_models.dart';
import '../../../core/theme/app_theme.dart';

/// Écran de gestion des bâtiments et boxes
/// - Liste tous les bâtiments avec leurs boxes
/// - CRUD bâtiments et boxes selon permissions
class BatimentScreen extends StatefulWidget {
  const BatimentScreen({super.key});

  @override
  State<BatimentScreen> createState() => _BatimentScreenState();
}

class _BatimentScreenState extends State<BatimentScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BatimentProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final canWrite = auth.hasPermission(Permissions.batimentWrite);

    return Scaffold(
      backgroundColor: FarmColors.background,
      appBar: AppBar(
        title: const Text('Bâtiments & Boxes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<BatimentProvider>().loadAll(),
          ),
        ],
      ),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              backgroundColor: FarmColors.brownEarth,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Bâtiment', style: TextStyle(color: Colors.white)),
              onPressed: () => _showBatimentForm(context, null),
            )
          : null,
      body: Consumer<BatimentProvider>(
        builder: (ctx, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 56, color: FarmColors.error),
                  const SizedBox(height: 12),
                  Text(provider.error!, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: provider.loadAll,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          if (provider.batiments.isEmpty) {
            return _buildEmpty(canWrite);
          }

          return RefreshIndicator(
            onRefresh: provider.loadAll,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.batiments.length,
              itemBuilder: (_, i) {
                final batiment = provider.batiments[i];
                final boxes = provider.boxesForBatiment(batiment.id);
                return _BatimentCard(
                  batiment: batiment,
                  boxes: boxes,
                  canWrite: canWrite,
                  onEditBatiment: () => _showBatimentForm(context, batiment),
                  onDeleteBatiment: () => _confirmDeleteBatiment(context, batiment),
                  onAddBox: () => _showBoxForm(context, batiment.id),
                  onDeleteBox: (box) => _confirmDeleteBox(context, box),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmpty(bool canWrite) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.home_work_outlined, size: 72, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Aucun bâtiment enregistré',
              style: TextStyle(color: Colors.grey, fontSize: 16)),
          if (canWrite) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: FarmColors.brownEarth),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Ajouter un bâtiment',
                  style: TextStyle(color: Colors.white)),
              onPressed: () => _showBatimentForm(context, null),
            ),
          ],
        ],
      ),
    );
  }

  // ── Formulaires ──────────────────────────────────────────────────────────

  void _showBatimentForm(BuildContext context, Batiment? batiment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BatimentFormSheet(
        batiment: batiment,
        provider: context.read<BatimentProvider>(),
      ),
    );
  }

  void _showBoxForm(BuildContext context, int batimentId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BoxFormSheet(
        batimentId: batimentId,
        provider: context.read<BatimentProvider>(),
      ),
    );
  }

  void _confirmDeleteBatiment(BuildContext context, Batiment batiment) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer ce bâtiment ?'),
        content: Text(
            'Le bâtiment "${batiment.nom}" et tous ses boxes seront supprimés.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: FarmColors.error),
            onPressed: () async {
              Navigator.pop(context);
              final ok =
                  await context.read<BatimentProvider>().deleteBatiment(batiment.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(ok
                      ? '${batiment.nom} supprimé'
                      : 'Erreur lors de la suppression'),
                  backgroundColor: ok ? FarmColors.success : FarmColors.error,
                ));
              }
            },
            child:
                const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteBox(BuildContext context, Box box) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer ce box ?'),
        content: Text('Le box "${box.code}" sera supprimé.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: FarmColors.error),
            onPressed: () async {
              Navigator.pop(context);
              final ok =
                  await context.read<BatimentProvider>().deleteBox(box.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(ok
                      ? '${box.code} supprimé'
                      : 'Erreur lors de la suppression'),
                  backgroundColor: ok ? FarmColors.success : FarmColors.error,
                ));
              }
            },
            child:
                const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Carte Bâtiment
// ─────────────────────────────────────────────────────────────────────────────

class _BatimentCard extends StatefulWidget {
  final Batiment batiment;
  final List<Box> boxes;
  final bool canWrite;
  final VoidCallback onEditBatiment;
  final VoidCallback onDeleteBatiment;
  final VoidCallback onAddBox;
  final void Function(Box) onDeleteBox;

  const _BatimentCard({
    required this.batiment,
    required this.boxes,
    required this.canWrite,
    required this.onEditBatiment,
    required this.onDeleteBatiment,
    required this.onAddBox,
    required this.onDeleteBox,
  });

  @override
  State<_BatimentCard> createState() => _BatimentCardState();
}

class _BatimentCardState extends State<_BatimentCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final totalCapacite =
        widget.boxes.fold(0, (sum, b) => sum + b.capaciteMax);
    final totalOccupe =
        widget.boxes.fold(0, (sum, b) => sum + b.occupationActuelle);
    final tauxOccupation =
        totalCapacite > 0 ? (totalOccupe / totalCapacite) : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          // En-tête bâtiment
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius:
                BorderRadius.vertical(top: const Radius.circular(16)),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [FarmColors.brownEarth, Color(0xFFA0784D)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: _expanded
                    ? const BorderRadius.vertical(top: Radius.circular(16))
                    : BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.home_work_outlined,
                            color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.batiment.nom,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              widget.batiment.localisation,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      // Actions
                      if (widget.canWrite) ...[
                        IconButton(
                          icon: const Icon(Icons.edit_outlined,
                              color: Colors.white, size: 20),
                          onPressed: widget.onEditBatiment,
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.white70, size: 20),
                          onPressed: widget.onDeleteBatiment,
                        ),
                      ],
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Barre d'occupation
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$totalOccupe / $totalCapacite places occupées',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 11),
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: tauxOccupation.toDouble(),
                                backgroundColor: Colors.white.withOpacity(0.3),
                                color: tauxOccupation > 0.9
                                    ? FarmColors.error
                                    : tauxOccupation > 0.7
                                        ? FarmColors.warning
                                        : Colors.white,
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${(tauxOccupation * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Boxes
          if (_expanded) ...[
            if (widget.boxes.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.inbox_outlined,
                        color: Colors.grey, size: 20),
                    const SizedBox(width: 8),
                    const Text('Aucun box — ',
                        style: TextStyle(color: Colors.grey)),
                    if (widget.canWrite)
                      GestureDetector(
                        onTap: widget.onAddBox,
                        child: const Text(
                          'Ajouter un box',
                          style: TextStyle(
                            color: FarmColors.brownEarth,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              )
            else
              ...widget.boxes.map((box) => _BoxRow(
                    box: box,
                    canWrite: widget.canWrite,
                    onDelete: () => widget.onDeleteBox(box),
                  )),
            // Bouton ajouter box
            if (widget.canWrite)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: FarmColors.brownEarth),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.add, color: FarmColors.brownEarth, size: 18),
                  label: const Text('Ajouter un box',
                      style: TextStyle(color: FarmColors.brownEarth)),
                  onPressed: widget.onAddBox,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ligne Box
// ─────────────────────────────────────────────────────────────────────────────

class _BoxRow extends StatelessWidget {
  final Box box;
  final bool canWrite;
  final VoidCallback onDelete;

  const _BoxRow({
    required this.box,
    required this.canWrite,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final occupation = box.capaciteMax > 0
        ? box.occupationActuelle / box.capaciteMax
        : 0.0;
    final isPlein = box.placesDisponibles == 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isPlein
            ? FarmColors.error.withOpacity(0.05)
            : FarmColors.lightGreen.withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isPlein
              ? FarmColors.error.withOpacity(0.2)
              : FarmColors.lightGreen.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.grid_view_rounded,
              size: 16,
              color: isPlein ? FarmColors.error : FarmColors.primaryGreen),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Box ${box.code}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Text(
                  '${box.occupationActuelle}/${box.capaciteMax} animaux'
                  ' · ${box.placesDisponibles} place(s) libre(s)',
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
          // Mini barre
          SizedBox(
            width: 60,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: occupation.toDouble(),
                minHeight: 5,
                backgroundColor: Colors.grey.shade200,
                color: isPlein ? FarmColors.error : FarmColors.primaryGreen,
              ),
            ),
          ),
          if (canWrite) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: Colors.grey, size: 18),
              onPressed: onDelete,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Formulaire Bâtiment
// ─────────────────────────────────────────────────────────────────────────────

class _BatimentFormSheet extends StatefulWidget {
  final Batiment? batiment;
  final BatimentProvider provider;

  const _BatimentFormSheet({this.batiment, required this.provider});

  @override
  State<_BatimentFormSheet> createState() => _BatimentFormSheetState();
}

class _BatimentFormSheetState extends State<_BatimentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomCtrl;
  late TextEditingController _localisationCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nomCtrl = TextEditingController(text: widget.batiment?.nom ?? '');
    _localisationCtrl =
        TextEditingController(text: widget.batiment?.localisation ?? '');
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _localisationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                widget.batiment == null
                    ? 'Nouveau bâtiment'
                    : 'Modifier le bâtiment',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nomCtrl,
                decoration: InputDecoration(
                  labelText: 'Nom du bâtiment *',
                  prefixIcon: const Icon(Icons.home_work_outlined,
                      color: FarmColors.brownEarth),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Requis' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _localisationCtrl,
                decoration: InputDecoration(
                  labelText: 'Localisation *',
                  prefixIcon: const Icon(Icons.location_on_outlined,
                      color: FarmColors.brownEarth),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Requis' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FarmColors.brownEarth,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _isSaving ? null : _submit,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          widget.batiment == null
                              ? 'Enregistrer'
                              : 'Mettre à jour',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    Batiment? result;
    if (widget.batiment == null) {
      result = await widget.provider.createBatiment(
        _nomCtrl.text.trim(),
        _localisationCtrl.text.trim(),
      );
    } else {
      result = await widget.provider.updateBatiment(
        widget.batiment!.id,
        _nomCtrl.text.trim(),
        _localisationCtrl.text.trim(),
      );
    }

    setState(() => _isSaving = false);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result != null
            ? (widget.batiment == null
                ? 'Bâtiment créé avec succès'
                : 'Bâtiment mis à jour')
            : 'Erreur lors de l\'enregistrement'),
        backgroundColor:
            result != null ? FarmColors.success : FarmColors.error,
      ));
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Formulaire Box
// ─────────────────────────────────────────────────────────────────────────────

class _BoxFormSheet extends StatefulWidget {
  final int batimentId;
  final BatimentProvider provider;

  const _BoxFormSheet({required this.batimentId, required this.provider});

  @override
  State<_BoxFormSheet> createState() => _BoxFormSheetState();
}

class _BoxFormSheetState extends State<_BoxFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _numeroCtrl = TextEditingController();
  final _capaciteCtrl = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _numeroCtrl.dispose();
    _capaciteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'Ajouter un box',
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _numeroCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Numéro du box *',
                  prefixIcon: const Icon(Icons.grid_view_rounded,
                      color: FarmColors.primaryGreen),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Requis';
                  if (int.tryParse(v) == null) return 'Nombre entier requis';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _capaciteCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Capacité maximale *',
                  prefixIcon: const Icon(Icons.people_outline,
                      color: FarmColors.primaryGreen),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Requis';
                  final n = int.tryParse(v);
                  if (n == null || n <= 0) return 'Nombre positif requis';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FarmColors.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _isSaving ? null : _submit,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Ajouter',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final box = await widget.provider.createBox(
      int.parse(_numeroCtrl.text.trim()),
      int.parse(_capaciteCtrl.text.trim()),
      widget.batimentId,
    );

    setState(() => _isSaving = false);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            box != null ? 'Box ajouté avec succès' : 'Erreur lors de l\'ajout'),
        backgroundColor: box != null ? FarmColors.success : FarmColors.error,
      ));
    }
  }
}
