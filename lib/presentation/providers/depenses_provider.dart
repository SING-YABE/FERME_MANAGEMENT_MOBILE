import 'package:flutter/foundation.dart';
import '../../data/models/depense_models.dart';
import '../../data/repositories/depenses_repository.dart';

/// Provider des dépenses
class DepensesProvider with ChangeNotifier {
  final DepensesRepository _repository;

  // États de chargement
  bool _isLoadingTypes = false;
  bool _isCreating = false;

  // Données
  List<TypeDepense>? _typeDepenses;
  Depense? _lastCreatedDepense;

  // Messages d'erreur
  String? _typesError;
  String? _createError;
  String? _successMessage;

  DepensesProvider({DepensesRepository? repository})
      : _repository = repository ?? DepensesRepository();

  // Getters
  bool get isLoadingTypes => _isLoadingTypes;
  bool get isCreating => _isCreating;
  bool get isLoading => _isLoadingTypes || _isCreating;

  List<TypeDepense>? get typeDepenses => _typeDepenses;
  Depense? get lastCreatedDepense => _lastCreatedDepense;

  String? get typesError => _typesError;
  String? get createError => _createError;
  String? get successMessage => _successMessage;

  /// Charge les types de dépenses
  Future<void> loadTypeDepenses() async {
    _isLoadingTypes = true;
    _typesError = null;
    notifyListeners();

    final result = await _repository.getTypeDepenses();

    if (result.isSuccess && result.data != null) {
      _typeDepenses = result.data;
      _typesError = null;
    } else {
      _typesError = result.error;
    }

    _isLoadingTypes = false;
    notifyListeners();
  }

  /// Crée une nouvelle dépense
  Future<bool> createDepense(DepenseCreate depense) async {
    _isCreating = true;
    _createError = null;
    _successMessage = null;
    notifyListeners();

    final result = await _repository.createDepense(depense);

    if (result.isSuccess && result.data != null) {
      _lastCreatedDepense = result.data;
      _createError = null;
      _successMessage = 'Dépense enregistrée avec succès !';
      _isCreating = false;
      notifyListeners();
      return true;
    } else {
      _createError = result.error;
      _isCreating = false;
      notifyListeners();
      return false;
    }
  }

  /// Efface les messages
  void clearMessages() {
    _createError = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Efface tout
  void clear() {
    _typeDepenses = null;
    _lastCreatedDepense = null;
    _typesError = null;
    _createError = null;
    _successMessage = null;
    notifyListeners();
  }
}