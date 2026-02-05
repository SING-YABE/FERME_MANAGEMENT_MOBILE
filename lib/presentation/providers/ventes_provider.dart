import 'package:flutter/foundation.dart';
import '../../data/models/vente_models.dart';
import '../../data/repositories/ventes_repository.dart';

/// Provider des ventes
class VentesProvider with ChangeNotifier {
  final VentesRepository _repository;

  bool _isLoadingTypes = false;
  bool _isLoadingAnimaux = false;
  bool _isCreating = false;

  List<TypeVente>? _typeVentes;
  List<AnimalDisponible>? _animauxDisponibles;
  Vente? _lastCreatedVente;

  String? _typesError;
  String? _animauxError;
  String? _createError;
  String? _successMessage;

  VentesProvider({VentesRepository? repository})
    : _repository = repository ?? VentesRepository();

  // Getters
  bool get isLoadingTypes => _isLoadingTypes;

  bool get isLoadingAnimaux => _isLoadingAnimaux;

  bool get isCreating => _isCreating;

  bool get isLoading => _isLoadingTypes || _isLoadingAnimaux || _isCreating;

  List<TypeVente>? get typeVentes => _typeVentes;

  List<AnimalDisponible>? get animauxDisponibles => _animauxDisponibles;

  Vente? get lastCreatedVente => _lastCreatedVente;

  String? get typesError => _typesError;

  String? get animauxError => _animauxError;

  String? get createError => _createError;

  String? get successMessage => _successMessage;

  /// Charge les types de vente
  Future<void> loadTypeVentes() async {
    _isLoadingTypes = true;
    _typesError = null;
    notifyListeners();

    final result = await _repository.getTypeVentes();

    if (result.isSuccess && result.data != null) {
      _typeVentes = result.data;
      _typesError = null;
    } else {
      _typesError = result.error;
    }

    _isLoadingTypes = false;
    notifyListeners();
  }

  /// Charge les animaux disponibles
  Future<void> loadAnimauxDisponibles() async {
    _isLoadingAnimaux = true;
    _animauxError = null;
    notifyListeners();

    final result = await _repository.getAnimauxDisponibles();

    if (result.isSuccess && result.data != null) {
      _animauxDisponibles = result.data;
      _animauxError = null;
    } else {
      _animauxError = result.error;
    }

    _isLoadingAnimaux = false;
    notifyListeners();
  }

  /// Charge toutes les données
  Future<void> loadAll() async {
    await Future.wait([loadTypeVentes(), loadAnimauxDisponibles()]);
  }

  /// Crée une nouvelle vente
  Future<bool> createVente(VenteCreate vente) async {
    _isCreating = true;
    _createError = null;
    _successMessage = null;
    notifyListeners();

    final result = await _repository.createVente(vente);

    if (result.isSuccess && result.data != null) {
      _lastCreatedVente = result.data;
      _createError = null;
      _successMessage = 'Vente enregistrée !';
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

  void clearMessages() {
    _createError = null;
    _successMessage = null;
    notifyListeners();
  }

  void clear() {
    _typeVentes = null;
    _animauxDisponibles = null;
    _lastCreatedVente = null;
    _typesError = null;
    _animauxError = null;
    _createError = null;
    _successMessage = null;
    notifyListeners();
  }
}
