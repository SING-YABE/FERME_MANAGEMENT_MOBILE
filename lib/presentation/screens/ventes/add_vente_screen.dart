import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/ventes_provider.dart';
import '../../../data/models/vente_models.dart';
import '../../../core/theme/app_theme.dart';

/// Écran d'ajout de vente
class AddVenteScreen extends StatefulWidget {
  const AddVenteScreen({super.key});

  @override
  State<AddVenteScreen> createState() => _AddVenteScreenState();
}

class _AddVenteScreenState extends State<AddVenteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clientController = TextEditingController();

  DateTime _dateVente = DateTime.now();
  DateTime _dateEnlevement = DateTime.now().add(const Duration(days: 1));
  DateTime _dateEnlevementMax = DateTime.now().add(const Duration(days: 5));

  final List<AnimalVente> _animaux = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VentesProvider>().loadAll();
    });
  }

  @override
  void dispose() {
    _clientController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(String type) async {
    DateTime initialDate = _dateVente;
    DateTime firstDate = DateTime.now();

    if (type == 'enlevement') {
      initialDate = _dateEnlevement;
      firstDate = _dateVente;
    } else if (type == 'max') {
      initialDate = _dateEnlevementMax;
      firstDate = _dateEnlevement;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2030),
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
      setState(() {
        if (type == 'vente')
          _dateVente = picked;
        else if (type == 'enlevement')
          _dateEnlevement = picked;
        else
          _dateEnlevementMax = picked;
      });
    }
  }

  // ✅ FIX : on passe le provider directement au BottomSheet
  void _ajouterAnimal() {
    final provider = context.read<VentesProvider>();

    if (provider.animauxDisponibles == null) {
      provider.loadAll();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AnimalFormSheet(
        provider: provider,
        codesDejaAjoutes: _animaux.map((a) => a.codeAnimal).toList(),
        // 👈 filtrer déjà ajoutés
        onAdd: (animal) => setState(() => _animaux.add(animal)),
      ),
    );
  }

  // ✅ FIX : même chose pour modifier
  void _modifierAnimal(int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AnimalFormSheet(
        provider: context.read<VentesProvider>(),
        animal: _animaux[index],
        codesDejaAjoutes:
            _animaux // 👈 exclure tous sauf celui qu'on modifie
                .where((a) => a.codeAnimal != _animaux[index].codeAnimal)
                .map((a) => a.codeAnimal)
                .toList(),
        onAdd: (animal) => setState(() => _animaux[index] = animal),
      ),
    );
  }

  void _supprimerAnimal(int index) {
    setState(() => _animaux.removeAt(index));
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      _showError('Veuillez remplir tous les champs');
      return;
    }

    if (_animaux.isEmpty) {
      _showError('Ajoutez au moins un animal');
      return;
    }

    final vente = VenteCreate(
      dateVente: DateFormat('dd/MM/yyyy').format(_dateVente),
      dateEnlevement: DateFormat('dd/MM/yyyy').format(_dateEnlevement),
      dateEnlevementAuPlusTard: DateFormat(
        'dd/MM/yyyy',
      ).format(_dateEnlevementMax),
      client: _clientController.text.trim(),
      animaux: _animaux,
    );

    final provider = context.read<VentesProvider>();
    final success = await provider.createVente(vente);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        _buildSnackBar('Vente enregistrée ! 🎉', FarmColors.success),
      );
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) Navigator.pop(context, true);
    } else {
      _showError(provider.createError ?? 'Erreur');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(_buildSnackBar(msg, FarmColors.error));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FarmColors.lightGrey,
      appBar: AppBar(
        // ← BOUTON RETOUR
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Retour direct vers la page HOME
            context.go('/');
          },
        ),
        title: const Text('🛒 Nouvelle Vente'),
        elevation: 0,
      ),
      body: Consumer<VentesProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.typeVentes == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildInfoCard(),
                  const SizedBox(height: 20),
                  _buildAnimauxSection(),
                  const SizedBox(height: 20),
                  _buildRecap(),
                  const SizedBox(height: 20),
                  _buildSubmitButton(provider),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [FarmColors.success, Color(0xFF3D8B40)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: FarmColors.success.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.shopping_cart,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enregistrez une vente',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Ajoutez un ou plusieurs animaux',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📋 Informations',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _clientController,
            decoration: InputDecoration(
              labelText: '👤 Client',
              hintText: 'Ex: FERME TESLA',
              prefixIcon: const Icon(Icons.business, color: FarmColors.success),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            validator: (v) => v?.trim().isEmpty ?? true ? 'Requis' : null,
          ),
          const SizedBox(height: 20),
          _buildDateField('📅 Date de vente', _dateVente, 'vente'),
          const SizedBox(height: 20),
          _buildDateField(
            '🚚 Date d\'enlèvement',
            _dateEnlevement,
            'enlevement',
          ),
          const SizedBox(height: 20),
          _buildDateField('⏰ Date limite', _dateEnlevementMax, 'max'),
        ],
      ),
    );
  }

  Widget _buildDateField(String label, DateTime date, String type) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () => _selectDate(type),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: FarmColors.success),
                const SizedBox(width: 12),
                Text(
                  DateFormat('dd/MM/yyyy').format(date),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnimauxSection() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '🐷 Animaux (${_animaux.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: _ajouterAnimal,
                icon: const Icon(
                  Icons.add_circle,
                  color: FarmColors.success,
                  size: 32,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_animaux.isEmpty)
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Aucun animal ajouté',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
          else
            ..._animaux.asMap().entries.map(
              (e) => _buildAnimalItem(e.value, e.key),
            ),
        ],
      ),
    );
  }

  Widget _buildAnimalItem(AnimalVente animal, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: FarmColors.success.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: FarmColors.success.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: FarmColors.success.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: FarmColors.success,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  animal.codeAnimal,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${animal.poidsVente} kg × ${animal.prixUnitaire} F = ${NumberFormat('#,###').format(animal.montantTotal)} F',
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _modifierAnimal(index),
            icon: const Icon(Icons.edit, color: FarmColors.skyBlue),
          ),
          IconButton(
            onPressed: () => _supprimerAnimal(index),
            icon: const Icon(Icons.delete, color: FarmColors.error),
          ),
        ],
      ),
    );
  }

  Widget _buildRecap() {
    final total = _animaux.fold<double>(0, (s, a) => s + a.montantTotal);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            FarmColors.primaryGreen.withOpacity(0.1),
            FarmColors.success.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: FarmColors.success.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Nombre d\'animaux', style: TextStyle(fontSize: 15)),
              Text(
                '${_animaux.length}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Montant total',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '${NumberFormat('#,###').format(total)} FCFA',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: FarmColors.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(VentesProvider provider) {
    return ElevatedButton(
      onPressed: provider.isCreating ? null : _handleSubmit,
      style: ElevatedButton.styleFrom(
        backgroundColor: FarmColors.success,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: provider.isCreating
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 22),
                SizedBox(width: 12),
                Text(
                  'Enregistrer la vente',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ],
            ),
    );
  }

  SnackBar _buildSnackBar(String msg, Color color) {
    return SnackBar(
      content: Row(
        children: [
          Icon(
            color == FarmColors.success
                ? Icons.check_circle
                : Icons.error_outline,
            color: Colors.white,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(msg)),
        ],
      ),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    );
  }
}

