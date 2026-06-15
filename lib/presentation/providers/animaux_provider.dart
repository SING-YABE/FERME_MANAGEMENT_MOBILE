import 'package:flutter/foundation.dart';
import '../../data/models/animal_models.dart';
import '../../data/repositories/animaux_repository.dart';
import '../../data/services/api_service.dart';
import '../../core/constants/app_constants.dart';

/// Provider des animaux
///
/// Gère : liste, détail, comptage par type, bilan santé, CRUD complet
class AnimauxProvider with ChangeNotifier {
  final AnimauxRepository _repository;
  final ApiService _apiService;

  AnimauxProvider({AnimauxRepository? repository})
      : _repository = repository ?? AnimauxRepository(),
        _apiService = ApiService();

  // États de chargement
  bool _isLoading = false;
  bool _isLoadingDetail = false;
  bool _isLoadingCount = false;

  // Données
  List<Animal> _animaux = [];
  Animal? _selectedAnimal;
  List<AnimalCountByType> _countByType = [];
  Map<String, dynamic>? _bilanSante;
  List<TypeAnimal> _typeAnimaux = [];

  // Référentiels pour le formulaire
  List<Map<String, dynamic>> _boxes = [];
  List<Map<String, dynamic>> _etatsSante = [];

  // Erreurs
  String? _error;
  String? _detailError;

  // ── Getters ────────────────────────────────────────────────────────────────
  bool get isLoading => _isLoading;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isLoadingCount => _isLoadingCount;

  List<Animal> get animaux => _animaux;
  List<Animal> get animauxDisponibles =>
      _animaux.where((a) => !a.vendu).toList();
  Animal? get selectedAnimal => _selectedAnimal;
  List<AnimalCountByType> get countByType => _countByType;
  Map<String, dynamic>? get bilanSante => _bilanSante;
  List<TypeAnimal> get typeAnimaux => _typeAnimaux;
  List<Map<String, dynamic>> get boxes => _boxes;
  List<Map<String, dynamic>> get etatsSante => _etatsSante;
  int get totalAnimaux => _animaux.where((a) => !a.vendu).length;

  String? get error => _error;
  String? get detailError => _detailError;

  // ── Chargements ────────────────────────────────────────────────────────────

  Future<void> loadAnimaux() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _repository.getAnimaux();
    if (result.isSuccess && result.data != null) {
      _animaux = result.data!;
    } else {
      _error = result.error;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadAnimalById(int id) async {
    _isLoadingDetail = true;
    _detailError = null;
    notifyListeners();

    final result = await _repository.getAnimalById(id);
    if (result.isSuccess && result.data != null) {
      _selectedAnimal = result.data;
    } else {
      _detailError = result.error;
    }

    _isLoadingDetail = false;
    notifyListeners();
  }

  Future<void> loadCountByType() async {
    _isLoadingCount = true;
    notifyListeners();

    final result = await _repository.getCountByType();
    if (result.isSuccess && result.data != null) {
      _countByType = result.data!;
    }

    _isLoadingCount = false;
    notifyListeners();
  }

  Future<void> loadBilanSante(int animalId) async {
    final result = await _repository.getBilanSante(animalId);
    if (result.isSuccess) {
      _bilanSante = result.data;
      notifyListeners();
    }
  }

  Future<void> loadTypeAnimaux() async {
    if (_typeAnimaux.isNotEmpty) return;
    final result = await _repository.getTypeAnimaux();
    if (result.isSuccess && result.data != null) {
      _typeAnimaux = result.data!;
      notifyListeners();
    }
  }

  /// Charge la liste des boxes (pour le formulaire d'ajout d'animal)
  Future<void> loadBoxes() async {
    if (_boxes.isNotEmpty) return;
    final result = await _apiService.get(AppConstants.boxesEndpoint);
    if (result.isSuccess && result.data != null) {
      final list = result.data as List;
      _boxes = list
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      notifyListeners();
    }
  }

  /// Charge la liste des états de santé (pour le formulaire)
  Future<void> loadEtatsSante() async {
    if (_etatsSante.isNotEmpty) return;
    final result = await _apiService.get(AppConstants.etatSanteEndpoint);
    if (result.isSuccess && result.data != null) {
      final list = result.data as List;
      _etatsSante = list
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      notifyListeners();
    }
  }

  Future<void> loadAll() async {
    await Future.wait([loadAnimaux(), loadCountByType(), loadTypeAnimaux()]);
  }

  // ── CRUD ───────────────────────────────────────────────────────────────────

  /// Crée un nouvel animal. Retourne l'animal créé ou null en cas d'erreur.
  Future<Animal?> createAnimal(AnimalCreate data) async {
    final result = await _repository.createAnimal(data);
    if (result.isSuccess && result.data != null) {
      _animaux = [..._animaux, result.data!];
      notifyListeners();
      return result.data;
    }
    return null;
  }

  /// Met à jour un animal. Retourne l'animal mis à jour ou null en cas d'erreur.
  Future<Animal?> updateAnimal(int id, Map<String, dynamic> data) async {
    final result = await _repository.updateAnimal(id, data);
    if (result.isSuccess && result.data != null) {
      _animaux = _animaux
          .map((a) => a.id == id ? result.data! : a)
          .toList();
      notifyListeners();
      return result.data;
    }
    return null;
  }

  /// Supprime un animal (DELETE /api/animaux/{id}).
  /// Retourne true si succès.
  Future<bool> deleteAnimal(int id) async {
    final result = await _apiService.delete(
      '${AppConstants.animauxEndpoint}/$id',
    );
    if (result.isSuccess) {
      _animaux = _animaux.where((a) => a.id != id).toList();
      notifyListeners();
      return true;
    }
    return false;
  }

  void clear() {
    _animaux = [];
    _selectedAnimal = null;
    _countByType = [];
    _bilanSante = null;
    _boxes = [];
    _etatsSante = [];
    _error = null;
    notifyListeners();
  }
}
