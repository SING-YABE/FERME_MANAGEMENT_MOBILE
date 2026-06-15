import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/animaux_provider.dart';
import '../../providers/auth_provider.dart';
import '../../../data/models/animal_models.dart';
import '../../../data/models/auth_models.dart';
import '../../../core/theme/app_theme.dart';

/// Écran de gestion des animaux
/// - Liste tous les animaux actifs (non vendus)
/// - Ajouter / modifier / archiver un animal selon permissions
class AnimauxScreen extends StatefulWidget {
  const AnimauxScreen({super.key});

  @override
  State<AnimauxScreen> createState() => _AnimauxScreenState();
}

class _AnimauxScreenState extends State<AnimauxScreen> {
  String _searchQuery = '';
  String? _filterType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnimauxProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final canWrite = auth.hasPermission(Permissions.animalWrite);

    return Scaffold(
      backgroundColor: FarmColors.background,
      appBar: AppBar(
        title: const Text('Animaux'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<AnimauxProvider>().loadAll(),
          ),
        ],
      ),
      floatingActionButton: canWrite
          ? FloatingActionButton.extended(
              backgroundColor: FarmColors.primaryGreen,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Ajouter', style: TextStyle(color: Colors.white)),
              onPressed: () => _showAnimalForm(context, null),
            )
          : null,
      body: Consumer<AnimauxProvider>(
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
                    onPressed: () => provider.loadAll(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          // Filtrage
          final animaux = provider.animauxDisponibles.where((a) {
            final matchSearch = _searchQuery.isEmpty ||
                a.codeAnimal.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                a.typeAnimalNom.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                a.batimentNom.toLowerCase().contains(_searchQuery.toLowerCase());
            final matchType = _filterType == null || a.typeAnimalNom == _filterType;
            return matchSearch && matchType;
          }).toList();

          return Column(
            children: [
              _buildHeader(context, provider),
              _buildSearchBar(),
              _buildTypeFilter(provider),
              Expanded(
                child: animaux.isEmpty
                    ? _buildEmpty()
                    : RefreshIndicator(
                        onRefresh: () => provider.loadAll(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: animaux.length,
                          itemBuilder: (_, i) => _AnimalCard(
                            animal: animaux[i],
                            canWrite: canWrite,
                            canDelete: auth.hasPermission(Permissions.animalDelete),
                            onEdit: () => _showAnimalForm(context, animaux[i]),
                            onDelete: () => _confirmDelete(context, animaux[i]),
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AnimauxProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [FarmColors.primaryGreen, FarmColors.darkGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.pets, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Troupeau actif',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                '${provider.totalAnimaux} animaux',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          // Mini stats par type
          if (provider.countByType.isNotEmpty)
            Wrap(
              spacing: 8,
              children: provider.countByType.take(3).map((c) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${c.typeAnimal} : ${c.count}',
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              )).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Rechercher (code, type, bâtiment…)',
          prefixIcon: const Icon(Icons.search, color: FarmColors.primaryGreen),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (v) => setState(() => _searchQuery = v),
      ),
    );
  }

  Widget _buildTypeFilter(AnimauxProvider provider) {
    if (provider.typeAnimaux.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: [
          _FilterChip(
            label: 'Tous',
            selected: _filterType == null,
            onTap: () => setState(() => _filterType = null),
          ),
          ...provider.typeAnimaux.map((t) => _FilterChip(
            label: t.nom,
            selected: _filterType == t.nom,
            onTap: () => setState(() => _filterType = t.nom),
          )),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.pets, size: 72, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Aucun animal trouvé',
              style: TextStyle(color: Colors.grey, fontSize: 16)),
          if (_searchQuery.isNotEmpty || _filterType != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => setState(() {
                _searchQuery = '';
                _filterType = null;
              }),
              child: const Text('Effacer les filtres'),
            ),
          ],
        ],
      ),
    );
  }

  // ── Formulaire ajout / modification ──────────────────────────────────────

  void _showAnimalForm(BuildContext context, Animal? animal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AnimalFormSheet(
        animal: animal,
        provider: context.read<AnimauxProvider>(),
        onSaved: () => context.read<AnimauxProvider>().loadAll(),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Animal animal) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Archiver cet animal ?'),
        content: Text(
          'L\'animal ${animal.codeAnimal} (${animal.typeAnimalNom}) sera marqué comme vendu/sorti.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: FarmColors.error),
            onPressed: () async {
              Navigator.pop(context);
              final provider = context.read<AnimauxProvider>();
              // Marque comme vendu (PUT avec vendu=true) ou suppression selon les droits
              final result = await provider.deleteAnimal(animal.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(result ? '${animal.codeAnimal} supprimé' : 'Erreur de suppression'),
                  backgroundColor: result ? FarmColors.success : FarmColors.error,
                ));
              }
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Carte animal
// ─────────────────────────────────────────────────────────────────────────────

class _AnimalCard extends StatelessWidget {
  final Animal animal;
  final bool canWrite;
  final bool canDelete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AnimalCard({
    required this.animal,
    required this.canWrite,
    required this.canDelete,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Avatar type
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [FarmColors.lightGreen, FarmColors.primaryGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.pets, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 14),
            // Infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        animal.codeAnimal,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _TypeBadge(label: animal.typeAnimalNom),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.home_outlined, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        '${animal.batimentNom} · Box ${animal.boxCode}',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _InfoPill(
                        icon: Icons.monitor_weight_outlined,
                        label: '${animal.poidsInitial} kg',
                        color: FarmColors.brownEarth,
                      ),
                      const SizedBox(width: 8),
                      _InfoPill(
                        icon: Icons.health_and_safety_outlined,
                        label: animal.etatSanteLibelle,
                        color: _santeColor(animal.etatSanteLibelle),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Actions
            if (canWrite || canDelete)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (canWrite)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: FarmColors.primaryGreen),
                      onPressed: onEdit,
                      tooltip: 'Modifier',
                    ),
                  if (canDelete)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: FarmColors.error),
                      onPressed: onDelete,
                      tooltip: 'Supprimer',
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Color _santeColor(String libelle) {
    final l = libelle.toLowerCase();
    if (l.contains('bonne') || l.contains('sain')) return FarmColors.success;
    if (l.contains('malade') || l.contains('critique')) return FarmColors.error;
    return FarmColors.warning;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Formulaire (BottomSheet)
// ─────────────────────────────────────────────────────────────────────────────

class _AnimalFormSheet extends StatefulWidget {
  final Animal? animal;
  final AnimauxProvider provider;
  final VoidCallback onSaved;

  const _AnimalFormSheet({
    this.animal,
    required this.provider,
    required this.onSaved,
  });

  @override
  State<_AnimalFormSheet> createState() => _AnimalFormSheetState();
}

class _AnimalFormSheetState extends State<_AnimalFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _poidsCtrl;
  late TextEditingController _obsCtrl;
  late TextEditingController _dateEntreeCtrl;

  int? _selectedTypeId;
  int? _selectedBoxId;
  int? _selectedEtatId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final a = widget.animal;
    _poidsCtrl = TextEditingController(text: a != null ? '${a.poidsInitial}' : '');
    _obsCtrl   = TextEditingController(text: a?.observations ?? '');
    _dateEntreeCtrl = TextEditingController(text: a?.dateEntree ?? _todayStr());
    _selectedTypeId  = a?.typeAnimalId;
    _selectedBoxId   = a?.boxId;
    _selectedEtatId  = a?.etatSanteId;
    // Charger les données de référence
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await widget.provider.loadTypeAnimaux();
      await widget.provider.loadBoxes();
      await widget.provider.loadEtatsSante();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _poidsCtrl.dispose();
    _obsCtrl.dispose();
    _dateEntreeCtrl.dispose();
    super.dispose();
  }

  String _todayStr() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Titre
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                widget.animal == null ? 'Ajouter un animal' : 'Modifier l\'animal',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Type d'animal
                    _buildDropdownField(
                      label: 'Type d\'animal *',
                      icon: Icons.category_outlined,
                      value: _selectedTypeId,
                      items: widget.provider.typeAnimaux
                          .map((t) => DropdownMenuItem(
                                value: t.id,
                                child: Text(t.nom),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedTypeId = v),
                      validator: (v) => v == null ? 'Sélectionner un type' : null,
                    ),
                    const SizedBox(height: 16),

                    // Date d'entrée
                    _buildTextField(
                      controller: _dateEntreeCtrl,
                      label: 'Date d\'entrée (jj/mm/aaaa) *',
                      icon: Icons.calendar_today_outlined,
                      keyboardType: TextInputType.datetime,
                      validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
                    ),
                    const SizedBox(height: 16),

                    // Poids initial
                    _buildTextField(
                      controller: _poidsCtrl,
                      label: 'Poids initial (kg) *',
                      icon: Icons.monitor_weight_outlined,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Requis';
                        if (double.tryParse(v) == null) return 'Nombre invalide';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // État de santé
                    _buildDropdownField(
                      label: 'État de santé *',
                      icon: Icons.health_and_safety_outlined,
                      value: _selectedEtatId,
                      items: widget.provider.etatsSante
                          .map((e) => DropdownMenuItem(
                                value: (e['id'] as num?)?.toInt(),
                                child: Text(e['description'] as String? ?? ''),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedEtatId = v),
                      validator: (v) => v == null ? 'Sélectionner un état' : null,
                    ),
                    const SizedBox(height: 16),

                    // Box
                    _buildDropdownField(
                      label: 'Box *',
                      icon: Icons.home_outlined,
                      value: _selectedBoxId,
                      items: widget.provider.boxes
                          .map((b) => DropdownMenuItem(
                                value: (b['id'] as num?)?.toInt(),
                                child: Text(
                                  '${b['batimentNom']} – Box ${b['numero']} (${b['occupationActuelle']}/${b['capaciteMax']})',
                                ),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedBoxId = v),
                      validator: (v) => v == null ? 'Sélectionner un box' : null,
                    ),
                    const SizedBox(height: 16),

                    // Observations
                    _buildTextField(
                      controller: _obsCtrl,
                      label: 'Observations (optionnel)',
                      icon: Icons.notes_outlined,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),

                    // Bouton sauvegarder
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
                            : Text(
                                widget.animal == null ? 'Enregistrer' : 'Mettre à jour',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final data = {
      'typeAnimalId': _selectedTypeId,
      'dateEntree': _dateEntreeCtrl.text.trim(),
      'poidsInitial': double.parse(_poidsCtrl.text.trim()),
      'etatSanteId': _selectedEtatId,
      'boxId': _selectedBoxId,
      if (_obsCtrl.text.trim().isNotEmpty) 'observations': _obsCtrl.text.trim(),
    };

    bool success;
    if (widget.animal == null) {
      final result = await widget.provider.createAnimal(AnimalCreate(
        typeAnimalId: _selectedTypeId!,
        dateEntree: _dateEntreeCtrl.text.trim(),
        poidsInitial: double.parse(_poidsCtrl.text.trim()),
        etatSanteId: _selectedEtatId!,
        boxId: _selectedBoxId!,
        observations: _obsCtrl.text.trim().isEmpty ? null : _obsCtrl.text.trim(),
      ));
      success = result != null;
    } else {
      final result = await widget.provider.updateAnimal(widget.animal!.id, data);
      success = result != null;
    }

    setState(() => _isSaving = false);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(success
            ? (widget.animal == null ? 'Animal ajouté avec succès' : 'Animal mis à jour')
            : 'Erreur lors de l\'enregistrement'),
        backgroundColor: success ? FarmColors.success : FarmColors.error,
      ));
      if (success) widget.onSaved();
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: FarmColors.primaryGreen),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FarmColors.primaryGreen, width: 2),
        ),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required IconData icon,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
    String? Function(T?)? validator,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      validator: validator,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: FarmColors.primaryGreen),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: FarmColors.primaryGreen, width: 2),
        ),
      ),
    );
  }
}

// ── Petits widgets ─────────────────────────────────────────────────────────

class _TypeBadge extends StatelessWidget {
  final String label;
  const _TypeBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: FarmColors.lightGreen.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: FarmColors.lightGreen.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: FarmColors.darkGreen,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoPill({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 3),
        Text(label, style: TextStyle(fontSize: 11, color: color)),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? FarmColors.primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? FarmColors.primaryGreen : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.grey[700],
            fontSize: 12,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
