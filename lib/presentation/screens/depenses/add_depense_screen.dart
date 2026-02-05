import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/depenses_provider.dart';
import '../../../data/models/depense_models.dart';
import '../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

/// Écran d'ajout de dépense
///
/// Design premium inspiré du formulaire web
class AddDepenseScreen extends StatefulWidget {
  const AddDepenseScreen({super.key});

  @override
  State<AddDepenseScreen> createState() => _AddDepenseScreenState();
}

class _AddDepenseScreenState extends State<AddDepenseScreen> {
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs
  final _descriptionController = TextEditingController();
  final _montantController = TextEditingController();
  final _observationsController = TextEditingController();

  // Valeurs du formulaire
  DateTime _selectedDate = DateTime.now();
  int? _selectedTypeDepenseId;
  String? _selectedModePaiement;

  // Suggestions de montants
  final List<int> _montantPresets = [2000, 5000, 6000, 10000, 25000, 50000];

  @override
  void initState() {
    super.initState();
    // Charge les types de dépenses
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DepensesProvider>().loadTypeDepenses();
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _montantController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: FarmColors.primaryGreen,
              onPrimary: FarmColors.white,
              surface: FarmColors.white,
              onSurface: FarmColors.darkGrey,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _applyMontant(int montant) {
    _montantController.text = montant.toString();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        _buildErrorSnackBar('Veuillez remplir tous les champs obligatoires'),
      );
      return;
    }

