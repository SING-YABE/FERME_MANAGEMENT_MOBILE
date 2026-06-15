import 'package:flutter/foundation.dart';
import '../../data/models/alimentation_models.dart';
import '../../data/repositories/alimentation_repository.dart';

/// Provider alimentation
///
/// Gère : liste, ingrédients, ration référence, calcul coût, création
class AlimentationProvider with ChangeNotifier {
  final AlimentationRepository _repository;

  AlimentationProvider({AlimentationRepository? repository})
      : _repository = repository ?? AlimentationRepository();

  bool _isLoading = false;
  bool _isLoadingIngredients = false;
  bool _isLoadingRation = false;
  bool _isCalculating = false;
  bool _isSaving = false;

  List<Alimentation> _alimentations = [];
  List<Ingredient> _ingredients = [];
  RationReference? _rationReference;
  CoutRation? _coutRation;

  String? _error;
  String? _saveError;
  String? _saveSuccess;

  // ── Getters ────────────────────────────────────────────────────────────────
  bool get isLoading => _isLoading;
  bool get isLoadingIngredients => _isLoadingIngredients;
  bool get isLoadingRation => _isLoadingRation;
  bool get isCalculating => _isCalculating;
  bool get isSaving => _isSaving;

  List<Alimentation> get alimentations => _alimentations;
  List<Ingredient> get ingredients => _ingredients;
  RationReference? get rationReference => _rationReference;
  CoutRation? get coutRation => _coutRation;

  String? get error => _error;
  String? get saveError => _saveError;
  String? get saveSuccess => _saveSuccess;

  // ── Chargements ────────────────────────────────────────────────────────────

  Future<void> loadAlimentations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _repository.getAlimentations();
    if (result.isSuccess && result.data != null) {
      _alimentations = result.data!;
    } else {
      _error = result.error;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadIngredients() async {
    _isLoadingIngredients = true;
    notifyListeners();

    final result = await _repository.getIngredients();
    if (result.isSuccess && result.data != null) {
      _ingredients = result.data!;
    }

    _isLoadingIngredients = false;
    notifyListeners();
  }

  Future<void> loadRationReference(String stade) async {
    _isLoadingRation = true;
    _rationReference = null; // reset pour afficher le loader
    _error = null;
    notifyListeners();

    final result = await _repository.getRationReference(stade);
    if (result.isSuccess && result.data != null) {
      _rationReference = result.data;
    } else {
      _error = result.error;
    }

    _isLoadingRation = false;
    notifyListeners();
  }

  Future<void> calculerCout(List<IngredientAlimentation> ingredients) async {
    _isCalculating = true;
    _coutRation = null;
    notifyListeners();

    final result = await _repository.calculerCout(ingredients);
    if (result.isSuccess && result.data != null) {
      _coutRation = result.data;
    }

    _isCalculating = false;
    notifyListeners();
  }

  Future<void> loadAll() async {
    await Future.wait([loadAlimentations(), loadIngredients()]);
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<bool> createAlimentation(AlimentationCreate data) async {
    _isSaving = true;
    _saveError = null;
    _saveSuccess = null;
    notifyListeners();

    final result = await _repository.createAlimentation(data);

    _isSaving = false;
    if (result.isSuccess && result.data != null) {
      _alimentations.insert(0, result.data!);
      _saveSuccess = 'Alimentation enregistrée avec succès';
      notifyListeners();
      return true;
    } else {
      _saveError = result.error;
      notifyListeners();
      return false;
    }
  }

  void clearCoutRation() {
    _coutRation = null;
    notifyListeners();
  }
}