// ========== BOTTOM SHEET POUR AJOUTER/MODIFIER UN ANIMAL ==========

class _AnimalFormSheet extends StatefulWidget {
  final AnimalVente? animal;
  final Function(AnimalVente) onAdd;
  final VentesProvider provider;
  final List<String> codesDejaAjoutes; // 👈 ajouté

  const _AnimalFormSheet({
    this.animal,
    required this.onAdd,
    required this.provider,
    this.codesDejaAjoutes = const [], // 👈 ajouté
  });

  @override
  State<_AnimalFormSheet> createState() => _AnimalFormSheetState();
}

class _AnimalFormSheetState extends State<_AnimalFormSheet> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedCode;
  int? _selectedTypeVenteId;
  final _poidsController = TextEditingController();
  final _prixController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.animal != null) {
      _selectedCode = widget.animal!.codeAnimal;
      _selectedTypeVenteId = widget.animal!.typeVenteId;
      _poidsController.text = widget.animal!.poidsVente.toString();
      _prixController.text = widget.animal!.prixUnitaire.toString();
    }
  }

  @override
  void dispose() {
    _poidsController.dispose();
    _prixController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate() &&
        _selectedCode != null &&
        _selectedTypeVenteId != null) {
      widget.onAdd(
        AnimalVente(
          codeAnimal: _selectedCode!,
          typeVenteId: _selectedTypeVenteId!,
          poidsVente: double.parse(_poidsController.text),
          prixUnitaire: double.parse(_prixController.text),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    // 👈 On utilise directement widget.provider au lieu de Consumer
    final provider = widget.provider;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.animal == null ? 'Ajouter un animal' : 'Modifier',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 👈 Dropdown Animal — plus de Consumer, données déjà chargées
            if (provider.animauxDisponibles != null)
              DropdownButtonFormField<String>(
                value: _selectedCode,
                decoration: const InputDecoration(
                  labelText: '🐷 Animal',
                  border: OutlineInputBorder(),
                ),
                items: provider.animauxDisponibles!
                    .where(
                      (a) => !widget.codesDejaAjoutes.contains(a.codeAnimal),
                    ) // 👈 filtrer déjà ajoutés
                    .map(
                      (a) => DropdownMenuItem(
                        value: a.codeAnimal,
                        child: Text(a.displayName),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    _selectedCode = v;
                    if (v != null) {
                      final animal = provider.animauxDisponibles!.firstWhere(
                        (a) => a.codeAnimal == v,
                      );
                      _poidsController.text = animal.poidsInitial.toString();
                    }
                  });
                },
                validator: (v) => v == null ? 'Requis' : null,
              )
            else
              const Text('Aucun animal disponible'),

            const SizedBox(height: 16),

            // 👈 Dropdown Type de vente — même logique
            if (provider.typeVentes != null)
              DropdownButtonFormField<int>(
                value: _selectedTypeVenteId,
                decoration: const InputDecoration(
                  labelText: '🏷️ Type de vente',
                  border: OutlineInputBorder(),
                ),
                items: provider.typeVentes!
                    .map(
                      (t) => DropdownMenuItem(value: t.id, child: Text(t.nom)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _selectedTypeVenteId = v),
                validator: (v) => v == null ? 'Requis' : null,
              )
            else
              const Text('Aucun type de vente disponible'),

            const SizedBox(height: 16),
            TextFormField(
              controller: _poidsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '⚖️ Poids (kg)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v?.isEmpty ?? true) return 'Requis';
                if (double.tryParse(v!) == null) return 'Invalide';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _prixController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '💵 Prix unitaire (FCFA/kg)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v?.isEmpty ?? true) return 'Requis';
                if (double.tryParse(v!) == null) return 'Invalide';
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: FarmColors.success,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text(
                'Confirmer',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