    if (_selectedTypeDepenseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        _buildErrorSnackBar('Veuillez sélectionner un type de dépense'),
      );
      return;
    }

    if (_selectedModePaiement == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        _buildErrorSnackBar('Veuillez sélectionner un mode de paiement'),
      );
      return;
    }

    // Créer l'objet dépense
    final depense = DepenseCreate(
      date: DateFormat('yyyy-MM-dd').format(_selectedDate),
      typeDepenseId: _selectedTypeDepenseId!,
      description: _descriptionController.text.trim(),
      montant: double.parse(_montantController.text),
      modePaiement: _selectedModePaiement!,
      observations: _observationsController.text.trim().isEmpty
          ? null
          : _observationsController.text.trim(),
    );

    // Soumettre
    final provider = context.read<DepensesProvider>();
    final success = await provider.createDepense(depense);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
            _buildSuccessSnackBar('Dépense enregistrée avec succès ! '),
          )
          .closed
          .then((_) {
            if (context.mounted) {
              context.goNamed('home');
            }
          });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        _buildErrorSnackBar(
          provider.createError ?? 'Erreur lors de l\'enregistrement',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FarmColors.lightGrey,
      appBar: AppBar(
        // ← BOUTON RETOUR (flèche haut gauche)
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Retour direct vers la page HOME
            context.go('/');
          },
        ),
        title: const Text('💰 Nouvelle Dépense'),
        elevation: 0,
      ),
      body: Consumer<DepensesProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingTypes) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  FarmColors.primaryGreen,
                ),
              ),
            );
          }

          if (provider.typesError != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: FarmColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.typesError!,
                    style: const TextStyle(color: FarmColors.error),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => provider.loadTypeDepenses(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeaderCard(),
                    const SizedBox(height: 24),
                    _buildFormCard(provider),
                    const SizedBox(height: 24),
                    _buildSubmitButton(provider),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Carte d'en-tête
  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [FarmColors.warning.withOpacity(0.8), FarmColors.warning],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: FarmColors.warning.withOpacity(0.3),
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
              color: FarmColors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              color: FarmColors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enregistrez rapidement',
                  style: TextStyle(
                    color: FarmColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'une dépense de votre ferme',
                  style: TextStyle(color: FarmColors.white, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Carte du formulaire
  Widget _buildFormCard(DepensesProvider provider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: FarmColors.white,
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
          _buildDateField(),
          const SizedBox(height: 20),
          _buildTypeDepenseField(provider),
          const SizedBox(height: 20),
          _buildMontantField(),
          const SizedBox(height: 16),
          _buildMontantPresets(),
          const SizedBox(height: 20),
          _buildDescriptionField(),
          const SizedBox(height: 20),
          _buildModePaiementField(),
          const SizedBox(height: 20),
          _buildObservationsField(),
        ],
      ),
    );
  }

  /// Champ date
  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Date de la dépense',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: FarmColors.darkGrey,
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: _selectDate,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: FarmColors.grey.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: FarmColors.primaryGreen,
                ),
                const SizedBox(width: 12),
                Text(
                  DateFormat('dd/MM/yyyy').format(_selectedDate),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.arrow_drop_down, color: FarmColors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Champ type de dépense
  Widget _buildTypeDepenseField(DepensesProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Type de dépense',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: FarmColors.darkGrey,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          value: _selectedTypeDepenseId,
          decoration: InputDecoration(
            prefixIcon: const Icon(
              Icons.category,
              color: FarmColors.primaryGreen,
            ),
            hintText: 'Choisir un type',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: FarmColors.grey.withOpacity(0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: FarmColors.grey.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: FarmColors.primaryGreen,
                width: 2,
              ),
            ),
            filled: true,
            fillColor: FarmColors.white,
          ),
          items: provider.typeDepenses?.map((type) {
            return DropdownMenuItem<int>(value: type.id, child: Text(type.nom));
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedTypeDepenseId = value;
            });
          },
          validator: (value) {
            if (value == null) {
              return 'Veuillez sélectionner un type';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Champ montant
  Widget _buildMontantField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Montant (FCFA)',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: FarmColors.darkGrey,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _montantController,
          keyboardType: TextInputType.number,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.payments, color: FarmColors.success),
            hintText: '0',
            suffixText: 'F',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: FarmColors.grey.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: FarmColors.success, width: 2),
            ),
            filled: true,
            fillColor: FarmColors.success.withOpacity(0.05),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer le montant';
            }
            final montant = double.tryParse(value);
            if (montant == null || montant <= 0) {
              return 'Montant invalide';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Suggestions de montants
  Widget _buildMontantPresets() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _montantPresets.map((montant) {
        return OutlinedButton(
          onPressed: () => _applyMontant(montant),
          style: OutlinedButton.styleFrom(
            foregroundColor: FarmColors.success,
            side: const BorderSide(color: FarmColors.success),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          child: Text(
            '${NumberFormat('#,###').format(montant)} F',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        );
      }).toList(),
    );
  }

  /// Champ description
  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Description',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: FarmColors.darkGrey,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            prefixIcon: const Icon(
              Icons.description,
              color: FarmColors.primaryGreen,
            ),
            hintText: 'Ex: Achat de sable pour construction',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: FarmColors.grey.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: FarmColors.primaryGreen,
                width: 2,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Veuillez entrer une description';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Champ mode de paiement
  Widget _buildModePaiementField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mode de paiement',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: FarmColors.darkGrey,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _selectedModePaiement,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.payment, color: FarmColors.skyBlue),
            hintText: 'Choisir un mode',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: FarmColors.grey.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: FarmColors.skyBlue, width: 2),
            ),
            filled: true,
            fillColor: FarmColors.white,
          ),
          items: ModesPaiement.all.map((mode) {
            return DropdownMenuItem<String>(value: mode, child: Text(mode));
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedModePaiement = value;
            });
          },
          validator: (value) {
            if (value == null) {
              return 'Veuillez sélectionner un mode de paiement';
            }
            return null;
          },
        ),
      ],
    );
  }

  /// Champ observations
  Widget _buildObservationsField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Observations',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: FarmColors.grey,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '(optionnel)',
              style: TextStyle(
                fontSize: 13,
                color: FarmColors.grey.withOpacity(0.7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _observationsController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Ajoutez des notes si nécessaire...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: FarmColors.grey.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: FarmColors.grey, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  /// Bouton de soumission
  Widget _buildSubmitButton(DepensesProvider provider) {
    return ElevatedButton(
      onPressed: provider.isCreating ? null : _handleSubmit,
      style: ElevatedButton.styleFrom(
        backgroundColor: FarmColors.success,
        padding: const EdgeInsets.symmetric(vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: provider.isCreating ? 0 : 4,
      ),
      child: provider.isCreating
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(FarmColors.white),
              ),
            )
          : const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 22),
                SizedBox(width: 12),
                Text(
                  'Enregistrer',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
    );
  }

  /// SnackBar de succès
  SnackBar _buildSuccessSnackBar(String message) {
    return SnackBar(
      content: Row(
        children: [
          const Icon(Icons.check_circle, color: FarmColors.white),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: FarmColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    );
  }

  /// SnackBar d'erreur
  SnackBar _buildErrorSnackBar(String message) {
    return SnackBar(
      content: Row(
        children: [
          const Icon(Icons.error_outline, color: FarmColors.white),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
      backgroundColor: FarmColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    );
  }
}
